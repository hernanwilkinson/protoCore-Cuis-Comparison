| reportFile |
reportFile := 'report-single-process.txt' asFileEntry.
reportFile fileContents: (String streamContents: [ :report |
	report nextPutAll: Smalltalk vmVersion; newLine; nextPutAll: 0 tinyBenchmarks; newLine.
	#(1 256 4096 65536 262144) do: [ :subjectCount | | benchmark |
		benchmark := MutableWriteBenchmark subjectCount: subjectCount.
		report newLine; nextPutAll: 'subjects '; print: subjectCount; newLine.
		report nextPutAll: 'traverse: '; print: (benchmark measureTraversingDuring: 3); newLine.
		report nextPutAll: 'write in place: '; print: (benchmark measureWritingInPlaceDuring: 3); newLine.
		report nextPutAll: 'functional update: '; print: (benchmark measureUpdatingFunctionallyDuring: 3); newLine.
		report nextPutAll: 'allocate: '; print: (benchmark measureAllocatingDuring: 3); newLine.
		report nextPutAll: 'write new objects in place: '; print: (benchmark measureWritingNewObjectsInPlaceDuring: 3); newLine ] ]).
Smalltalk quit
