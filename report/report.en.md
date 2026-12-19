# protoCore: novelty of the GC and cost of mutable writes

**English** | [Español](report.es.md)

December 18, 2026 · Hernán Wilkinson

## Summary

protoCore's garbage collector does not introduce a new principle: each of its pieces has published prior art, some of it from 1993. What was not found in print is the exact combination, so as an engineering design it may be original.

The cost of that design is in the writes. A write to a mutable object costs between 23 and 834 ns depending on how many live mutable objects there are, with or without the GC running, against 12–53 ns for an immutable update and 0.6–1.8 ns for a native write.

Compared with the OpenSmalltalk VM, measured with Cuis on the same machine, protoCore writes between 7 and 110 times slower, but its longest pause was 3 ms where Cuis's reached 113 ms.

- **Scope:** protoCore 3.7.0 ([repository](https://github.com/numaes/protoCore)), based on its documentation, its code and a local Release-mode build.
- **Novelty:** the ideas are known; the combination does not appear in the literature reviewed, and protoCore has no publication and no external review.
- **Cost:** the documentation claims “cost per mutation: zero”. There is no write barrier, but the write itself is between 45 and 370 times more expensive than a native write, measured without GC.
- **Limits:** the search for prior art was not exhaustive, and the measurements come from a single machine with background load.

## Performance conclusion

protoCore is slower than Cuis on the OpenSmalltalk VM in almost everything measured, both when used directly from C++ and through protoST. What it offers in exchange is real parallelism and pauses that do not grow with the number of writes.

| What is compared | Result against Cuis |
| --- | --- |
| Write to a mutable object, protoCore from C++ | Between 7 and 110 times slower, depending on how many live mutables there are |
| Immutable update, protoCore from C++ | Between 2 and 4 times slower than copying the object in Cuis |
| protoST programs, one thread | Median 27 times slower; from 1.5 to 8,600 times depending on the workload |
| String concatenation in protoST | 15 times faster: the only case in its favor |
| 8 jobs on 8 protoST actors against one Cuis core | Between 1.3 and 28 times slower, even with the actors' speedup of 2.9 to 7 times |
| Messages between actors against SharedQueue between processes | Between 47 and 59 times slower |
| Longest pause when storing new objects into 65,536 old objects or more | protoCore 3 ms; Cuis between 33 and 113 ms |
| A single object written from 8 threads | protoCore drops 11-fold; Cuis does not change, because its processes never run at the same time |

- **Where it is slower and by how much:** in writes to objects (70 to 140 times in protoST), object creation (97 times), exceptions (214 times) and fractions (8,600 times). In integer computation and message sends, between 8 and 27 times.
- **Where it comes close:** large integers (1.5 times) and dictionaries (2.8 to 5 times), and with 8 actors on the dictionary workload (1.3 times).
- **Where it wins:** string concatenation, and the maximum pause when a program writes new objects into many old objects.
- **Which part is the language and which is the kernel:** protoST interprets bytecode and the OpenSmalltalk VM compiles to native code, so the 27-times difference mostly measures that. The part attributable to protoCore's design is the one in the first two rows, measured in C++ with no interpreter.
- **How many cores it would take:** on pure computation protoST scales almost linearly, so it would need about 30 cores to match one Cuis core on that workload, and today its actor pool is capped at 8 threads.

## What protoCore is and how its GC works

protoCore is a runtime kernel written in C++20: a prototype-based object model, memory management and native threads with no global lock. It is not a complete virtual machine, because it has no bytecode and no interpreter. protoJS, protoPython, protoST, protoScala and protoClojure are built on top of it.

The GC mechanism, verified in the code:

1. **Immutable cells.** Every heap cell is 64 bytes and does not change once constructed. “Modifying” a collection or an object returns a new version that shares structure with the previous one.
2. **A mutable object is an identity.** Its cell only stores a number (`mutable_ref`). The current state is an immutable object stored in a persistent table with 256 roots (shards).
3. **Write by compare-and-swap.** Each write to a mutable builds a new state, copies the path in its shard's tree and publishes the new root with a compare-and-swap (`core/object/ObjectAttributes.cpp`).
4. **Snapshot during the pause.** The collector stops the threads, copies each thread's roots and the table's 256 pointers, and resumes them (`core/space/SpaceCollector.cpp`).
5. **Concurrent mark and sweep with no write barrier.** The marker traverses only the snapshot, which is an immutable graph, while the threads keep writing to the live table.

The pause depends on the number of threads and the depth of their stacks, not on the size of the heap. The price is floating garbage: whatever becomes unreachable after the snapshot is freed in the next cycle.

## Prior art for each idea

Each piece of the design has known prior art. The last column says how much of each source was read for this report.

| Idea in protoCore | Prior art | What the source says | Verification |
| --- | --- | --- | --- |
| Identity separated from state, with immutable values | Clojure's model of identity, state and value ([clojure.org](https://clojure.org/about/state)) | An identity has a state, which is an immutable value at a given point in time; it is changed with refs and agents. It does not discuss GC | Page read. That atoms use compare-and-swap is cited from memory |
| Table that maps identity to state | The Smalltalk-80 object table | In protoCore it is persistent and only for mutables | From memory |
| Exploiting the mutable/immutable distinction in a concurrent GC | [Doligez and Leroy, POPL 1993](https://xavierleroy.org/publi/concurrent-gc.pdf), for Concurrent Caml Light | Immutables are allocated in a private per-thread heap and mutables in the shared heap, which is collected with concurrent mark-and-sweep. Each modification shades the old value and the new one, and copies what is assigned to the shared heap | Paper read |
| Different treatment of mutables and immutables in a concurrent copying collector | [Huelsbergen and Larus, PPoPP 1993](https://infoscience.epfl.ch/record/192879?ln=en), for ML | An immutable can be read from the original or from the copy; a mutable, always from the copy. Pauses under 20 ms | Abstract only; the full text was not accessible |
| Barriers only where there is mutation | GHC's Alligator collector ([Gamari and Dietz, ISMM 2020](https://www.cs.unh.edu/~dietz/papers/gamari2020alligator.pdf)) | Concurrent marking by snapshot-at-the-beginning, maintained with a write barrier that only acts during marking. Mutation has three sources: the stack, thunk updates, and mutable arrays and cells | Paper read |
| A real snapshot instead of a barrier | D's concurrent GC, optional since [version 2.098 (2021)](https://dlang.org/changelog/2.098.0.html) on POSIX systems | A child process created with `fork` marks the heap while the application keeps running; it reduces the stop-the-world in exchange for more memory. The snapshot is provided by the operating system's copy-on-write of pages | Changelog and [2011 discussion](https://digitalmars.com/d/archives/digitalmars/D/Has_anyone_ever_tested_CDGC_Concurrent_D_GC_140782.html) read |
| Cheap snapshot by copying the root of a persistent structure | Copy-on-write and MVCC databases, such as LMDB and Datomic | — | From memory |
| No barriers thanks to immutability, with its own heap | [Erlang](https://www.erlang.org/doc/apps/erts/garbagecollection): one generational heap per process | The old heap cannot point to the young one because terms are immutable; messages are copied | Documentation read |
| No barriers thanks to immutability, with no mutation | [Catalpa, Bosque's GC (2025)](https://arxiv.org/abs/2509.13429) | The language is immutable and cycle-free: a copying nursery and reference counting for old objects, with no barriers and no remembered sets. Median pause under 133 μs | Sections 1 to 4 read |
| No barriers thanks to the type system | [ORCA, Pony's GC (2017)](https://www.doc.ic.ac.uk/~scd/ORCA_17.pdf) | One heap per actor, with no read or write barriers; shared objects are counted with messages between actors. Immutability is deep and permanent | Paper read |

### What would be protoCore's own

No other runtime was found that puts all mutable state in a persistent map with a few roots and uses the copy of those roots as a snapshot to concurrently mark a heap shared between threads.

- Erlang and Pony avoid the problem by isolating heaps per process or per actor, and Bosque by eliminating mutation.
- GHC and the Doligez and Leroy collector share the heap, but ask the program to do work on each write to a mutable: a write barrier in GHC, shading and copying in Doligez and Leroy.
- D's GC gets the snapshot from the operating system, by pages, not from the data structure.

The old version of the tree retained by the snapshot plays the same role as the log of a deletion barrier (snapshot-at-the-beginning): the persistent update acts as an implicit barrier.

About protoCore itself, only a [post by the author on Hacker News](https://hn-svelte.vercel.app/item/46779973) was found, with four comments and no objection to the design; there is no paper and no independent evaluation. The related work cited by the GHC paper does not include a barrier-free design based on concentrating mutation either.

## Similar runtimes and virtual machines

None of the systems reviewed combines protoCore's three characteristics: a kernel for several languages, prototype-based objects, and immutability with native threads and no global lock. These comparisons are made from memory, except where there is a link.

| Similarity | Systems | Main difference |
| --- | --- | --- |
| A common kernel for several languages | Parrot, GraalVM/Truffle, Eclipse OMR, MMTk | They include an interpreter or compiler, or only the memory management; none imposes immutability |
| Prototypes and shared shapes | Self, V8 | Objects mutable in place, with write barriers |
| Minimal, embeddable object kernel | The model of [Piumarta and Warth (2008)](https://rd.springer.com/chapter/10.1007/978-3-540-89275-5_1) | No GC of its own and no concurrency model |
| Immutability with persistent structures | Clojure, Erlang/BEAM | Clojure delegates GC to the JVM; BEAM isolates one heap per process and copies messages |

## Measurements: cost of mutable writes

Writing to a mutable object costs between 23 and 29 ns when there are few live mutables and rises to 640–830 ns with 262,144, with or without the GC running. The measurements were taken on December 18, 2026 on an Apple M4 Pro, with protoCore 3.7.0 built in Release with Apple clang 21.

![A mutable write goes from 23 to 834 ns as live mutables grow](charts/write-cost.en.svg)

*Own measurement · Apple M4 Pro · December 18, 2026 · native was measured without GC*

### Benchmark from the repository

`attribute_lookup_benchmark` (modes `mut` and `upd`) always writes to a single mutable object, which is the most favorable case. It reports the best of 5 repetitions.

| Scenario | 4 attributes (ns) | 16 attributes (ns) |
| --- | --- | --- |
| Mutable read | 5.0 | 5.8 |
| Mutable write + read, 1 object | 28.8 | 39.4 |
| Immutable update + read, 1 object | 15.8 | 26.9 |
| Immutable update + read, 65,536 objects | 33.7 | 91.3 |
| Native write in place + read | 0.35–1.5 | 0.35–2.4 |

### Without GC: one thread, varying the number of live mutables

The repository does not measure more than one mutable or concurrent writes, so an auxiliary benchmark was written, which is not part of the repository. It writes one attribute in objects chosen at random, each with 4 attributes. The values are nanoseconds per write, median of 5 repetitions.

| Live objects | Mutable (ns) | Immutable (ns) | Native (ns) |
| --- | --- | --- | --- |
| 1 | 29 | 22 | 0.6 |
| 256 | 28 | 20 | 0.6 |
| 4,096 | 106 | 16 | 0.8 |
| 65,536 | 444 | 28 | 1.2 |
| 262,144 | 639 | 51 | 1.8 |

The jump starting at 4,096 coincides with two effects: the objects no longer fit in the 1,024-entry per-thread cache, and each write copies a longer path in its shard's tree.

### Without GC: several threads on the same mutables

Millions of writes per second, summed over all threads (best of 5 repetitions).

| Live objects | 1 thread | 2 threads | 4 threads | 8 threads |
| --- | --- | --- | --- | --- |
| 1 | 35 | 18 | 12 | 6 |
| 4,096 | 11 | 17 | 26 | 40 |
| 65,536 | 2.4 | 4.9 | 8.8 | 15 |

- **A single shared object:** total throughput drops as threads are added. With 8, each write takes about 1,460 ns because of the compare-and-swap retries.
- **Many objects:** it scales, but less than linearly: 3.8 times with 8 threads on 4,096 objects.
- **Reference with 8 threads on 4,096 objects:** immutable updates reach 376 million per second and native writes 2,076 million.

### With the GC running

With the collector running, the cost per write stays in the same order: from 23 ns with one live mutable to 834 ns with 262,144. A second auxiliary benchmark mimics the shape of an interpreter: threads created by protoCore, “calls” of 64 writes in a child context, a safepoint between calls, and the adaptive heap that the runtimes use (`enableAdaptiveHeap`, initial limit of 128 MiB). Each configuration ran for 5 seconds.

In the immutable column, each operation updates a random immutable object and discards the new version.

| Live objects | Mutable (ns) | Immutable (ns) | Collections in 5 s (mutable) |
| --- | --- | --- | --- |
| 1 | 23 | 12 | 413 |
| 256 | 29 | 12 | 279 |
| 4,096 | 104 | 13 | 172 |
| 65,536 | 527 | 18 | 66 |
| 262,144 | 834 | 53 | 13 |

The same harness without GC gave 28, 114 and 475 ns for 1, 4,096 and 65,536 objects: the collector does not change the cost of the write by more than 20%.

![With a single shared mutable, 8 threads write 11 times less than 1](charts/thread-throughput.en.svg)

*Own measurement · Apple M4 Pro · December 18, 2026 · 5 seconds per configuration*

Millions of mutable writes per second, summed over all threads:

| Live objects | 1 thread | 2 threads | 4 threads | 8 threads |
| --- | --- | --- | --- | --- |
| 1 | 44 | 19 | 8.1 | 3.9 |
| 4,096 | 9.6 | 10 | 21 | 33 |
| 65,536 | 1.9 | 2.5 | 5.1 | 13 |

With 8 threads on 4,096 objects, immutable updates reach 190 million per second, and the heap grows from 128 MiB to between 1.5 and 2 GiB.

Duration of a call of 64 mutable writes, in microseconds:

| Configuration | p50 | p99 | p99.9 | Maximum |
| --- | --- | --- | --- | --- |
| 1 thread, 4,096 objects | 6.1 | 19 | 25 | 352 |
| 1 thread, 65,536 objects | 32 | 61 | 73 | 181 |
| 8 threads, 4,096 objects | 13 | 42 | 90 | 35,346 |
| 8 threads, 65,536 objects | 38 | 81 | 141 | 10,681 |

With one thread, the slowest call of each run took between 0.2 and 2.6 ms; with 8 threads, between 10 and 35 ms. That maximum lumps together the GC pause, the wait for free memory and operating system scheduling, which this benchmark does not separate.

## Comparison with the OpenSmalltalk VM using Cuis

On the OpenSmalltalk VM a write in place costs between 3 and 8 ns, between 7 and 110 times less than a protoCore mutable write. On the other hand, when the writes store new objects into many old objects, its generational collector made pauses of between 33 and 113 ms depending on the image, against 3 ms in protoCore.

The Cuis benchmark repeats the experiment on the same machine: objects with 4 instance variables, writes to objects chosen at random in batches of 6,400, 3 seconds per variant. It ran headless in a clean Cuis 7.9 image, on the standard VM (64-bit OpenSmalltalk Cog Spur for ARM, dated October 19, 2026).

![Writing in place in Cuis costs 7 to 110 times less than in protoCore](charts/protocore-vs-cuis.en.svg)

*Own measurement · Apple M4 Pro · December 18, 2026 · Cuis 7.9 on the standard OpenSmalltalk VM*

Nanoseconds per operation, with one thread:

| Live objects | Cuis: traverse only | Cuis: write in place | Cuis: modified copy | protoCore: mutable | protoCore: immutable |
| --- | --- | --- | --- | --- | --- |
| 1 | 3.3 | 3.3 | 6.8 | 23 | 12 |
| 256 | 3.1 | 3.2 | 6.6 | 29 | 12 |
| 4,096 | 3.2 | 3.3 | 7.6 | 104 | 13 |
| 65,536 | 4.2 | 5.7 | 9.5 | 527 | 18 |
| 262,144 | 6.0 | 7.7 | 14 | 834 | 53 |

- **Write in place:** about 3 ns of each Cuis figure are the loop, the indexing and the message send, which is what the “traverse only” column measures. The assignment itself adds between 0 and 1.7 ns.
- **Update without mutating:** copying the object with one variable changed costs between 2 and 4 times less in Cuis than protoCore's immutable update, scavenges included.

### Storing new objects into old objects

This is the case in which a generational collector needs its write barrier: the VM has to remember each old object that points to a young one. In protoCore, the same variant stores a newly created object into a mutable.

| Live objects | Cuis (ns) | Cuis: slowest batch (ms) | protoCore (ns) | protoCore: slowest call (ms) |
| --- | --- | --- | --- | --- |
| 1 | 6.6 | 1.2 | 28 | 0.6 |
| 256 | 6.4 | 1.3 | 32 | 0.3 |
| 4,096 | 6.6 | 1.3 | 116 | 0.3 |
| 65,536 | 33 | 33 | 561 | 3.1 |
| 262,144 | 40 | 48 | 816 | 0.4 |

- **Cuis degrades with many objects:** with 65,536 objects it did 2,961 scavenges that took up 1.5 of the 3 seconds, plus 12 full collections. With up to 4,096 objects there was no full collection at all.
- **protoCore does not change:** storing a new object costs the same as storing an integer, and its longest pause does not depend on how many objects are written.
- **Even so, Cuis is faster on average:** between 14 and 20 times in the worst case measured.

### In the working image, through the MCP server

The same measurement, repeated inside a Cuis 7.11 working image with many packages loaded, gives costs per write within 15% of those of the clean image. It ran on the same standard VM, evaluated through the image's MCP server, 3 seconds per variant.

| Live objects | Traverse only (ns) | Write in place (ns) | Modified copy (ns) | Store new objects (ns) | New objects: slowest batch (ms) |
| --- | --- | --- | --- | --- | --- |
| 1 | 3.1 | 3.7 | 7.3 | 7.3 | 0.4 |
| 256 | 2.9 | 3.6 | 7.0 | 7.4 | 1.3 |
| 4,096 | 3.1 | 3.8 | 7.9 | 7.1 | 1.2 |
| 65,536 | 4.1 | 4.9 | 9.6 | 27 | 96 |
| 262,144 | 5.4 | 6.3 | 12 | 38 | 113 |

The difference is in the pauses: when storing new objects into 65,536 objects or more, the slowest batch took between 96 and 113 ms, against 33 to 48 ms in the clean image. It coincides with a full collection, which traverses the whole image, and the working image is larger.

### With Smalltalk processes

Adding Smalltalk processes does not change the total number of writes per second: they are threads that the VM schedules on a single native thread. Processes of equal priority do not preempt each other, so in the benchmark each one yields the processor after each batch of 6,400 writes. Each configuration ran for 2 seconds.

Millions of writes in place per second, summed over the processes:

| Environment | Live objects | 1 process | 2 processes | 4 processes | 8 processes |
| --- | --- | --- | --- | --- | --- |
| Working image | 1 | 261 | 261 | 261 | 262 |
| Working image | 4,096 | 257 | 259 | 256 | 258 |
| Working image | 65,536 | 203 | 206 | 206 | 205 |
| Clean image | 1 | 300 | 303 | 304 | 302 |
| Clean image | 4,096 | 299 | 295 | 299 | 300 |
| Clean image | 65,536 | 190 | 197 | 197 | 197 |

- **It neither scales nor degrades:** with a single shared object Cuis holds about 260 to 300 million per second with any number of processes, where protoCore drops from 44 to 3.9 with 8 threads. Smalltalk processes do not contend for the object because they never run at the same time.
- **It does not take advantage of the cores either:** with 4,096 objects protoCore goes up from 9.6 to 33 million per second with 8 threads; Cuis stays at about 258.
- **Storing new objects into 65,536 objects** gave between 30 and 84 million per second depending on the run, with no trend that can be attributed to the number of processes: the runs share the same objects and the collector's state carries over from one to the next.

### What is not comparable

- **Threads:** the OpenSmalltalk VM runs Smalltalk processes on a single native thread, so protoCore's scaling with threads has no equivalent. The measurement with Smalltalk processes shows just that, not a comparable scaling.
- **Object model:** a Smalltalk instance variable has a fixed position; protoCore looks the attribute up by name.
- **Batch size:** the Cuis clock has microsecond resolution, so its batches are 6,400 writes and protoCore's calls are 64. Only the slowest ones are compared, which are dominated by the pause.
- **LiveTyping VM:** it records the types on every assignment; with 4,096 objects the write in place cost between 16 and 25 ns there. It was not used for the comparison.

## protoST against Cuis

protoST, the language with Smalltalk syntax built on protoCore, runs the same workloads between 1.5 and 8,600 times slower than Cuis on one thread, with a median of 27 times. It wins in only one of 19: concatenating strings, 15 times faster.

The suite was written for this comparison, because the benchmarks that ship with protoST are very small and measure the whole process, including its startup. Each workload has the same code in both languages and answers a checksum, which matched in every case. The best time of 3 runs is reported.

- **protoST:** version 0.17.6 on protoCore 3.7.0. It executes bytecode in an interpreter, without compiling to native code.
- **Cuis:** version 7.11 on the standard OpenSmalltalk VM, which compiles to native code. It was measured inside a working image.

![protoST is slower than Cuis in 18 of 19 workloads; the median is 27 times](charts/protost-vs-cuis.en.svg)

*Own measurement · Apple M4 Pro · December 19, 2026 · best of 3 runs per workload*

### Computation, collections and objects, with one thread

| Workload | protoST (ms) | Cuis (ms) | protoST against Cuis |
| --- | --- | --- | --- |
| Concatenate 50,000 strings | 21.6 | 323 | 15 times faster |
| Large integers: 200 products of 300 factors | 16.7 | 11.2 | 1.5 times slower |
| Dictionary with 300,000 integer keys | 173 | 62.7 | 2.8 |
| Set with 200,000 elements | 164 | 33.9 | 4.8 |
| Dictionary with 100,000 String keys | 257 | 49.1 | 5.2 |
| Integer arithmetic, 3 million iterations | 133 | 16.6 | 8.0 |
| collect:, select: and inject:into: over 500,000 | 193 | 16.2 | 12 |
| Grow an OrderedCollection to 1 million | 230 | 11.3 | 20 |
| Floating point, 2 million iterations | 228 | 9.9 | 23 |
| Recursive sends (Fibonacci of 30) | 195 | 7.2 | 27 |
| Write 200,000 numbers to a WriteStream | 522 | 15.5 | 34 |
| Store 1 million new objects into 300,000 objects | 1,719 | 30.6 | 56 |
| 3 million writes to an Array | 574 | 8.7 | 66 |
| 2 million writes to an instance variable | 272 | 4.0 | 69 |
| The same, spread over 10,000 objects | 654 | 9.2 | 71 |
| Create 2 million objects | 1,446 | 14.8 | 97 |
| The same, spread over 300,000 objects | 1,449 | 10.3 | 141 |
| 100,000 exceptions signaled and handled | 3,224 | 15.1 | 214 |
| Add 400 exact fractions | 6,718 | 0.8 | 8,646 |

- **Where protoST wins:** its strings are immutable ropes, so concatenating does not copy the accumulated text; Cuis copies it at every step.
- **Where it nearly ties:** large-integer arithmetic and dictionaries, workloads in which the time is spent inside primitives and not in the interpreter.
- **Where it loses the most:** exact fractions, exceptions, object creation and writes to instance variables. The last two are the operations that protoCore's design makes more expensive.

### Concurrency: protoST actors and Smalltalk processes

protoST's actors give a speedup of between 2.9 and 7 times when spreading 8 jobs over 8 threads, but Cuis does the same 8 jobs on a single core between 1.3 and 28 times faster. In Cuis, 8 Smalltalk processes take the same time as sequential execution.

| 8 jobs of | protoST, sequential (ms) | protoST, 8 actors (ms) | Speedup | Cuis, 8 processes (ms) | Cuis against the actors |
| --- | --- | --- | --- | --- | --- |
| Fibonacci of 27 | 391 | 56 | 7.0 | 13.5 | 4.1 times faster |
| Create 500,000 objects | 5,048 | 965 | 5.2 | 34.4 | 28 |
| Grow an OrderedCollection to 300,000 | 1,278 | 415 | 3.1 | 53.3 | 7.8 |
| Dictionary with 100,000 keys | 490 | 168 | 2.9 | 130 | 1.3 |

| Messaging | protoST (ms) | Cuis (ms) | Cuis against protoST |
| --- | --- | --- | --- |
| 50,000 round trips: message to an actor, or two processes with SharedQueue | 605 | 12.8 | 47 times faster |
| 160,000 increments of a shared counter: 8 actors, or 8 processes with mutual exclusion | 342 | 5.8 | 59 |

Pure computation is what scales best in protoST (7 times with 8 threads). The workloads that create objects scale less, between 2.9 and 5.2 times.

### Collector under object creation

With 300,000 live objects, creating 10,000 objects takes between 6.9 and 30 ms in protoST depending on the batch, and between 0.06 and 0.1 ms in Cuis. On this workload Cuis's pauses are shorter; the case in which Cuis pauses more than protoCore is storing new objects into many old objects, measured in the previous section.

## Caveats and limits

### Claims in the protoCore documentation

- **“Cost per mutation: zero”.** There is no write barrier, but each write to a mutable allocates new cells and does a compare-and-swap on a shared shard. The measurements in this report put it between 23 and 834 ns.
- **Pauses of 30–250 μs.** They are per-component estimates, not measured percentiles; the documentation itself says so.
- **Comparison with ZGC, Shenandoah and Go.** The table in the documentation compares those estimates with collectors measured in production, which in addition compact and support arbitrary mutation.
- **Fragile invariant.** The lock-free queue and the lazy objects mutate outside the table, and each one needed its own correctness proof.

### Limits of this report

- **Prior art:** the search was not exhaustive; an equivalent system may exist that did not turn up.
- **GC:** the first series ran without collections and the second with the adaptive heap. The second does not separate GC pauses from operating system scheduling.
- **Random access:** uniform access is the worst case for the per-thread cache. A program with few hot objects would look more like the rows for 1 and 256 objects.
- **Native baseline:** it is a bare write, with no barrier. The runtime with a real write barrier it is compared against is the OpenSmalltalk VM.
- **Noise:** the machine had background load, and there were variations of up to 25% between runs.

## Sources

The benchmark code and the outputs of the runs are in the [protoCore-Cuis-Comparison](https://github.com/hernanwilkinson/protoCore-Cuis-Comparison) repository. The papers by Doligez and Leroy, Gamari and Dietz, and ORCA were read, as were sections 1 to 4 of Catalpa and the Clojure, Erlang, D and Hacker News pages. Of Huelsbergen and Larus only the abstract was read, and the Piumarta and Warth paper was not read.

- [protoCore](https://github.com/numaes/protoCore): `docs/GarbageCollector.md`, `docs/STW_ELIMINATION_RESEARCH.md`, `docs/Structural description/architecture/` and the code in `core/`.
- [Doligez and Leroy, “A concurrent, generational garbage collector for a multithreaded implementation of ML”, POPL 1993](https://xavierleroy.org/bibrefs/Doligez-Leroy-gc.html)
- [Huelsbergen and Larus, “A concurrent copying garbage collector for languages that distinguish (im)mutable data”, PPoPP 1993](https://infoscience.epfl.ch/record/192879?ln=en)
- [Gamari and Dietz, “Alligator Collector”, ISMM 2020](https://www.cs.unh.edu/~dietz/papers/gamari2020alligator.pdf)
- [Arnold and Marron, “Catalpa: GC for a Low-Variance Software Stack”, 2025](https://arxiv.org/abs/2509.13429)
- [Clebsch et al., “Orca: GC and type system co-design for actor languages”, 2017](https://www.doc.ic.ac.uk/~scd/ORCA_17.pdf)
- [Clojure: values, identity and state](https://clojure.org/state)
- [Discussion of CDGC, D's concurrent GC](https://digitalmars.com/d/archives/digitalmars/D/Has_anyone_ever_tested_CDGC_Concurrent_D_GC_140782.html)
- [Erlang: garbage collector documentation](https://www.erlang.org/doc/apps/erts/garbagecollection)
- [Piumarta and Warth, “Open, Extensible Object Models”, 2008](https://rd.springer.com/chapter/10.1007/978-3-540-89275-5_1)
- [Post by the author of protoCore on Hacker News](https://hn-svelte.vercel.app/item/46779973)
