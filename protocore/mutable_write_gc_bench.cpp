// Scratch benchmark: cost of writes to mutable objects in protoCore WITH the
// collector running (adaptive heap), shaped like an interpreter: registered
// protoCore threads, short "calls" (a child context of 64 writes) and a
// safepoint between calls.
//
// Usage: mutable_write_gc_bench <mut|mutnew|imm> <gc|nogc> <nobj> <threads> <seconds> [maxOpsPerThread]
//   mut: setAttribute on a random mutable object (shared by all threads)
//   mutnew: the same, storing a freshly allocated object instead of a small integer
//   imm: setAttribute on a random immutable object; the new version is dropped
//   gc:  space.enableAdaptiveHeap();  nogc: no heap limit, no collections
#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <random>
#include <string>
#include <thread>
#include <vector>
#include <sys/resource.h>
#include "protoCore.h"
using namespace proto;
using Clock = std::chrono::steady_clock;

static const int NATTR = 4;
static const int CALL_WRITES = 64;

struct Work {
    bool mut = true;
    bool storesNewObjects = false;
    double seconds = 5;
    long maxOps = 0;
    int nobj = 0;
    std::vector<const ProtoObject*> objs;
    std::vector<const ProtoString*> nm;
    std::atomic<int> nextIndex{0}, started{0};
    std::atomic<bool> go{false};
    std::vector<long> ops;                       // per thread
    std::vector<double> elapsedNs;               // per thread
    std::vector<std::vector<uint32_t>> callNs;   // per thread, one entry per call
};
static Work* W;

static const ProtoObject* workerMain(ProtoContext* ctx, const ProtoObject*, const ParentLink*,
                                     const ProtoArguments*, const ProtoKeywordArguments*) {
    Work& w = *W;
    const int t = w.nextIndex.fetch_add(1);
    ProtoSpace* space = ctx->space;
    std::mt19937 rng(42 + t);
    const ProtoString* wkey = w.nm[0];
    std::vector<uint32_t>& lat = w.callNs[t];
    lat.reserve(1 << 22);
    {
        ProtoContext::UnmanagedScope parked(ctx);
        w.started.fetch_add(1);
        while (!w.go.load()) std::this_thread::sleep_for(std::chrono::microseconds(200));
    }
    long ops = 0;
    const auto t0 = Clock::now();
    const auto deadline = t0 + std::chrono::duration_cast<Clock::duration>(std::chrono::duration<double>(w.seconds));
    auto last = t0;
    for (;;) {
        {
            ProtoContext call(space, ctx, nullptr, nullptr, nullptr, nullptr);
            for (int i = 0; i < CALL_WRITES; ++i) {
                const ProtoObject* o = w.objs[rng() % w.nobj];
                const ProtoObject* value = w.storesNewObjects ? call.newObject(false) : call.fromInteger((ops + i) & 1023);
                (void) o->setAttribute(&call, wkey, value);
            }
        }
        ctx->safepoint();
        ops += CALL_WRITES;
        const auto now = Clock::now();
        const auto d = std::chrono::duration_cast<std::chrono::nanoseconds>(now - last).count();
        lat.push_back(d > 0xffffffffLL ? 0xffffffffu : (uint32_t) d);
        last = now;
        if (now >= deadline || (w.maxOps && ops >= w.maxOps)) break;
    }
    w.elapsedNs[t] = std::chrono::duration<double, std::nano>(last - t0).count();
    w.ops[t] = ops;
    return PROTO_NONE;
}

int main(int argc, char** argv) {
    if (argc < 6) { std::fprintf(stderr, "usage: %s mut|imm gc|nogc nobj threads seconds [maxOps]\n", argv[0]); return 2; }
    Work w;
    const std::string mode = argv[1], gcmode = argv[2];
    w.mut = mode == "mut" || mode == "mutnew";
    w.storesNewObjects = mode == "mutnew";
    const bool gc = gcmode == "gc";
    w.nobj = std::atoi(argv[3]);
    const int nthreads = std::atoi(argv[4]);
    w.seconds = std::atof(argv[5]);
    w.maxOps = argc > 6 ? std::atol(argv[6]) : 0;

    ProtoSpace space;
    if (gc) space.enableAdaptiveHeap();
    ProtoContext* root = space.rootContext;
    for (int i = 0; i < NATTR; ++i)
        w.nm.push_back(ProtoString::createSymbol(root, ("attr_" + std::to_string(i)).c_str()));

    // The live set: the objects, in a list held by a root set, built in chunks.
    ProtoRootSet* rs = space.createRootSet("mutable-write-gc-bench");
    ProtoRootSet::Handle h = rs->add(root->newList()->asObject(root));
    for (int done = 0; done < w.nobj;) {
        ProtoContext sub(&space, root, nullptr, nullptr, nullptr, nullptr);
        const ProtoList* list = rs->resolve(h)->asList(&sub);
        const int chunk = std::min(2000, w.nobj - done);
        for (int i = 0; i < chunk; ++i) {
            const ProtoObject* o = sub.newObject(w.mut);
            for (int a = 0; a < NATTR; ++a) {
                const ProtoObject* r = o->setAttribute(&sub, w.nm[a], sub.fromInteger(done + i + a));
                if (!w.mut) o = r;
            }
            w.objs.push_back(o);
            list = list->appendLast(&sub, o);
        }
        rs->remove(h);
        h = rs->add(list->asObject(&sub));
        done += chunk;
        root->safepoint();
    }

    w.ops.assign(nthreads, 0); w.elapsedNs.assign(nthreads, 0); w.callNs.resize(nthreads);
    W = &w;
    const uint64_t cyclesBefore = space.getGCCycleCount();
    std::vector<const ProtoThread*> handles;
    for (int t = 0; t < nthreads; ++t)
        handles.push_back(space.newThread(root, ProtoString::createSymbol(root, "bench-worker"), workerMain, nullptr, nullptr));
    {
        ProtoContext::UnmanagedScope parked(root);
        while (w.started.load() < nthreads) std::this_thread::sleep_for(std::chrono::milliseconds(1));
    }
    const auto w0 = Clock::now();
    w.go = true;
    for (const ProtoThread* th : handles) const_cast<ProtoThread*>(th)->join(root);
    const double wall = std::chrono::duration<double>(Clock::now() - w0).count();
    const uint64_t cycles = space.getGCCycleCount() - cyclesBefore;

    bool ok = true;
    for (int i = 0; i < w.nobj && ok; ++i)       // attr 1 was never written by the workers
        ok = w.objs[i]->getAttribute(root, w.nm[1])->asLong(root) == i + 1;

    long total = 0; double nsPerWrite = 0;
    std::vector<uint32_t> all;
    for (int t = 0; t < nthreads; ++t) {
        total += w.ops[t];
        nsPerWrite += w.elapsedNs[t] / w.ops[t];
        all.insert(all.end(), w.callNs[t].begin(), w.callNs[t].end());
    }
    nsPerWrite /= nthreads;
    std::sort(all.begin(), all.end());
    auto pct = [&](double p) { return all[std::min(all.size() - 1, (size_t)(p * all.size()))] / 1000.0; };
    struct rusage ru; getrusage(RUSAGE_SELF, &ru);
    std::printf("%-6s %-4s nobj=%-7d thr=%-2d  %7.1f ns/write  %7.2f Mw/s  cycles=%-4llu heapMiB=%-7.0f rssMiB=%-6.0f "
                "call(64w) us: p50=%.1f p99=%.1f p99.9=%.1f max=%.0f  secs=%.1f verified=%s\n",
                mode.c_str(), gcmode.c_str(), w.nobj, nthreads, nsPerWrite, total / wall / 1e6,
                (unsigned long long) cycles, space.heapSize * 64.0 / (1024 * 1024), ru.ru_maxrss / 1048576.0,
                pct(0.50), pct(0.99), pct(0.999), all.back() / 1000.0, wall, ok ? "yes" : "NO");
    return ok ? 0 : 1;
}
