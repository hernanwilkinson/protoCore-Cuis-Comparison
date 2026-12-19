'From Cuis7.11 [latest update: #8442] on 19 December 2026 at 3:33:34 pm'!
'Description Export the Cuis code as the ProtoCoreComparison package'!
!provides: 'ProtoCoreComparison' '0.0.0'!
SystemOrganization addCategory: #ProtoCoreComparison!


!classDefinition: #CollectorActivity category: #ProtoCoreComparison!
Object subclass: #CollectorActivity
	instanceVariableNames: 'scavenges scavengeMilliseconds fullCollections fullCollectionMilliseconds'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ProtoCoreComparison'!
!classDefinition: 'CollectorActivity class' category: #ProtoCoreComparison!
CollectorActivity class
	instanceVariableNames: ''!

!classDefinition: #ComparisonSuite category: #ProtoCoreComparison!
Object subclass: #ComparisonSuite
	instanceVariableNames: 'pairs manyPairs'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ProtoCoreComparison'!
!classDefinition: 'ComparisonSuite class' category: #ProtoCoreComparison!
ComparisonSuite class
	instanceVariableNames: ''!

!classDefinition: #ComparisonWorkload category: #ProtoCoreComparison!
Object subclass: #ComparisonWorkload
	instanceVariableNames: 'count'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ProtoCoreComparison'!
!classDefinition: 'ComparisonWorkload class' category: #ProtoCoreComparison!
ComparisonWorkload class
	instanceVariableNames: ''!

!classDefinition: #MutableWriteBenchmark category: #ProtoCoreComparison!
Object subclass: #MutableWriteBenchmark
	instanceVariableNames: 'subjects positions'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ProtoCoreComparison'!
!classDefinition: 'MutableWriteBenchmark class' category: #ProtoCoreComparison!
MutableWriteBenchmark class
	instanceVariableNames: ''!

!classDefinition: #WorkloadPair category: #ProtoCoreComparison!
Object subclass: #WorkloadPair
	instanceVariableNames: 'first second'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ProtoCoreComparison'!
!classDefinition: 'WorkloadPair class' category: #ProtoCoreComparison!
WorkloadPair class
	instanceVariableNames: ''!

!classDefinition: #WriteBenchmarkMeasurement category: #ProtoCoreComparison!
Object subclass: #WriteBenchmarkMeasurement
	instanceVariableNames: 'writes batchMicroseconds wallMicroseconds collectorActivity'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ProtoCoreComparison'!
!classDefinition: 'WriteBenchmarkMeasurement class' category: #ProtoCoreComparison!
WriteBenchmarkMeasurement class
	instanceVariableNames: ''!

!classDefinition: #WriteBenchmarkSubject category: #ProtoCoreComparison!
Object subclass: #WriteBenchmarkSubject
	instanceVariableNames: 'first second third fourth'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ProtoCoreComparison'!
!classDefinition: 'WriteBenchmarkSubject class' category: #ProtoCoreComparison!
WriteBenchmarkSubject class
	instanceVariableNames: ''!

!classDefinition: #ComparisonWorkloadTest category: #ProtoCoreComparison!
TestCase subclass: #ComparisonWorkloadTest
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ProtoCoreComparison'!
!classDefinition: 'ComparisonWorkloadTest class' category: #ProtoCoreComparison!
ComparisonWorkloadTest class
	instanceVariableNames: ''!

!classDefinition: #MutableWriteBenchmarkTest category: #ProtoCoreComparison!
TestCase subclass: #MutableWriteBenchmarkTest
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ProtoCoreComparison'!
!classDefinition: 'MutableWriteBenchmarkTest class' category: #ProtoCoreComparison!
MutableWriteBenchmarkTest class
	instanceVariableNames: ''!


!CollectorActivity methodsFor: 'initialization' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
initializeScavenges: aScavengeCount scavengeMilliseconds: aScavengeDuration fullCollections: aFullCollectionCount fullCollectionMilliseconds: aFullCollectionDuration

	scavenges := aScavengeCount.
	scavengeMilliseconds := aScavengeDuration.
	fullCollections := aFullCollectionCount.
	fullCollectionMilliseconds := aFullCollectionDuration! !

!CollectorActivity methodsFor: 'accessing' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
fullCollectionMilliseconds

	^fullCollectionMilliseconds! !

!CollectorActivity methodsFor: 'accessing' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
fullCollections

	^fullCollections! !

!CollectorActivity methodsFor: 'accessing' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
scavengeMilliseconds

	^scavengeMilliseconds! !

!CollectorActivity methodsFor: 'accessing' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
scavenges

	^scavenges! !

!CollectorActivity methodsFor: 'comparing' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
since: anEarlierActivity

	^self class
		scavenges: scavenges - anEarlierActivity scavenges
		scavengeMilliseconds: scavengeMilliseconds - anEarlierActivity scavengeMilliseconds
		fullCollections: fullCollections - anEarlierActivity fullCollections
		fullCollectionMilliseconds: fullCollectionMilliseconds - anEarlierActivity fullCollectionMilliseconds! !

!CollectorActivity methodsFor: 'printing' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
printOn: aStream

	aStream
		print: scavenges;
		nextPutAll: ' scavenges in ';
		print: scavengeMilliseconds;
		nextPutAll: ' ms, ';
		print: fullCollections;
		nextPutAll: ' full collections in ';
		print: fullCollectionMilliseconds;
		nextPutAll: ' ms'! !

!CollectorActivity class methodsFor: 'instance creation' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
current

	"The virtual machine parameters 9 and 10 count the scavenges and their milliseconds, 7 and 8 the full collections and theirs, all since start up"

	^self
		scavenges: (Smalltalk vmParameterAt: 9)
		scavengeMilliseconds: (Smalltalk vmParameterAt: 10)
		fullCollections: (Smalltalk vmParameterAt: 7)
		fullCollectionMilliseconds: (Smalltalk vmParameterAt: 8)! !

!CollectorActivity class methodsFor: 'instance creation' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
scavenges: aScavengeCount scavengeMilliseconds: aScavengeDuration fullCollections: aFullCollectionCount fullCollectionMilliseconds: aFullCollectionDuration

	^self new
		initializeScavenges: aScavengeCount
		scavengeMilliseconds: aScavengeDuration
		fullCollections: aFullCollectionCount
		fullCollectionMilliseconds: aFullCollectionDuration! !

!ComparisonSuite methodsFor: 'initialization' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
initializePairs: aPairCollection manyPairs: aLargerPairCollection

	pairs := aPairCollection.
	manyPairs := aLargerPairCollection! !

!ComparisonSuite methodsFor: 'accessing' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
workerCount

	^8! !

!ComparisonSuite methodsFor: 'workloads' stamp: ' 19/Dec/2026, 12:26:43 pm (UTC)'!
collectionWorkloads

	^{
		'ordered-collection-growth-1M' -> [ :workload | workload orderedCollectionGrowth: 1000000 ].
		'array-stores-3M' -> [ :workload | workload arrayStores: 3000000 ].
		'dictionary-access-300k' -> [ :workload | workload dictionaryAccess: 300000 ].
		'string-keyed-dictionary-100k' -> [ :workload | workload stringKeyedDictionaryAccess: 100000 ].
		'set-membership-200k' -> [ :workload | workload setMembership: 200000 ].
		'collection-pipeline-500k' -> [ :workload | workload collectionPipeline: 500000 ].
		'string-streaming-200k' -> [ :workload | workload stringStreaming: 200000 ].
		'string-concatenation-50k' -> [ :workload | workload stringConcatenation: 50000 ].
		'exception-handling-100k' -> [ :workload | workload exceptionHandling: 100000 ] }! !

!ComparisonSuite methodsFor: 'workloads' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
numberWorkloads

	^{
		'fibonacci-30' -> [ :workload | workload fibonacci: 30 ].
		'integer-arithmetic-3M' -> [ :workload | workload integerArithmetic: 3000000 ].
		'large-integer-products-200' -> [ :workload | workload largeIntegerProducts: 200 ].
		'float-series-2M' -> [ :workload | workload floatSeries: 2000000 ].
		'fraction-series-400' -> [ :workload | workload fractionSeries: 400 ] }! !

!ComparisonSuite methodsFor: 'workloads' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
objectWorkloads

	^{
		'object-churn-2M' -> [ :workload | workload objectChurn: 2000000 ].
		'instance-variable-updates-2M' -> [ :workload | workload instanceVariableUpdates: 2000000 ].
		'updates-2M-on-10k-objects' -> [ :workload | workload updates: 2000000 onPairs: pairs ].
		'updates-2M-on-300k-objects' -> [ :workload | workload updates: 2000000 onPairs: manyPairs ].
		'new-object-updates-1M-on-300k-objects' -> [ :workload | workload newObjectUpdates: 1000000 onPairs: manyPairs ].
		'churn-batches-with-live-set' -> [ :workload | workload batchMicrosecondsChurning: 300 ] }! !

!ComparisonSuite methodsFor: 'workloads' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
parallelWorkloads

	^{
		'fibonacci-27-x8' -> [ :worker | worker fibonacci: 27 ].
		'object-churn-500k-x8' -> [ :worker | worker objectChurn: 500000 ].
		'collection-growth-300k-x8' -> [ :worker | worker orderedCollectionGrowth: 300000 ].
		'dictionary-access-100k-x8' -> [ :worker | worker dictionaryAccess: 100000 ] }! !

!ComparisonSuite methodsFor: 'concurrency' stamp: ' 19/Dec/2026, 12:26:08 pm (UTC)'!
roundTrips: aCount

	| requests replies echoer sum |

	requests := SharedQueue new.
	replies := SharedQueue new.
	echoer := [ [ replies nextPut: (ComparisonWorkload new echo: requests next) ] repeat ] newProcess.
	echoer resume.
	sum := (1 to: aCount) inject: 0 into: [ :partialSum :number |
		requests nextPut: number.
		partialSum + replies next ].
	echoer terminate.

	^sum! !

!ComparisonSuite methodsFor: 'concurrency' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
sharedCounterIncrements: anIncrementCount

	| counter mutualExclusion |

	counter := ComparisonWorkload new.
	mutualExclusion := Semaphore forMutualExclusion.
	self sumOverWorkersRunningInProcesses: [ :worker |
		anIncrementCount timesRepeat: [ mutualExclusion critical: [ counter increment ] ].
		anIncrementCount ].

	^counter count! !

!ComparisonSuite methodsFor: 'concurrency' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
sumOverWorkersRunningInProcesses: aWorkloadBlock

	| results |

	results := SharedQueue new.
	self workerCount timesRepeat: [
		[ results nextPut: (aWorkloadBlock value: ComparisonWorkload new) ] fork ].

	^(1 to: self workerCount) inject: 0 into: [ :sum :workerNumber | sum + results next ]! !

!ComparisonSuite methodsFor: 'concurrency' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
sumOverWorkersRunningSequentially: aWorkloadBlock

	^(1 to: self workerCount)
		inject: 0
		into: [ :sum :workerNumber | sum + (aWorkloadBlock value: ComparisonWorkload new) ]! !

!ComparisonSuite methodsFor: 'reporting' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
measure: aName running: aWorkloadBlock on: aStream

	| best result |

	best := SmallInteger maxVal.
	3 timesRepeat: [ | start |
		start := Time utcMicrosecondClock.
		result := aWorkloadBlock value.
		best := best min: Time utcMicrosecondClock - start ].
	aStream nextPutAll: aName; space; print: best; space; print: result; newLine! !

!ComparisonSuite methodsFor: 'reporting' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
report: aNamedWorkloadCollection on: aStream

	aNamedWorkloadCollection do: [ :namedWorkload |
		self
			measure: namedWorkload key
			running: [ namedWorkload value value: ComparisonWorkload new ]
			on: aStream ]! !

!ComparisonSuite methodsFor: 'reporting' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
reportMessagingOn: aStream

	self measure: 'round-trips-50k' running: [ self roundTrips: 50000 ] on: aStream.
	self measure: 'shared-counter-8x20k' running: [ self sharedCounterIncrements: 20000 ] on: aStream! !

!ComparisonSuite methodsFor: 'reporting' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
reportParallelWorkloadsOn: aStream

	self parallelWorkloads do: [ :namedWorkload |
		self
			measure: namedWorkload key , '-sequential'
			running: [ self sumOverWorkersRunningSequentially: namedWorkload value ]
			on: aStream.
		self
			measure: namedWorkload key , '-processes'
			running: [ self sumOverWorkersRunningInProcesses: namedWorkload value ]
			on: aStream ]! !

!ComparisonSuite class methodsFor: 'instance creation' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
pairs: aPairCollection manyPairs: aLargerPairCollection

	^self new initializePairs: aPairCollection manyPairs: aLargerPairCollection! !

!ComparisonSuite class methodsFor: 'instance creation' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
sizedAsInProtoST

	^self
		pairs: (ComparisonWorkload new pairs: 10000)
		manyPairs: (ComparisonWorkload new pairs: 300000)! !

!ComparisonWorkload methodsFor: 'initialization' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
initialize

	count := 0! !

!ComparisonWorkload methodsFor: 'accessing' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
count

	^count! !

!ComparisonWorkload methodsFor: 'accessing' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
microsecondClock

	^Time utcMicrosecondClock! !

!ComparisonWorkload methodsFor: 'counting' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
increment

	count := count + 1! !

!ComparisonWorkload methodsFor: 'concurrency' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
echo: anObject

	^anObject! !

!ComparisonWorkload methodsFor: 'numbers' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
fibonacci: anInteger

	^anInteger < 2
		ifTrue: [ anInteger ]
		ifFalse: [ (self fibonacci: anInteger - 1) + (self fibonacci: anInteger - 2) ]! !

!ComparisonWorkload methodsFor: 'numbers' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
floatSeries: aCount

	| sum |

	sum := 0.0.
	1 to: aCount do: [ :number | sum := sum + (1.0 / (number * number)) ].

	^(sum * 1000000) truncated! !

!ComparisonWorkload methodsFor: 'numbers' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
fractionSeries: aCount

	| sum |

	sum := 0.
	1 to: aCount do: [ :number | sum := sum + (1 / number) ].

	^sum numerator \\ 1000007! !

!ComparisonWorkload methodsFor: 'numbers' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
integerArithmetic: aCount

	| sum |

	sum := 0.
	1 to: aCount do: [ :number | sum := sum + (number * 3 \\ 7) + (number // 5) ].

	^sum! !

!ComparisonWorkload methodsFor: 'numbers' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
largeIntegerProducts: aCount

	| total |

	total := 0.
	aCount timesRepeat: [
		total := total + (((1 to: 300) inject: 1 into: [ :product :number | product * number ]) \\ 1000007) ].

	^total! !

!ComparisonWorkload methodsFor: 'collections' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
arrayStores: aCount

	| slots sum |

	slots := Array new: 1000 withAll: 0.
	1 to: aCount do: [ :number | slots at: number \\ 1000 + 1 put: number ].
	sum := 0.
	slots do: [ :number | sum := sum + number ].

	^sum! !

!ComparisonWorkload methodsFor: 'collections' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
collectionPipeline: aCount

	^(((1 to: aCount) asOrderedCollection collect: [ :number | number * 2 ])
		select: [ :number | number \\ 3 = 0 ])
		inject: 0 into: [ :sum :number | sum + number ]! !

!ComparisonWorkload methodsFor: 'collections' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
dictionaryAccess: aCount

	| doubles sum |

	doubles := Dictionary new.
	1 to: aCount do: [ :number | doubles at: number put: number * 2 ].
	sum := 0.
	1 to: aCount do: [ :number | sum := sum + (doubles at: number) ].

	^sum! !

!ComparisonWorkload methodsFor: 'collections' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
orderedCollectionGrowth: aCount

	| numbers sum |

	numbers := OrderedCollection new.
	1 to: aCount do: [ :number | numbers add: number ].
	sum := 0.
	numbers do: [ :number | sum := sum + number ].

	^sum! !

!ComparisonWorkload methodsFor: 'collections' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
setMembership: aCount

	| multiples found |

	multiples := Set new.
	1 to: aCount do: [ :number | multiples add: number * 3 ].
	found := 0.
	1 to: aCount * 3 do: [ :number | (multiples includes: number) ifTrue: [ found := found + 1 ] ].

	^found! !

!ComparisonWorkload methodsFor: 'collections' stamp: ' 19/Dec/2026, 12:26:43 pm (UTC)'!
stringConcatenation: aCount

	| text |

	text := ''.
	1 to: aCount do: [ :number | text := text , 'x' ].

	^text size! !

!ComparisonWorkload methodsFor: 'collections' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
stringKeyedDictionaryAccess: aCount

	| doubles sum |

	doubles := Dictionary new.
	1 to: aCount do: [ :number | doubles at: 'key' , number printString put: number * 2 ].
	sum := 0.
	1 to: aCount do: [ :number | sum := sum + (doubles at: 'key' , number printString) ].

	^sum! !

!ComparisonWorkload methodsFor: 'collections' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
stringStreaming: aCount

	| stream |

	stream := WriteStream on: String new.
	1 to: aCount do: [ :number | stream nextPutAll: number printString; nextPutAll: ', ' ].

	^stream contents size! !

!ComparisonWorkload methodsFor: 'objects' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
batchMicrosecondsChurning: aBatchCount

	| fastest slowest |

	fastest := 1000000000.
	slowest := 0.
	aBatchCount timesRepeat: [ | start elapsed |
		start := self microsecondClock.
		self objectChurn: 10000.
		elapsed := self microsecondClock - start.
		fastest := fastest min: elapsed.
		slowest := slowest max: elapsed ].

	^Array with: fastest with: slowest! !

!ComparisonWorkload methodsFor: 'objects' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
instanceVariableUpdates: aCount

	count := 0.
	1 to: aCount do: [ :number | self increment ].

	^count! !

!ComparisonWorkload methodsFor: 'objects' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
newObjectUpdates: aCount onPairs: aPairCollection

	1 to: aCount do: [ :number |
		(aPairCollection at: number \\ aPairCollection size + 1)
			replaceFirstWith: (WorkloadPair first: number second: number) ].

	^(aPairCollection at: 1) first first! !

!ComparisonWorkload methodsFor: 'objects' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
objectChurn: aCount

	| sum |

	sum := 0.
	1 to: aCount do: [ :number | sum := sum + (WorkloadPair first: number second: number + 1) first ].

	^sum! !

!ComparisonWorkload methodsFor: 'objects' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
pairs: aCount

	^((1 to: aCount) collect: [ :number | WorkloadPair first: number second: number ]) asArray! !

!ComparisonWorkload methodsFor: 'objects' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
updates: aCount onPairs: aPairCollection

	| sum |

	1 to: aCount do: [ :number |
		(aPairCollection at: number \\ aPairCollection size + 1) replaceFirstWith: number ].
	sum := 0.
	aPairCollection do: [ :pair | sum := sum + pair first ].

	^sum! !

!ComparisonWorkload methodsFor: 'exceptions' stamp: ' 19/Dec/2026, 12:26:43 pm (UTC)'!
evenNumberErrorDescription

	^'The number is even'! !

!ComparisonWorkload methodsFor: 'exceptions' stamp: ' 19/Dec/2026, 12:26:43 pm (UTC)'!
exceptionHandling: aCount

	| handled |

	handled := 0.
	1 to: aCount do: [ :number |
		[ number even ifTrue: [ Error signal: self evenNumberErrorDescription ] ]
			on: Error
			do: [ :anError | handled := handled + 1 ] ].

	^handled! !

!MutableWriteBenchmark methodsFor: 'initialization' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
initializeSubjects: aSubjectCollection positions: aPositionCollection

	subjects := aSubjectCollection.
	positions := aPositionCollection! !

!MutableWriteBenchmark methodsFor: 'accessing' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
writesPerBatch

	^6400! !

!MutableWriteBenchmark methodsFor: 'measuring' stamp: ' 18/Dec/2026, 8:15:09 pm (UTC)'!
measureAllocatingDuring: aNumberOfSeconds

	^self measure: [ :aBatchStart | self allocateFrom: aBatchStart ] during: aNumberOfSeconds! !

!MutableWriteBenchmark methodsFor: 'measuring' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
measureTraversingDuring: aNumberOfSeconds

	^self measure: [ :aBatchStart | self traverseFrom: aBatchStart ] during: aNumberOfSeconds! !

!MutableWriteBenchmark methodsFor: 'measuring' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
measureUpdatingFunctionallyDuring: aNumberOfSeconds

	^self measure: [ :aBatchStart | self updateFunctionallyFrom: aBatchStart ] during: aNumberOfSeconds! !

!MutableWriteBenchmark methodsFor: 'measuring' stamp: ' 18/Dec/2026, 8:39:11 pm (UTC)'!
measureUpdatingFunctionallyDuring: aNumberOfSeconds withProcesses: aProcessCount

	^self
		measure: [ :aBatchStart | self updateFunctionallyFrom: aBatchStart ]
		during: aNumberOfSeconds
		withProcesses: aProcessCount! !

!MutableWriteBenchmark methodsFor: 'measuring' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
measureWritingInPlaceDuring: aNumberOfSeconds

	^self measure: [ :aBatchStart | self writeInPlaceFrom: aBatchStart ] during: aNumberOfSeconds! !

!MutableWriteBenchmark methodsFor: 'measuring' stamp: ' 18/Dec/2026, 8:39:11 pm (UTC)'!
measureWritingInPlaceDuring: aNumberOfSeconds withProcesses: aProcessCount

	^self
		measure: [ :aBatchStart | self writeInPlaceFrom: aBatchStart ]
		during: aNumberOfSeconds
		withProcesses: aProcessCount! !

!MutableWriteBenchmark methodsFor: 'measuring' stamp: ' 18/Dec/2026, 8:15:09 pm (UTC)'!
measureWritingNewObjectsInPlaceDuring: aNumberOfSeconds

	^self measure: [ :aBatchStart | self writeNewObjectsInPlaceFrom: aBatchStart ] during: aNumberOfSeconds! !

!MutableWriteBenchmark methodsFor: 'measuring' stamp: ' 18/Dec/2026, 8:39:11 pm (UTC)'!
measureWritingNewObjectsInPlaceDuring: aNumberOfSeconds withProcesses: aProcessCount

	^self
		measure: [ :aBatchStart | self writeNewObjectsInPlaceFrom: aBatchStart ]
		during: aNumberOfSeconds
		withProcesses: aProcessCount! !

!MutableWriteBenchmark methodsFor: 'measuring - private' stamp: ' 18/Dec/2026, 8:15:09 pm (UTC)'!
batchStartAfter: aBatchStart

	| nextBatchStart |

	nextBatchStart := aBatchStart + self writesPerBatch.

	^nextBatchStart + self writesPerBatch > positions size
		ifTrue: [ 1 ]
		ifFalse: [ nextBatchStart ]! !

!MutableWriteBenchmark methodsFor: 'measuring - private' stamp: ' 18/Dec/2026, 8:39:11 pm (UTC)'!
batchStartForProcess: aProcessNumber

	^(aProcessNumber - 1) * self writesPerBatch + 1! !

!MutableWriteBenchmark methodsFor: 'measuring - private' stamp: ' 18/Dec/2026, 8:39:11 pm (UTC)'!
measure: aBatchBlock during: aNumberOfSeconds

	^self measure: aBatchBlock during: aNumberOfSeconds withProcesses: 1! !

!MutableWriteBenchmark methodsFor: 'measuring - private' stamp: ' 18/Dec/2026, 8:39:11 pm (UTC)'!
measure: aBatchBlock during: aNumberOfSeconds withProcesses: aProcessCount

	| batchMicrosecondsByProcess activityBefore start |

	Smalltalk garbageCollect.
	batchMicrosecondsByProcess := (1 to: aProcessCount) collect: [ :processNumber | OrderedCollection new ].
	activityBefore := CollectorActivity current.
	start := Time utcMicrosecondClock.
	self
		run: aBatchBlock
		until: start + (aNumberOfSeconds * 1000000)
		recordingEachProcessOn: batchMicrosecondsByProcess.

	^self
		measurementOf: batchMicrosecondsByProcess
		wallMicroseconds: Time utcMicrosecondClock - start
		collectorActivity: (CollectorActivity current since: activityBefore)! !

!MutableWriteBenchmark methodsFor: 'measuring - private' stamp: ' 18/Dec/2026, 8:39:11 pm (UTC)'!
measurementOf: aBatchDurationCollections wallMicroseconds: aWallDuration collectorActivity: aCollectorActivity

	| batchMicroseconds |

	batchMicroseconds := aBatchDurationCollections
		inject: #()
		into: [ :allDurations :processDurations | allDurations , processDurations asArray ].

	^WriteBenchmarkMeasurement
		writes: batchMicroseconds size * self writesPerBatch
		batchMicroseconds: batchMicroseconds
		wallMicroseconds: aWallDuration
		collectorActivity: aCollectorActivity! !

!MutableWriteBenchmark methodsFor: 'measuring - private' stamp: ' 18/Dec/2026, 8:39:11 pm (UTC)'!
run: aBatchBlock until: aDeadline recordingEachProcessOn: aBatchDurationCollections

	| finished |

	finished := Semaphore new.
	aBatchDurationCollections withIndexDo: [ :batchMicroseconds :processNumber |
		[
			self
				runBatches: aBatchBlock
				until: aDeadline
				from: (self batchStartForProcess: processNumber)
				recordingOn: batchMicroseconds.
			finished signal ] fork ].
	aBatchDurationCollections size timesRepeat: [ finished wait ]! !

!MutableWriteBenchmark methodsFor: 'measuring - private' stamp: ' 18/Dec/2026, 8:39:11 pm (UTC)'!
runBatches: aBatchBlock until: aDeadline from: aBatchStart recordingOn: aBatchDurationCollection

	"Processes of the same priority do not preempt each other, so each one yields after every batch to let the others run"

	| batchStart |

	batchStart := aBatchStart.
	[
		aBatchDurationCollection add: (Time microsecondsToRun: [ aBatchBlock value: batchStart ]).
		batchStart := self batchStartAfter: batchStart.
		Processor yield.
		Time utcMicrosecondClock < aDeadline ] whileTrue! !

!MutableWriteBenchmark methodsFor: 'batches' stamp: ' 18/Dec/2026, 8:15:09 pm (UTC)'!
allocateFrom: aBatchStart

	"The baseline to subtract from writing new objects in place: the traversal plus the allocation of the object to write"

	aBatchStart to: aBatchStart + self writesPerBatch - 1 do: [ :position |
		(subjects at: (positions at: position)) first.
		Object new ]! !

!MutableWriteBenchmark methodsFor: 'batches' stamp: ' 18/Dec/2026, 8:15:09 pm (UTC)'!
traverseFrom: aBatchStart

	"The same loop, indexing and message send as the writing batches, without the write: the baseline to subtract from them"

	aBatchStart to: aBatchStart + self writesPerBatch - 1 do: [ :position |
		(subjects at: (positions at: position)) first ]! !

!MutableWriteBenchmark methodsFor: 'batches' stamp: ' 18/Dec/2026, 8:15:09 pm (UTC)'!
updateFunctionallyFrom: aBatchStart

	aBatchStart to: aBatchStart + self writesPerBatch - 1 do: [ :position |
		(subjects at: (positions at: position)) withFirstReplacedBy: position ]! !

!MutableWriteBenchmark methodsFor: 'batches' stamp: ' 18/Dec/2026, 8:15:09 pm (UTC)'!
writeInPlaceFrom: aBatchStart

	aBatchStart to: aBatchStart + self writesPerBatch - 1 do: [ :position |
		(subjects at: (positions at: position)) replaceFirstWith: position ]! !

!MutableWriteBenchmark methodsFor: 'batches' stamp: ' 18/Dec/2026, 8:15:09 pm (UTC)'!
writeNewObjectsInPlaceFrom: aBatchStart

	"Each write stores a young object in an old one, which is the store the virtual machine has to remember"

	aBatchStart to: aBatchStart + self writesPerBatch - 1 do: [ :position |
		(subjects at: (positions at: position)) replaceFirstWith: Object new ]! !

!MutableWriteBenchmark class methodsFor: 'instance creation' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
subjectCount: aSubjectCount

	self assertIsStrictlyPositive: aSubjectCount.

	^self new
		initializeSubjects: (self subjectsCounting: aSubjectCount)
		positions: (self randomPositionsUpTo: aSubjectCount)! !

!MutableWriteBenchmark class methodsFor: 'assertions' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
assertIsStrictlyPositive: aSubjectCount

	aSubjectCount strictlyPositive ifFalse: [ self error: self subjectCountMustBeStrictlyPositiveErrorDescription ]! !

!MutableWriteBenchmark class methodsFor: 'error descriptions' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
subjectCountMustBeStrictlyPositiveErrorDescription

	^'A benchmark needs at least one subject to write'! !

!MutableWriteBenchmark class methodsFor: 'instance creation - private' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
positionCount

	^1048576! !

!MutableWriteBenchmark class methodsFor: 'instance creation - private' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
randomPositionsUpTo: aSubjectCount

	| random |

	random := Random seed: 42.

	^(1 to: self positionCount) collect: [ :positionNumber | aSubjectCount atRandom: random ]! !

!MutableWriteBenchmark class methodsFor: 'instance creation - private' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
subjectsCounting: aSubjectCount

	^(1 to: aSubjectCount) collect: [ :subjectNumber |
		WriteBenchmarkSubject
			first: subjectNumber
			second: subjectNumber + 1
			third: subjectNumber + 2
			fourth: subjectNumber + 3 ]! !

!WorkloadPair methodsFor: 'initialization' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
initializeFirst: aFirstValue second: aSecondValue

	first := aFirstValue.
	second := aSecondValue! !

!WorkloadPair methodsFor: 'accessing' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
first

	^first! !

!WorkloadPair methodsFor: 'updating' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
replaceFirstWith: aValue

	first := aValue! !

!WorkloadPair class methodsFor: 'instance creation' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
first: aFirstValue second: aSecondValue

	^self new initializeFirst: aFirstValue second: aSecondValue! !

!WriteBenchmarkMeasurement methodsFor: 'initialization' stamp: ' 18/Dec/2026, 8:39:19 pm (UTC)'!
initializeWrites: aWriteCount batchMicroseconds: aBatchDurationCollection wallMicroseconds: aWallDuration collectorActivity: aCollectorActivity

	writes := aWriteCount.
	batchMicroseconds := aBatchDurationCollection.
	wallMicroseconds := aWallDuration.
	collectorActivity := aCollectorActivity! !

!WriteBenchmarkMeasurement methodsFor: 'accessing' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
batchMicrosecondsAtPercentile: aPercentage

	| sortedDurations |

	sortedDurations := batchMicroseconds asArray sort.

	^sortedDurations at: (sortedDurations size * aPercentage / 100) ceiling! !

!WriteBenchmarkMeasurement methodsFor: 'accessing' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
collectorActivity

	^collectorActivity! !

!WriteBenchmarkMeasurement methodsFor: 'accessing' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
elapsedMicroseconds

	^batchMicroseconds sum! !

!WriteBenchmarkMeasurement methodsFor: 'accessing' stamp: ' 18/Dec/2026, 8:39:19 pm (UTC)'!
millionWritesPerSecond

	^writes / wallMicroseconds asFloat! !

!WriteBenchmarkMeasurement methodsFor: 'accessing' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
nanosecondsPerWrite

	^self elapsedMicroseconds * 1000 / writes asFloat! !

!WriteBenchmarkMeasurement methodsFor: 'accessing' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
slowestBatchMicroseconds

	^batchMicroseconds max! !

!WriteBenchmarkMeasurement methodsFor: 'accessing' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
writes

	^writes! !

!WriteBenchmarkMeasurement methodsFor: 'printing' stamp: ' 18/Dec/2026, 8:39:11 pm (UTC)'!
printOn: aStream

	self nanosecondsPerWrite printOn: aStream fractionDigits: 2.
	aStream nextPutAll: ' ns/write, '.
	self millionWritesPerSecond printOn: aStream fractionDigits: 1.
	aStream
		nextPutAll: ' million writes/s, batch microseconds: median ';
		print: (self batchMicrosecondsAtPercentile: 50);
		nextPutAll: ' p99 ';
		print: (self batchMicrosecondsAtPercentile: 99);
		nextPutAll: ' slowest ';
		print: self slowestBatchMicroseconds;
		nextPutAll: ', ';
		print: collectorActivity! !

!WriteBenchmarkMeasurement class methodsFor: 'instance creation' stamp: ' 18/Dec/2026, 8:39:11 pm (UTC)'!
writes: aWriteCount batchMicroseconds: aBatchDurationCollection wallMicroseconds: aWallDuration collectorActivity: aCollectorActivity

	^self new
		initializeWrites: aWriteCount
		batchMicroseconds: aBatchDurationCollection
		wallMicroseconds: aWallDuration
		collectorActivity: aCollectorActivity! !

!WriteBenchmarkSubject methodsFor: 'initialization' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
initializeFirst: aFirstValue second: aSecondValue third: aThirdValue fourth: aFourthValue

	first := aFirstValue.
	second := aSecondValue.
	third := aThirdValue.
	fourth := aFourthValue! !

!WriteBenchmarkSubject methodsFor: 'accessing' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
first

	^first! !

!WriteBenchmarkSubject methodsFor: 'accessing' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
second

	^second! !

!WriteBenchmarkSubject methodsFor: 'updating' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
replaceFirstWith: aValue

	first := aValue! !

!WriteBenchmarkSubject methodsFor: 'updating' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
withFirstReplacedBy: aValue

	"shallowCopy instead of the instance creation message to measure only the allocation and the copy of the slots, as an immutable update does in protoCore"

	^self shallowCopy replaceFirstWith: aValue; yourself! !

!WriteBenchmarkSubject class methodsFor: 'instance creation' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
first: aFirstValue second: aSecondValue third: aThirdValue fourth: aFourthValue

	^self new
		initializeFirst: aFirstValue
		second: aSecondValue
		third: aThirdValue
		fourth: aFourthValue! !

!ComparisonWorkloadTest methodsFor: 'tests' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
test01TheTenthFibonacciNumberIsFiftyFive

	self assert: (ComparisonWorkload new fibonacci: 10) equals: 55! !

!ComparisonWorkloadTest methodsFor: 'tests' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
test02TheFractionSeriesAnswersTheNumeratorOfTheExactSum

	self assert: (ComparisonWorkload new fractionSeries: 3) equals: 11! !

!ComparisonWorkloadTest methodsFor: 'tests' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
test03TheOrderedCollectionGrowthSumsTheNumbersAdded

	self assert: (ComparisonWorkload new orderedCollectionGrowth: 100) equals: 5050! !

!ComparisonWorkloadTest methodsFor: 'tests' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
test04TheDictionaryAccessSumsTheDoubleOfEachKey

	self assert: (ComparisonWorkload new dictionaryAccess: 100) equals: 10100! !

!ComparisonWorkloadTest methodsFor: 'tests' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
test05TheSetMembershipFindsEveryMultipleAdded

	self assert: (ComparisonWorkload new setMembership: 50) equals: 50! !

!ComparisonWorkloadTest methodsFor: 'tests' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
test06TheCollectionPipelineSumsTheDoublesDivisibleByThree

	self assert: (ComparisonWorkload new collectionPipeline: 6) equals: 18! !

!ComparisonWorkloadTest methodsFor: 'tests' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
test07TheObjectChurnSumsTheFirstValueOfEachPairCreated

	self assert: (ComparisonWorkload new objectChurn: 100) equals: 5050! !

!ComparisonWorkloadTest methodsFor: 'tests' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
test08UpdatingPairsLeavesTheLastValueWrittenInEachOne

	| workload |

	workload := ComparisonWorkload new.

	self assert: (workload updates: 4 onPairs: (workload pairs: 2)) equals: 7! !

!ComparisonWorkloadTest methodsFor: 'tests' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
test09TheWorkersRunningInProcessesAnswerTheSameSumAsRunningSequentially

	| suite |

	suite := self smallSuite.

	self
		assert: (suite sumOverWorkersRunningInProcesses: [ :worker | worker fibonacci: 10 ])
		equals: (suite sumOverWorkersRunningSequentially: [ :worker | worker fibonacci: 10 ])! !

!ComparisonWorkloadTest methodsFor: 'tests' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
test10TheRoundTripsSumEveryNumberEchoed

	self assert: (self smallSuite roundTrips: 100) equals: 5050! !

!ComparisonWorkloadTest methodsFor: 'tests' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
test11TheSharedCounterCountsTheIncrementsOfEveryWorker

	| suite |

	suite := self smallSuite.

	self assert: (suite sharedCounterIncrements: 10) equals: 10 * suite workerCount! !

!ComparisonWorkloadTest methodsFor: 'tests' stamp: ' 19/Dec/2026, 12:26:43 pm (UTC)'!
test12TheStringConcatenationAnswersTheSizeOfTheStringBuilt

	self assert: (ComparisonWorkload new stringConcatenation: 25) equals: 25! !

!ComparisonWorkloadTest methodsFor: 'tests' stamp: ' 19/Dec/2026, 12:26:43 pm (UTC)'!
test13TheExceptionHandlingHandlesOneErrorPerEvenNumber

	self assert: (ComparisonWorkload new exceptionHandling: 10) equals: 5! !

!ComparisonWorkloadTest methodsFor: 'test objects' stamp: ' 19/Dec/2026, 12:25:57 pm (UTC)'!
smallSuite

	| workload |

	workload := ComparisonWorkload new.

	^ComparisonSuite pairs: (workload pairs: 2) manyPairs: (workload pairs: 4)! !

!MutableWriteBenchmarkTest methodsFor: 'tests' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
test01ReplacingTheFirstValueInPlaceChangesTheSubject

	| subject |

	subject := WriteBenchmarkSubject first: 1 second: 2 third: 3 fourth: 4.

	subject replaceFirstWith: 10.

	self assert: subject first equals: 10! !

!MutableWriteBenchmarkTest methodsFor: 'tests' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
test02AFunctionalUpdateLeavesTheOriginalSubjectUnchanged

	| subject |

	subject := WriteBenchmarkSubject first: 1 second: 2 third: 3 fourth: 4.

	subject withFirstReplacedBy: 10.

	self assert: subject first equals: 1! !

!MutableWriteBenchmarkTest methodsFor: 'tests' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
test03AFunctionalUpdateAnswersASubjectWithTheNewFirstValueAndTheOtherValuesKept

	| updatedSubject |

	updatedSubject := (WriteBenchmarkSubject first: 1 second: 2 third: 3 fourth: 4) withFirstReplacedBy: 10.

	self assert: updatedSubject first equals: 10.
	self assert: updatedSubject second equals: 2! !

!MutableWriteBenchmarkTest methodsFor: 'tests' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
test04TheCollectorActivitySinceAnEarlierOneIsTheirDifference

	| earlierActivity laterActivity activityBetween |

	earlierActivity := CollectorActivity scavenges: 10 scavengeMilliseconds: 3 fullCollections: 1 fullCollectionMilliseconds: 50.
	laterActivity := CollectorActivity scavenges: 25 scavengeMilliseconds: 7 fullCollections: 3 fullCollectionMilliseconds: 170.

	activityBetween := laterActivity since: earlierActivity.

	self assert: activityBetween scavenges equals: 15.
	self assert: activityBetween scavengeMilliseconds equals: 4.
	self assert: activityBetween fullCollections equals: 2.
	self assert: activityBetween fullCollectionMilliseconds equals: 120! !

!MutableWriteBenchmarkTest methodsFor: 'tests' stamp: ' 18/Dec/2026, 8:39:11 pm (UTC)'!
test05TheNanosecondsPerWriteAreTheElapsedTimeDividedByTheWrites

	| measurement |

	measurement := WriteBenchmarkMeasurement
		writes: 2000
		batchMicroseconds: #(3 5)
		wallMicroseconds: 10
		collectorActivity: CollectorActivity current.

	self assert: measurement nanosecondsPerWrite equals: 4.0! !

!MutableWriteBenchmarkTest methodsFor: 'tests' stamp: ' 18/Dec/2026, 8:39:11 pm (UTC)'!
test06TheBatchDurationAtAPercentileIsTakenFromTheSortedDurations

	| measurement |

	measurement := WriteBenchmarkMeasurement
		writes: 4000
		batchMicroseconds: #(40 10 30 20)
		wallMicroseconds: 100
		collectorActivity: CollectorActivity current.

	self assert: (measurement batchMicrosecondsAtPercentile: 50) equals: 20.
	self assert: measurement slowestBatchMicroseconds equals: 40! !

!MutableWriteBenchmarkTest methodsFor: 'tests' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
test07ABenchmarkCannotBeCreatedWithoutSubjects

	self
		should: [ MutableWriteBenchmark subjectCount: 0 ]
		raise: Error
		withMessageText: MutableWriteBenchmark subjectCountMustBeStrictlyPositiveErrorDescription! !

!MutableWriteBenchmarkTest methodsFor: 'tests' stamp: ' 18/Dec/2026, 8:15:08 pm (UTC)'!
test08MeasuringDuringNoTimeRunsExactlyOneBatchOfWrites

	| benchmark measurement |

	benchmark := MutableWriteBenchmark subjectCount: 16.

	measurement := benchmark measureWritingInPlaceDuring: 0.

	self assert: measurement writes equals: benchmark writesPerBatch! !

!MutableWriteBenchmarkTest methodsFor: 'tests' stamp: ' 18/Dec/2026, 8:39:11 pm (UTC)'!
test09TheMillionWritesPerSecondAreTheWritesDividedByTheWallTime

	| measurement |

	measurement := WriteBenchmarkMeasurement
		writes: 6000
		batchMicroseconds: #(3 5)
		wallMicroseconds: 20
		collectorActivity: CollectorActivity current.

	self assert: measurement millionWritesPerSecond equals: 300.0! !

!MutableWriteBenchmarkTest methodsFor: 'tests' stamp: ' 18/Dec/2026, 8:39:11 pm (UTC)'!
test10MeasuringDuringNoTimeWithSeveralProcessesRunsOneBatchOfWritesPerProcess

	| benchmark measurement |

	benchmark := MutableWriteBenchmark subjectCount: 16.

	measurement := benchmark measureWritingInPlaceDuring: 0 withProcesses: 3.

	self assert: measurement writes equals: 3 * benchmark writesPerBatch! !
