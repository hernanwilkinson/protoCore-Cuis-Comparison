// Scratch benchmark: cost of writes to mutable objects in protoCore,
// by number of live mutables and number of writer threads.
// Usage: mutable_write_bench <mode: mut|imm|native> <nobj> <threads> <ops_per_thread>
#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <random>
#include <string>
#include <thread>
#include <vector>
#include "protoCore.h"
using namespace proto;
using Clock = std::chrono::steady_clock;

static std::vector<int> order(int nobj, long ops, unsigned seed) {
    std::mt19937 rng(seed);
    std::vector<int> o(ops);
    for (long i = 0; i < ops; ++i) o[i] = rng() % nobj;
    return o;
}

int main(int argc, char** argv) {
    if (argc < 5) return 2;
    std::string mode = argv[1];
    const int nobj = std::atoi(argv[2]);
    const int nthreads = std::atoi(argv[3]);
    const long ops = std::atol(argv[4]);
    const int NATTR = 4;

    ProtoSpace space;
    ProtoContext* c = space.rootContext;
    std::vector<const ProtoString*> nm;
    for (int i = 0; i < NATTR; ++i)
        nm.push_back(ProtoString::createSymbol(c, ("attr_" + std::to_string(i)).c_str()));

    std::vector<const ProtoObject*> objs;
    std::vector<std::atomic<long>*> nat;
    if (mode == "native") {
        for (int i = 0; i < nobj; ++i) nat.push_back(new std::atomic<long>[NATTR]);
    } else {
        ProtoRootSet* roots = space.createRootSet("bench");
        const ProtoList* l = c->newList();
        for (int i = 0; i < nobj; ++i) {
            const ProtoObject* o = c->newObject(mode == "mut");
            for (int a = 0; a < NATTR; ++a) {
                const ProtoObject* r = o->setAttribute(c, nm[a], c->fromInteger(i + a));
                if (mode == "imm") o = r;
            }
            objs.push_back(o);
            l = l->appendLast(c, o);
        }
        roots->add(reinterpret_cast<const ProtoObject*>(l));
    }

    std::vector<std::vector<int>> ords;
    for (int t = 0; t < nthreads; ++t) ords.push_back(order(nobj, ops, 42 + t));
    const int REPS = 5;
    std::vector<double> repNs, repWall;
    for (int rep = 0; rep < REPS; ++rep) {
    std::atomic<int> ready{0};
    std::atomic<bool> go{false};
    std::vector<double> ns(nthreads);
    std::vector<std::thread> ths;
    for (int t = 0; t < nthreads; ++t) ths.emplace_back([&, t] {
        ProtoContext tc(&space);
        const std::vector<int>& ord = ords[t];
        const ProtoString* wkey = nm[0];
        std::vector<const ProtoObject*> cur;
        if (mode == "imm") cur = objs;      // each thread keeps its own versions
        ready++;
        while (!go.load()) {}
        auto t0 = Clock::now();
        if (mode == "mut") {
            for (long i = 0; i < ops; ++i)
                objs[ord[i]]->setAttribute(&tc, wkey, tc.fromInteger(i & 1023));
        } else if (mode == "imm") {
            for (long i = 0; i < ops; ++i)
                cur[ord[i]] = cur[ord[i]]->setAttribute(&tc, wkey, tc.fromInteger(i & 1023));
        } else {
            for (long i = 0; i < ops; ++i)
                nat[ord[i]][0].store(i & 1023, std::memory_order_relaxed);
        }
        ns[t] = std::chrono::duration<double, std::nano>(Clock::now() - t0).count() / ops;
    });
    while (ready.load() < nthreads) {}
    auto w0 = Clock::now();
    go = true;
    for (auto& t : ths) t.join();
    repWall.push_back(std::chrono::duration<double, std::nano>(Clock::now() - w0).count());
    double avg = 0; for (double x : ns) avg += x; repNs.push_back(avg / nthreads);
    if (mode != "native" && std::getenv("BENCH_GC")) {   // let the collector recycle cells between reps
        space.triggerGC(); c->safepoint();
        std::this_thread::sleep_for(std::chrono::milliseconds(300));
        c->safepoint();
    }
    }
    if (mode == "mut") {   // sanity: every object still readable, attr 1 untouched
        for (int i = 0; i < nobj; ++i)
            if (objs[i]->getAttribute(c, nm[1])->asLong(c) != i + 1) { std::fprintf(stderr, "CHECK FAILED\n"); return 1; }
    }
    std::vector<double> sorted = repNs; std::sort(sorted.begin(), sorted.end());
    double bestWall = *std::min_element(repWall.begin(), repWall.end());
    std::printf("%-6s nobj=%-7d threads=%-2d  first %7.1f  median %7.1f  best %7.1f ns/write per thread   best %7.2f M writes/s total\n",
                mode.c_str(), nobj, nthreads, repNs[0], sorted[REPS/2], sorted[0], (double)ops * nthreads / bestWall * 1e3);
    return 0;
}
