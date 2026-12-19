# protoCore-Cuis-Comparison

[English](README.md) | **Español**

Benchmarks que comparan protoCore y protoST con Cuis Smalltalk sobre la OpenSmalltalk VM. No forman parte de protoCore ni de protoST: los usan ya compilados, sin modificarlos.

Los resultados y su análisis están en el informe [protoCore: novedad del GC y costo de las escrituras mutables](report/report.es.md).

## Contenido

| Carpeta | Qué tiene |
| --- | --- |
| `protocore/` | Benchmarks en C++ contra la biblioteca de protoCore: costo de las escrituras a objetos mutables, sin GC y con GC |
| `protost/` | La batería de cargas en protoST: cálculo, colecciones, objetos, colector y actores |
| `cuis/` | El código equivalente para Cuis, como paquete, y los scripts para correrlo sin interfaz gráfica |
| `report/` | El informe, en español y en inglés, con sus gráficos y el script que los dibuja |
| `results/` | Las salidas de las corridas del 18 y 19 de diciembre de 2026 en una Apple M4 Pro |

## protoCore (C++)

Requiere protoCore compilado en Release. Desde esta carpeta, con `PROTOCORE` apuntando al repo de protoCore:

    clang++ -std=c++20 -O2 -I$PROTOCORE/headers protocore/mutable_write_bench.cpp -L$PROTOCORE/build -lprotoCore -Wl,-rpath,$PROTOCORE/build -o build/mutable_write_bench
    clang++ -std=c++20 -O2 -I$PROTOCORE/headers protocore/mutable_write_gc_bench.cpp -L$PROTOCORE/build -lprotoCore -Wl,-rpath,$PROTOCORE/build -o build/mutable_write_gc_bench

- `mutable_write_bench <mut|imm|native> <objetos> <threads> <escrituras por thread>`: sin GC.
- `mutable_write_gc_bench <mut|mutnew|imm> <gc|nogc> <objetos> <threads> <segundos> [máximo de escrituras por thread]`: con el heap adaptativo y threads de protoCore. `mutnew` guarda un objeto recién creado en lugar de un entero.

## protoST

    protost protost/comparison_benchmarks.st

Imprime una línea por carga: nombre, mejor tiempo de 3 corridas en microsegundos, y un checksum que tiene que coincidir con el de Cuis.

## Cuis

`cuis/ProtoCoreComparison.pck.st` es el paquete `ProtoCoreComparison`. Se instala desde el File List de Cuis o con `CodePackageFile installPackage: 'cuis/ProtoCoreComparison.pck.st' asFileEntry`. Contiene:

- `MutableWriteBenchmark` y sus clases auxiliares: el equivalente de los benchmarks de `protocore/`, con uno o varios procesos de Smalltalk.
- `ComparisonSuite`, `ComparisonWorkload` y `WorkloadPair`: el equivalente de `protost/comparison_benchmarks.st`.
- `MutableWriteBenchmarkTest` y `ComparisonWorkloadTest`: sus tests.

En una imagen con el código cargado:

    | suite |
    suite := ComparisonSuite sizedAsInProtoST.
    String streamContents: [ :report |
        suite report: suite numberWorkloads on: report.
        suite report: suite collectionWorkloads on: report.
        suite report: suite objectWorkloads on: report.
        suite reportParallelWorkloadsOn: report.
        suite reportMessagingOn: report ]

Para correr los benchmarks de escrituras sin interfaz gráfica, sobre una copia de una imagen limpia:

    Squeak -headless Cuis.image -l cuis/ProtoCoreComparison.pck.st -s cuis/measure-single-process.st
    Squeak -headless Cuis.image -l cuis/ProtoCoreComparison.pck.st -s cuis/measure-processes.st

Con `-l` el código se carga sin registrarse como paquete, que alcanza para medir. Los dos scripts escriben su reporte en un archivo relativo al directorio de usuario de Cuis. En Cuis 7.9 falta `Time class>>utcMicrosecondClock`; `cuis/cuis-7.9-clock.st` lo define y se carga antes con otro `-s`.

## Resultados

| Archivo | Corrida |
| --- | --- |
| `results/protost.txt` | `comparison_benchmarks.st` en protoST 0.17.6 sobre protoCore 3.7.0 |
| `results/cuis.txt` | La misma batería en Cuis 7.11 sobre la OpenSmalltalk VM estándar |
| `results/cuis-clean-image.txt` | Los benchmarks de escrituras en una imagen limpia de Cuis 7.9, con uno y con varios procesos |
