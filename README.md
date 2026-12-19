# protoCore-Cuis-Comparison

**English** | [Español](README.es.md)

Benchmarks that compare protoCore and protoST with Cuis Smalltalk on the OpenSmalltalk VM. They are not part of protoCore or protoST: they use both already built, without modifying them.

The results and their analysis are in the report [protoCore: novelty of the GC and cost of mutable writes](report/report.en.md).

## Contents

| Folder | What it holds |
| --- | --- |
| `protocore/` | C++ benchmarks against the protoCore library: cost of writes to mutable objects, without GC and with GC |
| `protost/` | The workload suite in protoST: arithmetic, collections, objects, collector and actors |
| `cuis/` | The equivalent code for Cuis, as a package, and the scripts to run it without a window |
| `report/` | The report, in Spanish and English, with its charts and the script that draws them |
| `results/` | The output of the runs of December 18 and 19, 2026 on an Apple M4 Pro |

## protoCore (C++)

Requires protoCore built in Release mode. From this folder, with `PROTOCORE` pointing to the protoCore repository:

    clang++ -std=c++20 -O2 -I$PROTOCORE/headers protocore/mutable_write_bench.cpp -L$PROTOCORE/build -lprotoCore -Wl,-rpath,$PROTOCORE/build -o build/mutable_write_bench
    clang++ -std=c++20 -O2 -I$PROTOCORE/headers protocore/mutable_write_gc_bench.cpp -L$PROTOCORE/build -lprotoCore -Wl,-rpath,$PROTOCORE/build -o build/mutable_write_gc_bench

- `mutable_write_bench <mut|imm|native> <objects> <threads> <writes per thread>`: without GC.
- `mutable_write_gc_bench <mut|mutnew|imm> <gc|nogc> <objects> <threads> <seconds> [maximum writes per thread]`: with the adaptive heap and protoCore threads. `mutnew` stores a newly created object instead of an integer.

## protoST

    protost protost/comparison_benchmarks.st

Prints one line per workload: name, best time of 3 runs in microseconds, and a checksum that has to match the one from Cuis.

## Cuis

`cuis/ProtoCoreComparison.pck.st` is the `ProtoCoreComparison` package. Install it from the Cuis File List or with `CodePackageFile installPackage: 'cuis/ProtoCoreComparison.pck.st' asFileEntry`. It holds:

- `MutableWriteBenchmark` and its helper classes: the equivalent of the benchmarks in `protocore/`, with one or several Smalltalk processes.
- `ComparisonSuite`, `ComparisonWorkload` and `WorkloadPair`: the equivalent of `protost/comparison_benchmarks.st`.
- `MutableWriteBenchmarkTest` and `ComparisonWorkloadTest`: their tests.

In an image with the code loaded:

    | suite |
    suite := ComparisonSuite sizedAsInProtoST.
    String streamContents: [ :report |
        suite report: suite numberWorkloads on: report.
        suite report: suite collectionWorkloads on: report.
        suite report: suite objectWorkloads on: report.
        suite reportParallelWorkloadsOn: report.
        suite reportMessagingOn: report ]

To run the write benchmarks without a window, on a copy of a clean image:

    Squeak -headless Cuis.image -l cuis/ProtoCoreComparison.pck.st -s cuis/measure-single-process.st
    Squeak -headless Cuis.image -l cuis/ProtoCoreComparison.pck.st -s cuis/measure-processes.st

With `-l` the code is loaded without being registered as a package, which is enough for measuring. Both scripts write their report to a file relative to the Cuis user directory. Cuis 7.9 lacks `Time class>>utcMicrosecondClock`; `cuis/cuis-7.9-clock.st` defines it and is loaded first with another `-s`.

## Results

| File | Run |
| --- | --- |
| `results/protost.txt` | `comparison_benchmarks.st` on protoST 0.17.6 over protoCore 3.7.0 |
| `results/cuis.txt` | The same suite on Cuis 7.11 over the standard OpenSmalltalk VM |
| `results/cuis-clean-image.txt` | The write benchmarks on a clean Cuis 7.9 image, with one and with several processes |
