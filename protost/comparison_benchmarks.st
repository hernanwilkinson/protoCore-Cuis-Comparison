"comparison_benchmarks.st: the workloads of the protoST / Cuis comparison.
 Each workload answers a checksum that must match the one Cuis computes for
 the same workload, so a workload that failed or computed something else
 cannot look fast. Prints one line per workload: name, best microseconds out
 of three runs, checksum. Run: protost comparison_benchmarks.st"

Object subclass: #WorkloadPair instanceVariableNames: 'first second'.

WorkloadPair class >> first: aFirstValue second: aSecondValue
  ^ self new initializeFirst: aFirstValue second: aSecondValue

WorkloadPair >> initializeFirst: aFirstValue second: aSecondValue
  first := aFirstValue.
  second := aSecondValue

WorkloadPair >> first
  ^ first

WorkloadPair >> replaceFirstWith: aValue
  first := aValue

Object subclass: #ComparisonWorkload instanceVariableNames: 'count'.

ComparisonWorkload >> initialize
  count := 0

ComparisonWorkload >> microsecondClock
  ^ Time microsecondClockValue

ComparisonWorkload >> count
  ^ count

ComparisonWorkload >> increment
  count := count + 1

ComparisonWorkload >> echo: anObject
  ^ anObject

ComparisonWorkload >> fibonacci: anInteger
  ^ anInteger < 2
    ifTrue: [ anInteger ]
    ifFalse: [ (self fibonacci: anInteger - 1) + (self fibonacci: anInteger - 2) ]

ComparisonWorkload >> integerArithmetic: aCount
  | sum |
  sum := 0.
  1 to: aCount do: [ :number | sum := sum + (number * 3 \\ 7) + (number // 5) ].
  ^ sum

ComparisonWorkload >> largeIntegerProducts: aCount
  | total |
  total := 0.
  aCount timesRepeat: [
    total := total + (((1 to: 300) inject: 1 into: [ :product :number | product * number ]) \\ 1000007) ].
  ^ total

ComparisonWorkload >> floatSeries: aCount
  | sum |
  sum := 0.0.
  1 to: aCount do: [ :number | sum := sum + (1.0 / (number * number)) ].
  ^ (sum * 1000000) truncated

ComparisonWorkload >> fractionSeries: aCount
  | sum |
  sum := 0.
  1 to: aCount do: [ :number | sum := sum + (1 / number) ].
  ^ sum numerator \\ 1000007

ComparisonWorkload >> orderedCollectionGrowth: aCount
  | numbers sum |
  numbers := OrderedCollection new.
  1 to: aCount do: [ :number | numbers add: number ].
  sum := 0.
  numbers do: [ :number | sum := sum + number ].
  ^ sum

ComparisonWorkload >> arrayStores: aCount
  | slots sum |
  slots := Array new: 1000 withAll: 0.
  1 to: aCount do: [ :number | slots at: number \\ 1000 + 1 put: number ].
  sum := 0.
  slots do: [ :number | sum := sum + number ].
  ^ sum

ComparisonWorkload >> dictionaryAccess: aCount
  | doubles sum |
  doubles := Dictionary new.
  1 to: aCount do: [ :number | doubles at: number put: number * 2 ].
  sum := 0.
  1 to: aCount do: [ :number | sum := sum + (doubles at: number) ].
  ^ sum

ComparisonWorkload >> stringKeyedDictionaryAccess: aCount
  | doubles sum |
  doubles := Dictionary new.
  1 to: aCount do: [ :number | doubles at: 'key' , number printString put: number * 2 ].
  sum := 0.
  1 to: aCount do: [ :number | sum := sum + (doubles at: 'key' , number printString) ].
  ^ sum

ComparisonWorkload >> setMembership: aCount
  | multiples found |
  multiples := Set new.
  1 to: aCount do: [ :number | multiples add: number * 3 ].
  found := 0.
  1 to: aCount * 3 do: [ :number | (multiples includes: number) ifTrue: [ found := found + 1 ] ].
  ^ found

ComparisonWorkload >> collectionPipeline: aCount
  ^ (((1 to: aCount) asOrderedCollection collect: [ :number | number * 2 ])
    select: [ :number | number \\ 3 = 0 ])
    inject: 0 into: [ :sum :number | sum + number ]

ComparisonWorkload >> stringStreaming: aCount
  | stream |
  stream := WriteStream on: String new.
  1 to: aCount do: [ :number | stream nextPutAll: number printString; nextPutAll: ', ' ].
  ^ stream contents size

ComparisonWorkload >> stringConcatenation: aCount
  | text |
  text := ''.
  1 to: aCount do: [ :number | text := text , 'x' ].
  ^ text size

ComparisonWorkload >> evenNumberErrorDescription
  ^ 'The number is even'

ComparisonWorkload >> exceptionHandling: aCount
  | handled |
  handled := 0.
  1 to: aCount do: [ :number |
    [ number even ifTrue: [ Error signal: self evenNumberErrorDescription ] ]
      on: Error
      do: [ :anError | handled := handled + 1 ] ].
  ^ handled

ComparisonWorkload >> objectChurn: aCount
  | sum |
  sum := 0.
  1 to: aCount do: [ :number | sum := sum + (WorkloadPair first: number second: number + 1) first ].
  ^ sum

ComparisonWorkload >> instanceVariableUpdates: aCount
  count := 0.
  1 to: aCount do: [ :number | self increment ].
  ^ count

ComparisonWorkload >> pairs: aCount
  ^ ((1 to: aCount) collect: [ :number | WorkloadPair first: number second: number ]) asArray

ComparisonWorkload >> updates: aCount onPairs: aPairCollection
  | sum |
  1 to: aCount do: [ :number |
    (aPairCollection at: number \\ aPairCollection size + 1) replaceFirstWith: number ].
  sum := 0.
  aPairCollection do: [ :pair | sum := sum + pair first ].
  ^ sum

ComparisonWorkload >> newObjectUpdates: aCount onPairs: aPairCollection
  1 to: aCount do: [ :number |
    (aPairCollection at: number \\ aPairCollection size + 1)
      replaceFirstWith: (WorkloadPair first: number second: number) ].
  ^ (aPairCollection at: 1) first first

ComparisonWorkload >> batchMicrosecondsChurning: aBatchCount
  | fastest slowest |
  fastest := 1000000000.
  slowest := 0.
  aBatchCount timesRepeat: [ | start elapsed |
    start := self microsecondClock.
    self objectChurn: 10000.
    elapsed := self microsecondClock - start.
    fastest := fastest min: elapsed.
    slowest := slowest max: elapsed ].
  ^ Array with: fastest with: slowest

ComparisonWorkload >> send: aCount incrementsTo: aCounter
  aCount timesRepeat: [ aCounter increment ].
  ^ aCount

| workload measure pairs manyPairs sequentially inParallel counter |
workload := ComparisonWorkload new.
measure := [ :name :block | | best result |
  best := 1000000000000.
  3 timesRepeat: [ | start elapsed |
    start := Time microsecondClockValue.
    result := block value.
    elapsed := Time microsecondClockValue - start.
    best := best min: elapsed ].
  (name , ' ' , best printString , ' ' , result printString) displayNl ].

'# single thread: name, best microseconds of 3, checksum' displayNl.
measure value: 'fibonacci-30' value: [ workload fibonacci: 30 ].
measure value: 'integer-arithmetic-3M' value: [ workload integerArithmetic: 3000000 ].
measure value: 'large-integer-products-200' value: [ workload largeIntegerProducts: 200 ].
measure value: 'float-series-2M' value: [ workload floatSeries: 2000000 ].
measure value: 'fraction-series-400' value: [ workload fractionSeries: 400 ].
measure value: 'ordered-collection-growth-1M' value: [ workload orderedCollectionGrowth: 1000000 ].
measure value: 'array-stores-3M' value: [ workload arrayStores: 3000000 ].
measure value: 'dictionary-access-300k' value: [ workload dictionaryAccess: 300000 ].
measure value: 'string-keyed-dictionary-100k' value: [ workload stringKeyedDictionaryAccess: 100000 ].
measure value: 'set-membership-200k' value: [ workload setMembership: 200000 ].
measure value: 'collection-pipeline-500k' value: [ workload collectionPipeline: 500000 ].
measure value: 'string-streaming-200k' value: [ workload stringStreaming: 200000 ].
measure value: 'string-concatenation-50k' value: [ workload stringConcatenation: 50000 ].
measure value: 'exception-handling-100k' value: [ workload exceptionHandling: 100000 ].
measure value: 'object-churn-2M' value: [ workload objectChurn: 2000000 ].
measure value: 'instance-variable-updates-2M' value: [ workload instanceVariableUpdates: 2000000 ].
pairs := workload pairs: 10000.
measure value: 'updates-2M-on-10k-objects' value: [ workload updates: 2000000 onPairs: pairs ].
manyPairs := workload pairs: 300000.
measure value: 'updates-2M-on-300k-objects' value: [ workload updates: 2000000 onPairs: manyPairs ].
measure value: 'new-object-updates-1M-on-300k-objects' value: [ workload newObjectUpdates: 1000000 onPairs: manyPairs ].

'# collector: fastest and slowest batch of 10000 allocations, 300 batches, with 300k live objects' displayNl.
measure value: 'churn-batches-with-live-set' value: [ workload batchMicrosecondsChurning: 300 ].

'# concurrency: name, best microseconds of 3, checksum' displayNl.
sequentially := [ :block | (1 to: 8) inject: 0 into: [ :sum :workerNumber | sum + (block value: ComparisonWorkload new) ] ].
inParallel := [ :block | | futures |
  futures := (1 to: 8) collect: [ :workerNumber | block value: ComparisonWorkload new asActor ].
  futures inject: 0 into: [ :sum :future | sum + future wait ] ].
measure value: 'fibonacci-27-x8-sequential' value: [ sequentially value: [ :worker | worker fibonacci: 27 ] ].
measure value: 'fibonacci-27-x8-actors' value: [ inParallel value: [ :worker | worker fibonacci: 27 ] ].
measure value: 'object-churn-500k-x8-sequential' value: [ sequentially value: [ :worker | worker objectChurn: 500000 ] ].
measure value: 'object-churn-500k-x8-actors' value: [ inParallel value: [ :worker | worker objectChurn: 500000 ] ].
measure value: 'collection-growth-300k-x8-sequential' value: [ sequentially value: [ :worker | worker orderedCollectionGrowth: 300000 ] ].
measure value: 'collection-growth-300k-x8-actors' value: [ inParallel value: [ :worker | worker orderedCollectionGrowth: 300000 ] ].
measure value: 'dictionary-access-100k-x8-sequential' value: [ sequentially value: [ :worker | worker dictionaryAccess: 100000 ] ].
measure value: 'dictionary-access-100k-x8-actors' value: [ inParallel value: [ :worker | worker dictionaryAccess: 100000 ] ].
measure value: 'round-trips-50k' value: [ | echoer |
  echoer := ComparisonWorkload new asActor.
  (1 to: 50000) inject: 0 into: [ :sum :number | sum + (echoer echo: number) wait ] ].
measure value: 'shared-counter-8x20k' value: [
  counter := ComparisonWorkload new asActor.
  inParallel value: [ :worker | worker send: 20000 incrementsTo: counter ].
  counter count wait ].
