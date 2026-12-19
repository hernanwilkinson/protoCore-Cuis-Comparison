# protoCore: novedad del GC y costo de las escrituras mutables

[English](report.en.md) | **Español**

18 de diciembre de 2026 · Hernán Wilkinson

## Resumen

El recolector de basura de protoCore no introduce un principio nuevo: cada una de sus piezas tiene antecedentes publicados, algunos de 1993. Lo que no se encontró publicado es la combinación exacta, así que como diseño de ingeniería puede ser original.

El costo de ese diseño está en las escrituras. Una escritura a un objeto mutable cuesta entre 23 y 834 ns según cuántos objetos mutables vivos haya, con el GC activo o sin él, contra 12–53 ns de una actualización inmutable y 0,6–1,8 ns de una escritura nativa.

Frente a la OpenSmalltalk VM, medida con Cuis en la misma máquina, protoCore escribe entre 7 y 110 veces más lento, pero su pausa más larga fue de 3 ms donde la de Cuis llegó a 113 ms.

- **Alcance:** protoCore 3.7.0 ([repositorio](https://github.com/numaes/protoCore)), a partir de su documentación, su código y una compilación local en modo Release.
- **Novedad:** las ideas son conocidas; la combinación no aparece en la literatura revisada, y protoCore no tiene publicación ni revisión externa.
- **Costo:** la documentación afirma “costo por mutación: cero”. No hay write barrier, pero la escritura misma es entre 45 y 370 veces más cara que una escritura nativa, medida sin GC.
- **Límites:** la búsqueda de antecedentes no fue exhaustiva, y las mediciones son de una sola máquina con carga de fondo.

## Conclusión de rendimiento

protoCore es más lento que Cuis sobre la OpenSmalltalk VM en casi todo lo medido, tanto usado directamente desde C++ como a través de protoST. Lo que ofrece a cambio es paralelismo real y pausas que no crecen con la cantidad de escrituras.

| Qué se compara | Resultado frente a Cuis |
| --- | --- |
| Escritura a un objeto mutable, protoCore desde C++ | Entre 7 y 110 veces más lento, según cuántos mutables vivos haya |
| Actualización inmutable, protoCore desde C++ | Entre 2 y 4 veces más lento que copiar el objeto en Cuis |
| Programas de protoST, un thread | Mediana 27 veces más lento; de 1,5 a 8.600 veces según la carga |
| Concatenación de strings en protoST | 15 veces más rápido: el único caso a favor |
| 8 trabajos en 8 actores de protoST contra un núcleo de Cuis | Entre 1,3 y 28 veces más lento, aun con la aceleración de 2,9 a 7 veces de los actores |
| Mensajes entre actores contra SharedQueue entre procesos | Entre 47 y 59 veces más lento |
| Pausa más larga al guardar objetos nuevos en 65.536 objetos viejos o más | protoCore 3 ms; Cuis entre 33 y 113 ms |
| Un solo objeto escrito desde 8 hilos | protoCore cae 11 veces; Cuis no cambia, porque sus procesos nunca corren a la vez |

- **Dónde es más lento y cuánto:** en escrituras a objetos (70 a 140 veces en protoST), creación de objetos (97 veces), excepciones (214 veces) y fracciones (8.600 veces). En cálculo entero y envíos de mensajes, entre 8 y 27 veces.
- **Dónde se acerca:** enteros grandes (1,5 veces) y diccionarios (2,8 a 5 veces), y con 8 actores en la carga de diccionarios (1,3 veces).
- **Dónde gana:** concatenación de strings, y la pausa máxima cuando un programa escribe objetos nuevos en muchos objetos viejos.
- **Qué parte es del lenguaje y cuál del kernel:** protoST interpreta bytecode y la OpenSmalltalk VM compila a código nativo, así que la diferencia de 27 veces mide sobre todo eso. La parte atribuible al diseño de protoCore es la de las dos primeras filas, medida en C++ sin intérprete.
- **Cuántos núcleos harían falta:** con cálculo puro protoST escala casi linealmente, así que necesitaría unos 30 núcleos para igualar a un núcleo de Cuis en esa carga, y hoy su pool de actores tiene un tope de 8 threads.

## Qué es protoCore y cómo funciona su GC

protoCore es un kernel de runtime escrito en C++20: modelo de objetos basado en prototipos, manejo de memoria y threads nativos sin lock global. No es una máquina virtual completa, porque no tiene bytecode ni intérprete. Sobre él se construyen protoJS, protoPython, protoST, protoScala y protoClojure.

El mecanismo del GC, verificado en el código:

1. **Celdas inmutables.** Toda celda del heap mide 64 bytes y no cambia después de construida. “Modificar” una colección o un objeto devuelve una versión nueva que comparte estructura con la anterior.
2. **Un objeto mutable es una identidad.** Su celda solo guarda un número (`mutable_ref`). El estado actual es un objeto inmutable guardado en una tabla persistente con 256 raíces (shards).
3. **Escritura por compare-and-swap.** Cada escritura a un mutable construye un estado nuevo, copia el camino del árbol de su shard y publica la raíz nueva con un compare-and-swap (`core/object/ObjectAttributes.cpp`).
4. **Snapshot en la pausa.** El colector detiene los threads, copia las raíces de cada thread y los 256 punteros de la tabla, y los reanuda (`core/space/SpaceCollector.cpp`).
5. **Marcado y barrido concurrentes sin write barrier.** El marcador recorre solo el snapshot, que es un grafo inmutable, mientras los threads siguen escribiendo en la tabla viva.

La pausa depende de la cantidad de threads y de la profundidad de sus pilas, no del tamaño del heap. El precio es basura flotante: lo que deja de ser alcanzable después del snapshot se libera en el ciclo siguiente.

## Antecedentes de cada idea

Cada pieza del diseño tiene un antecedente conocido. La última columna dice cuánto de cada fuente se leyó para este informe.

| Idea en protoCore | Antecedente | Qué dice la fuente | Verificación |
| --- | --- | --- | --- |
| Identidad separada del estado, con valores inmutables | El modelo de identidad, estado y valor de Clojure ([clojure.org](https://clojure.org/about/state)) | Una identidad tiene un estado, que es un valor inmutable en un momento dado; se cambia con refs y agents. No habla de GC | Página leída. Que los atoms usan compare-and-swap se cita de memoria |
| Tabla que lleva de la identidad al estado | La object table de Smalltalk-80 | En protoCore es persistente y solo para los mutables | De memoria |
| Aprovechar la distinción mutable/inmutable en un GC concurrente | [Doligez y Leroy, POPL 1993](https://xavierleroy.org/publi/concurrent-gc.pdf), para Concurrent Caml Light | Los inmutables se alocan en un heap privado por thread y los mutables en el heap compartido, que se colecta con mark-and-sweep concurrente. Cada modificación sombrea el valor viejo y el nuevo, y copia al heap compartido lo que se asigna | Paper leído |
| Trato distinto de mutables e inmutables en un colector concurrente que copia | [Huelsbergen y Larus, PPoPP 1993](https://infoscience.epfl.ch/record/192879?ln=en), para ML | Un inmutable se puede leer del original o de la copia; un mutable, siempre de la copia. Pausas menores a 20 ms | Solo el resumen; el texto completo no estuvo accesible |
| Barreras solo donde hay mutación | El colector Alligator de GHC ([Gamari y Dietz, ISMM 2020](https://www.cs.unh.edu/~dietz/papers/gamari2020alligator.pdf)) | Marcado concurrente por snapshot-at-the-beginning, mantenido con una write barrier que solo actúa durante el marcado. La mutación tiene tres orígenes: la pila, la actualización de thunks y los arreglos y celdas mutables | Paper leído |
| Snapshot real en lugar de barrera | El GC concurrente de D, opcional desde la [versión 2.098 (2021)](https://dlang.org/changelog/2.098.0.html) en sistemas POSIX | Un proceso hijo creado con `fork` marca el heap mientras la aplicación sigue; reduce el stop-the-world a cambio de más memoria. El snapshot lo da el copy-on-write de páginas del sistema operativo | Changelog y [discusión de 2011](https://digitalmars.com/d/archives/digitalmars/D/Has_anyone_ever_tested_CDGC_Concurrent_D_GC_140782.html) leídos |
| Snapshot barato copiando la raíz de una estructura persistente | Bases de datos copy-on-write y MVCC, como LMDB y Datomic | — | De memoria |
| Sin barreras gracias a la inmutabilidad, con heap propio | [Erlang](https://www.erlang.org/doc/apps/erts/garbagecollection): un heap generacional por proceso | El heap viejo no puede apuntar al joven porque los términos son inmutables; los mensajes se copian | Documentación leída |
| Sin barreras gracias a la inmutabilidad, sin mutación | [Catalpa, el GC de Bosque (2025)](https://arxiv.org/abs/2509.13429) | El lenguaje es inmutable y sin ciclos: nursery que copia y reference counting para lo viejo, sin barreras ni remembered sets. Mediana de pausa menor a 133 μs | Secciones 1 a 4 leídas |
| Sin barreras gracias al sistema de tipos | [ORCA, el GC de Pony (2017)](https://www.doc.ic.ac.uk/~scd/ORCA_17.pdf) | Un heap por actor, sin barreras de lectura ni escritura; los objetos compartidos se cuentan con mensajes entre actores. La inmutabilidad es profunda y permanente | Paper leído |

### Qué sería propio de protoCore

No se encontró otro runtime que ponga todo el estado mutable en un mapa persistente con pocas raíces y use la copia de esas raíces como snapshot para marcar concurrentemente un heap compartido entre threads.

- Erlang y Pony evitan el problema aislando heaps por proceso o por actor, y Bosque eliminando la mutación.
- GHC y el colector de Doligez y Leroy comparten el heap, pero piden trabajo al programa en cada escritura a un mutable: una write barrier en GHC, sombreado y copia en Doligez y Leroy.
- El GC de D obtiene el snapshot del sistema operativo, por páginas, no de la estructura de datos.

La versión vieja del árbol que retiene el snapshot cumple el mismo papel que el registro de una barrera de borrado (snapshot-at-the-beginning): la actualización persistente hace de barrera implícita.

Sobre protoCore mismo solo se encontró un [post del autor en Hacker News](https://hn-svelte.vercel.app/item/46779973) con cuatro comentarios y ninguna objeción al diseño; no hay paper ni evaluación independiente. Los trabajos relacionados que cita el paper de GHC tampoco incluyen un diseño sin barreras basado en concentrar la mutación.

## Runtimes y máquinas virtuales similares

Ninguno de los sistemas revisados junta las tres características de protoCore: kernel para varios lenguajes, objetos por prototipos e inmutabilidad con threads nativos sin lock global. Estas comparaciones se hacen de memoria, salvo donde hay enlace.

| Parecido | Sistemas | Diferencia principal |
| --- | --- | --- |
| Un kernel común para varios lenguajes | Parrot, GraalVM/Truffle, Eclipse OMR, MMTk | Incluyen intérprete o compilador, o solo el manejo de memoria; ninguno impone inmutabilidad |
| Prototipos y shapes compartidos | Self, V8 | Objetos mutables en el lugar, con write barriers |
| Kernel mínimo de objetos, embebible | El modelo de [Piumarta y Warth (2008)](https://rd.springer.com/chapter/10.1007/978-3-540-89275-5_1) | Sin GC propio ni modelo de concurrencia |
| Inmutabilidad con estructuras persistentes | Clojure, Erlang/BEAM | Clojure delega el GC en la JVM; BEAM aísla un heap por proceso y copia los mensajes |

## Mediciones: costo de las escrituras mutables

Escribir en un objeto mutable cuesta entre 23 y 29 ns cuando hay pocos mutables vivos y sube a 640–830 ns con 262.144, con el GC activo o sin él. Las mediciones se hicieron el 18 de diciembre de 2026 en una Apple M4 Pro, con protoCore 3.7.0 compilado en Release con Apple clang 21.

![Una escritura mutable pasa de 23 a 834 ns al crecer los mutables vivos](charts/write-cost.es.svg)

*Medición propia · Apple M4 Pro · 18 de diciembre de 2026 · el nativo se midió sin GC*

### Benchmark del repositorio

`attribute_lookup_benchmark` (modos `mut` y `upd`) escribe siempre sobre un único objeto mutable, que es el caso más favorable. Reporta la mejor de 5 repeticiones.

| Escenario | 4 atributos (ns) | 16 atributos (ns) |
| --- | --- | --- |
| Lectura de mutable | 5,0 | 5,8 |
| Escritura + lectura de mutable, 1 objeto | 28,8 | 39,4 |
| Actualización inmutable + lectura, 1 objeto | 15,8 | 26,9 |
| Actualización inmutable + lectura, 65.536 objetos | 33,7 | 91,3 |
| Escritura nativa en el lugar + lectura | 0,35–1,5 | 0,35–2,4 |

### Sin GC: un thread, variando la cantidad de mutables vivos

El repositorio no mide más de un mutable ni escrituras concurrentes, así que se escribió un benchmark auxiliar, que no forma parte del repositorio. Escribe un atributo en objetos elegidos al azar, de 4 atributos cada uno. Los valores son nanosegundos por escritura, mediana de 5 repeticiones.

| Objetos vivos | Mutable (ns) | Inmutable (ns) | Nativo (ns) |
| --- | --- | --- | --- |
| 1 | 29 | 22 | 0,6 |
| 256 | 28 | 20 | 0,6 |
| 4.096 | 106 | 16 | 0,8 |
| 65.536 | 444 | 28 | 1,2 |
| 262.144 | 639 | 51 | 1,8 |

El salto a partir de 4.096 coincide con dos efectos: los objetos ya no entran en la caché por thread de 1.024 entradas, y cada escritura copia un camino más largo en el árbol de su shard.

### Sin GC: varios threads sobre los mismos mutables

Millones de escrituras por segundo, sumando todos los threads (mejor de 5 repeticiones).

| Objetos vivos | 1 thread | 2 threads | 4 threads | 8 threads |
| --- | --- | --- | --- | --- |
| 1 | 35 | 18 | 12 | 6 |
| 4.096 | 11 | 17 | 26 | 40 |
| 65.536 | 2,4 | 4,9 | 8,8 | 15 |

- **Un solo objeto compartido:** el rendimiento total cae al agregar threads. Con 8, cada escritura tarda unos 1.460 ns por los reintentos del compare-and-swap.
- **Muchos objetos:** escala, pero menos que linealmente: 3,8 veces con 8 threads sobre 4.096 objetos.
- **Referencia con 8 threads sobre 4.096 objetos:** las actualizaciones inmutables llegan a 376 millones por segundo y las escrituras nativas a 2.076 millones.

### Con el GC activo

Con el colector funcionando, el costo por escritura queda en el mismo orden: de 23 ns con un mutable vivo a 834 ns con 262.144. Un segundo benchmark auxiliar imita la forma de un intérprete: threads creados por protoCore, “llamadas” de 64 escrituras en un contexto hijo, un safepoint entre llamadas y el heap adaptativo que usan los runtimes (`enableAdaptiveHeap`, límite inicial de 128 MiB). Cada configuración corrió 5 segundos.

En la columna inmutable, cada operación actualiza un objeto inmutable al azar y descarta la versión nueva.

| Objetos vivos | Mutable (ns) | Inmutable (ns) | Colecciones en 5 s (mutable) |
| --- | --- | --- | --- |
| 1 | 23 | 12 | 413 |
| 256 | 29 | 12 | 279 |
| 4.096 | 104 | 13 | 172 |
| 65.536 | 527 | 18 | 66 |
| 262.144 | 834 | 53 | 13 |

El mismo arnés sin GC dio 28, 114 y 475 ns para 1, 4.096 y 65.536 objetos: el colector no cambia el costo de la escritura en más de un 20 %.

![Con un solo mutable compartido, 8 threads escriben 11 veces menos que 1](charts/thread-throughput.es.svg)

*Medición propia · Apple M4 Pro · 18 de diciembre de 2026 · 5 segundos por configuración*

Millones de escrituras mutables por segundo, sumando todos los threads:

| Objetos vivos | 1 thread | 2 threads | 4 threads | 8 threads |
| --- | --- | --- | --- | --- |
| 1 | 44 | 19 | 8,1 | 3,9 |
| 4.096 | 9,6 | 10 | 21 | 33 |
| 65.536 | 1,9 | 2,5 | 5,1 | 13 |

Con 8 threads sobre 4.096 objetos, las actualizaciones inmutables llegan a 190 millones por segundo, y el heap crece de 128 MiB a entre 1,5 y 2 GiB.

Duración de una llamada de 64 escrituras mutables, en microsegundos:

| Configuración | p50 | p99 | p99,9 | Máximo |
| --- | --- | --- | --- | --- |
| 1 thread, 4.096 objetos | 6,1 | 19 | 25 | 352 |
| 1 thread, 65.536 objetos | 32 | 61 | 73 | 181 |
| 8 threads, 4.096 objetos | 13 | 42 | 90 | 35.346 |
| 8 threads, 65.536 objetos | 38 | 81 | 141 | 10.681 |

Con un thread, la llamada más lenta de cada corrida tardó entre 0,2 y 2,6 ms; con 8 threads, entre 10 y 35 ms. Ese máximo junta la pausa del GC, la espera por memoria libre y la planificación del sistema operativo, que este benchmark no separa.

## Comparación con la OpenSmalltalk VM usando Cuis

En la OpenSmalltalk VM una escritura en el lugar cuesta entre 3 y 8 ns, entre 7 y 110 veces menos que una escritura mutable de protoCore. En cambio, cuando las escrituras guardan objetos nuevos en muchos objetos viejos, su colector generacional hizo pausas de entre 33 y 113 ms según la imagen, contra 3 ms en protoCore.

El benchmark de Cuis repite el experimento en la misma máquina: objetos con 4 variables de instancia, escrituras a objetos elegidos al azar en tandas de 6.400, 3 segundos por variante. Corrió sin interfaz gráfica en una imagen limpia de Cuis 7.9, sobre la VM estándar (OpenSmalltalk Cog Spur de 64 bits para ARM, del 19 de octubre de 2026).

![Escribir en el lugar en Cuis cuesta entre 7 y 110 veces menos que en protoCore](charts/protocore-vs-cuis.es.svg)

*Medición propia · Apple M4 Pro · 18 de diciembre de 2026 · Cuis 7.9 sobre la OpenSmalltalk VM estándar*

Nanosegundos por operación, con un thread:

| Objetos vivos | Cuis: solo recorrer | Cuis: escribir en el lugar | Cuis: copia modificada | protoCore: mutable | protoCore: inmutable |
| --- | --- | --- | --- | --- | --- |
| 1 | 3,3 | 3,3 | 6,8 | 23 | 12 |
| 256 | 3,1 | 3,2 | 6,6 | 29 | 12 |
| 4.096 | 3,2 | 3,3 | 7,6 | 104 | 13 |
| 65.536 | 4,2 | 5,7 | 9,5 | 527 | 18 |
| 262.144 | 6,0 | 7,7 | 14 | 834 | 53 |

- **Escritura en el lugar:** unos 3 ns de cada cifra de Cuis son el bucle, el indexado y el envío del mensaje, que es lo que mide la columna “solo recorrer”. La asignación misma agrega entre 0 y 1,7 ns.
- **Actualización sin mutar:** copiar el objeto con una variable cambiada cuesta en Cuis entre 2 y 4 veces menos que la actualización inmutable de protoCore, scavenges incluidos.

### Guardar objetos nuevos en objetos viejos

Este es el caso en que un colector generacional necesita su write barrier: la VM tiene que recordar cada objeto viejo que apunta a uno joven. En protoCore, la misma variante guarda un objeto recién creado en un mutable.

| Objetos vivos | Cuis (ns) | Cuis: tanda más lenta (ms) | protoCore (ns) | protoCore: llamada más lenta (ms) |
| --- | --- | --- | --- | --- |
| 1 | 6,6 | 1,2 | 28 | 0,6 |
| 256 | 6,4 | 1,3 | 32 | 0,3 |
| 4.096 | 6,6 | 1,3 | 116 | 0,3 |
| 65.536 | 33 | 33 | 561 | 3,1 |
| 262.144 | 40 | 48 | 816 | 0,4 |

- **Cuis se degrada con muchos objetos:** con 65.536 objetos hizo 2.961 scavenges que ocuparon 1,5 de los 3 segundos, más 12 colecciones completas. Con hasta 4.096 objetos no hubo ninguna colección completa.
- **protoCore no cambia:** guardar un objeto nuevo cuesta lo mismo que guardar un entero, y su pausa más larga no depende de cuántos objetos se escriben.
- **Aun así, Cuis es más rápido en promedio:** entre 14 y 20 veces en el peor caso medido.

### En la imagen de trabajo, por el servidor MCP

La misma medición, repetida dentro de una imagen de trabajo de Cuis 7.11 con muchos paquetes cargados, da costos por escritura dentro de un 15 % de los de la imagen limpia. Corrió sobre la misma VM estándar, evaluada a través del servidor MCP de la imagen, 3 segundos por variante.

| Objetos vivos | Solo recorrer (ns) | Escribir en el lugar (ns) | Copia modificada (ns) | Guardar objetos nuevos (ns) | Objetos nuevos: tanda más lenta (ms) |
| --- | --- | --- | --- | --- | --- |
| 1 | 3,1 | 3,7 | 7,3 | 7,3 | 0,4 |
| 256 | 2,9 | 3,6 | 7,0 | 7,4 | 1,3 |
| 4.096 | 3,1 | 3,8 | 7,9 | 7,1 | 1,2 |
| 65.536 | 4,1 | 4,9 | 9,6 | 27 | 96 |
| 262.144 | 5,4 | 6,3 | 12 | 38 | 113 |

La diferencia está en las pausas: al guardar objetos nuevos en 65.536 objetos o más, la tanda más lenta tardó entre 96 y 113 ms, contra 33 a 48 ms en la imagen limpia. Coincide con una colección completa, que recorre toda la imagen, y la de trabajo es más grande.

### Con procesos de Smalltalk

Agregar procesos de Smalltalk no cambia el total de escrituras por segundo: son hilos que la VM reparte sobre un único thread nativo. Los procesos de igual prioridad no se interrumpen entre sí, así que en el benchmark cada uno cede el procesador después de cada tanda de 6.400 escrituras. Cada configuración corrió 2 segundos.

Millones de escrituras en el lugar por segundo, sumando los procesos:

| Entorno | Objetos vivos | 1 proceso | 2 procesos | 4 procesos | 8 procesos |
| --- | --- | --- | --- | --- | --- |
| Imagen de trabajo | 1 | 261 | 261 | 261 | 262 |
| Imagen de trabajo | 4.096 | 257 | 259 | 256 | 258 |
| Imagen de trabajo | 65.536 | 203 | 206 | 206 | 205 |
| Imagen limpia | 1 | 300 | 303 | 304 | 302 |
| Imagen limpia | 4.096 | 299 | 295 | 299 | 300 |
| Imagen limpia | 65.536 | 190 | 197 | 197 | 197 |

- **Ni escala ni se degrada:** con un solo objeto compartido Cuis mantiene unos 260 a 300 millones por segundo con cualquier cantidad de procesos, donde protoCore cae de 44 a 3,9 con 8 threads. Los procesos de Smalltalk no compiten por el objeto porque nunca corren a la vez.
- **Tampoco aprovecha los núcleos:** con 4.096 objetos protoCore sube de 9,6 a 33 millones por segundo con 8 threads; Cuis queda en unos 258.
- **Guardar objetos nuevos en 65.536 objetos** dio entre 30 y 84 millones por segundo según la corrida, sin una tendencia que se pueda atribuir a la cantidad de procesos: las corridas comparten los mismos objetos y el estado del colector se arrastra de una a otra.

### Qué no es comparable

- **Threads:** la OpenSmalltalk VM ejecuta los procesos de Smalltalk en un solo thread nativo, así que el escalado con threads de protoCore no tiene equivalente. La medición con procesos de Smalltalk muestra eso mismo, no un escalado comparable.
- **Modelo de objetos:** una variable de instancia de Smalltalk tiene posición fija; protoCore busca el atributo por nombre.
- **Tamaño de la tanda:** el reloj de Cuis tiene resolución de microsegundos, así que sus tandas son de 6.400 escrituras y las llamadas de protoCore de 64. Solo se comparan las más lentas, que están dominadas por la pausa.
- **VM de LiveTyping:** registra los tipos en cada asignación; con 4.096 objetos la escritura en el lugar costó allí entre 16 y 25 ns. No se usó para la comparación.

## protoST frente a Cuis

protoST, el lenguaje con sintaxis de Smalltalk construido sobre protoCore, corre las mismas cargas entre 1,5 y 8.600 veces más lento que Cuis en un thread, con una mediana de 27 veces. Solo gana en una de 19: concatenar strings, 15 veces más rápido.

La batería se escribió para esta comparación, porque los benchmarks que trae protoST son muy chicos y miden el proceso entero, con su arranque. Cada carga tiene el mismo código en los dos lenguajes y responde un checksum, que coincidió en todos los casos. Se reporta el mejor tiempo de 3 corridas.

- **protoST:** versión 0.17.6 sobre protoCore 3.7.0. Ejecuta bytecode en un intérprete, sin compilar a código nativo.
- **Cuis:** versión 7.11 sobre la OpenSmalltalk VM estándar, que compila a código nativo. Se midió dentro de una imagen de trabajo.

![protoST es más lento que Cuis en 18 de 19 cargas; la mediana es 27 veces](charts/protost-vs-cuis.es.svg)

*Medición propia · Apple M4 Pro · 19 de diciembre de 2026 · mejor de 3 corridas por carga*

### Cálculo, colecciones y objetos, con un thread

| Carga | protoST (ms) | Cuis (ms) | protoST frente a Cuis |
| --- | --- | --- | --- |
| Concatenar 50.000 strings | 21,6 | 323 | 15 veces más rápido |
| Enteros grandes: 200 productos de 300 factores | 16,7 | 11,2 | 1,5 veces más lento |
| Dictionary con 300.000 claves enteras | 173 | 62,7 | 2,8 |
| Set con 200.000 elementos | 164 | 33,9 | 4,8 |
| Dictionary con 100.000 claves String | 257 | 49,1 | 5,2 |
| Aritmética entera, 3 millones de iteraciones | 133 | 16,6 | 8,0 |
| collect:, select: e inject:into: sobre 500.000 | 193 | 16,2 | 12 |
| Crecer un OrderedCollection a 1 millón | 230 | 11,3 | 20 |
| Punto flotante, 2 millones de iteraciones | 228 | 9,9 | 23 |
| Envíos recursivos (Fibonacci de 30) | 195 | 7,2 | 27 |
| Escribir 200.000 números en un WriteStream | 522 | 15,5 | 34 |
| Guardar 1 millón de objetos nuevos en 300.000 objetos | 1.719 | 30,6 | 56 |
| 3 millones de escrituras en un Array | 574 | 8,7 | 66 |
| 2 millones de escrituras a una variable de instancia | 272 | 4,0 | 69 |
| Lo mismo, repartido en 10.000 objetos | 654 | 9,2 | 71 |
| Crear 2 millones de objetos | 1.446 | 14,8 | 97 |
| Lo mismo, repartido en 300.000 objetos | 1.449 | 10,3 | 141 |
| 100.000 excepciones señaladas y manejadas | 3.224 | 15,1 | 214 |
| Sumar 400 fracciones exactas | 6.718 | 0,8 | 8.646 |

- **Donde gana protoST:** sus strings son ropes inmutables, así que concatenar no copia el texto acumulado; Cuis lo copia en cada paso.
- **Donde casi empata:** la aritmética de enteros grandes y los diccionarios, cargas en las que el tiempo se va dentro de primitivas y no en el intérprete.
- **Donde más pierde:** fracciones exactas, excepciones, creación de objetos y escrituras a variables de instancia. Las dos últimas son las operaciones que el diseño de protoCore encarece.

### Concurrencia: actores de protoST y procesos de Smalltalk

Los actores de protoST aceleran entre 2,9 y 7 veces al repartir 8 trabajos en 8 threads, pero Cuis hace los mismos 8 trabajos en un solo núcleo entre 1,3 y 28 veces más rápido. En Cuis, 8 procesos de Smalltalk tardan lo mismo que la ejecución secuencial.

| 8 trabajos de | protoST, secuencial (ms) | protoST, 8 actores (ms) | Aceleración | Cuis, 8 procesos (ms) | Cuis frente a los actores |
| --- | --- | --- | --- | --- | --- |
| Fibonacci de 27 | 391 | 56 | 7,0 | 13,5 | 4,1 veces más rápido |
| Crear 500.000 objetos | 5.048 | 965 | 5,2 | 34,4 | 28 |
| Crecer un OrderedCollection a 300.000 | 1.278 | 415 | 3,1 | 53,3 | 7,8 |
| Dictionary con 100.000 claves | 490 | 168 | 2,9 | 130 | 1,3 |

| Mensajería | protoST (ms) | Cuis (ms) | Cuis frente a protoST |
| --- | --- | --- | --- |
| 50.000 idas y vueltas: mensaje a un actor, o dos procesos con SharedQueue | 605 | 12,8 | 47 veces más rápido |
| 160.000 incrementos de un contador compartido: 8 actores, u 8 procesos con exclusión mutua | 342 | 5,8 | 59 |

El cálculo puro es lo que mejor escala en protoST (7 veces con 8 threads). Las cargas que crean objetos escalan menos, entre 2,9 y 5,2 veces.

### Colector bajo creación de objetos

Con 300.000 objetos vivos, crear 10.000 objetos tarda en protoST entre 6,9 y 30 ms según la tanda, y en Cuis entre 0,06 y 0,1 ms. En esta carga las pausas de Cuis son menores; el caso en que Cuis pausa más que protoCore es el de guardar objetos nuevos en muchos objetos viejos, medido en la sección anterior.

## Reparos y límites

### Afirmaciones de la documentación de protoCore

- **“Costo por mutación: cero”.** No hay write barrier, pero cada escritura a un mutable aloca celdas nuevas y hace un compare-and-swap sobre un shard compartido. Las mediciones de este informe la ubican entre 23 y 834 ns.
- **Pausas de 30–250 μs.** Son estimaciones por componente, no percentiles medidos; la propia documentación lo aclara.
- **Comparación con ZGC, Shenandoah y Go.** La tabla de la documentación compara esas estimaciones con colectores medidos en producción, que además compactan y admiten mutación arbitraria.
- **Invariante frágil.** La cola lock-free y los objetos lazy mutan fuera de la tabla, y cada uno necesitó su propia prueba de corrección.

### Límites de este informe

- **Antecedentes:** la búsqueda no fue exhaustiva; puede existir un sistema equivalente que no apareció.
- **GC:** la primera serie corrió sin colecciones y la segunda con el heap adaptativo. La segunda no separa las pausas del GC de la planificación del sistema operativo.
- **Acceso al azar:** el acceso uniforme es el peor caso para la caché por thread. Un programa con pocos objetos calientes se parecería más a las filas de 1 y 256 objetos.
- **Baseline nativo:** es una escritura a secas, sin barrera. El runtime con write barrier real contra el que se compara es la OpenSmalltalk VM.
- **Ruido:** la máquina tenía carga de fondo, y entre corridas hubo variaciones de hasta un 25 %.

## Fuentes

El código de los benchmarks y las salidas de las corridas están en el repositorio [protoCore-Cuis-Comparison](https://github.com/hernanwilkinson/protoCore-Cuis-Comparison). Se leyeron los papers de Doligez y Leroy, Gamari y Dietz, y ORCA, las secciones 1 a 4 de Catalpa, y las páginas de Clojure, Erlang, D y Hacker News. De Huelsbergen y Larus solo se leyó el resumen, y el de Piumarta y Warth no se leyó.

- [protoCore](https://github.com/numaes/protoCore): `docs/GarbageCollector.md`, `docs/STW_ELIMINATION_RESEARCH.md`, `docs/Structural description/architecture/` y el código de `core/`.
- [Doligez y Leroy, “A concurrent, generational garbage collector for a multithreaded implementation of ML”, POPL 1993](https://xavierleroy.org/bibrefs/Doligez-Leroy-gc.html)
- [Huelsbergen y Larus, “A concurrent copying garbage collector for languages that distinguish (im)mutable data”, PPoPP 1993](https://infoscience.epfl.ch/record/192879?ln=en)
- [Gamari y Dietz, “Alligator Collector”, ISMM 2020](https://www.cs.unh.edu/~dietz/papers/gamari2020alligator.pdf)
- [Arnold y Marron, “Catalpa: GC for a Low-Variance Software Stack”, 2025](https://arxiv.org/abs/2509.13429)
- [Clebsch y otros, “Orca: GC and type system co-design for actor languages”, 2017](https://www.doc.ic.ac.uk/~scd/ORCA_17.pdf)
- [Clojure: valores, identidad y estado](https://clojure.org/state)
- [Discusión sobre CDGC, el GC concurrente de D](https://digitalmars.com/d/archives/digitalmars/D/Has_anyone_ever_tested_CDGC_Concurrent_D_GC_140782.html)
- [Erlang: documentación del garbage collector](https://www.erlang.org/doc/apps/erts/garbagecollection)
- [Piumarta y Warth, “Open, Extensible Object Models”, 2008](https://rd.springer.com/chapter/10.1007/978-3-540-89275-5_1)
- [Post del autor de protoCore en Hacker News](https://hn-svelte.vercel.app/item/46779973)
