| reportFile |
reportFile := 'report-processes.txt' asFileEntry.
reportFile fileContents: (String streamContents: [ :report |
	report nextPutAll: Smalltalk vmVersion; newLine; nextPutAll: 0 tinyBenchmarks; newLine.
	#(1 4096 65536) do: [ :subjectCount | | benchmark |
		benchmark := MutableWriteBenchmark subjectCount: subjectCount.
		#(1 2 4 8) do: [ :processCount |
			report nextPutAll: 'subjects '; print: subjectCount; nextPutAll: ' processes '; print: processCount; newLine.
			report nextPutAll: '  write in place: '; print: (benchmark measureWritingInPlaceDuring: 2 withProcesses: processCount); newLine.
			report nextPutAll: '  write new objects in place: '; print: (benchmark measureWritingNewObjectsInPlaceDuring: 2 withProcesses: processCount); newLine ] ] ]).
Smalltalk quit
