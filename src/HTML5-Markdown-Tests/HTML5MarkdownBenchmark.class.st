"
I measure how long the text and the Markdown of a page take, and how much memory they ask for. My answers are tables in Markdown, for `docs/performance.md`.

```st
HTML5MarkdownBenchmark new
	page: 'single.html';
	report.
HTML5MarkdownBenchmark new growthReport
```

Each time is the shortest of three. The memory is all that was allocated in one run, also what was free again before its end.
"
Class {
	#name : 'HTML5MarkdownBenchmark',
	#superclass : 'Object',
	#instVars : [
		'page'
	],
	#category : 'HTML5-Markdown-Tests-Benchmarks',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Benchmarks'
}

{ #category : 'instance creation' }
HTML5MarkdownBenchmark class >> pageOf: aString times: anInteger [

	^ HTML5Parser parse: (String streamContents: [ :stream |
				   (aString beginsWith: '<tr>') ifTrue: [ stream nextPutAll: '<table>' ].
				   anInteger timesRepeat: [ stream nextPutAll: aString ].
				   stream nextPutAll: 'x' ])
]

{ #category : 'accessing' }
HTML5MarkdownBenchmark class >> shapes [
	"Each is written many times, one after the other. An element without an end tag in it is inside the one before."

	^ #( '<p>a <b>b</b> <a href=c>d</a>' '<tr><td>a<td>b' '<ul><li>a</ul>' '<div>' '<table><tr><td>' )
]

{ #category : 'accessing' }
HTML5MarkdownBenchmark class >> writings [

	^ {
		  (#innerText -> [ :node | (node querySelector: 'body') innerText ]).
		  (#readableText -> [ :node | node readableText ]).
		  (#markdown -> [ :node | node markdown ]) }
]

{ #category : 'reporting' }
HTML5MarkdownBenchmark >> growthReport [
	"Answer a table with a row for each shape of a page and each kind of text, and a column for each size of the page."

	^ String streamContents: [ :stream |
			  self write: #( 'Page' 'Text' '1,000 times' '10,000 times' '100,000 times' ) on: stream.
			  self write: #( '---' '---' '---:' '---:' '---:' ) on: stream.
			  self class shapes do: [ :shape |
					  | pages |
					  pages := #( 1000 10000 100000 ) collect: [ :size | self class pageOf: shape times: size ].
					  self class writings do: [ :writing |
							  | cells |
							  cells := pages collect: [ :each | ', ' join: ((self measure: writing value on: each) first: 2) ].
							  self
								  write: {
										  ('`' , shape , '`').
										  ('`' , writing key , '`') } , cells
								  on: stream ] ] ]
]

{ #category : 'private' }
HTML5MarkdownBenchmark >> measure: aBlock on: aNode [
	"Answer the time, the memory and the size of the text. The parameter 34 of the virtual machine counts all bytes since its start."

	| times before memory text |
	Smalltalk garbageCollect.
	times := (1 to: 3) collect: [ :each |
			         before := Smalltalk vm parameterAt: 34.
			         Time millisecondsToRun: [ text := aBlock value: aNode ] ].
	memory := (Smalltalk vm parameterAt: 34) - before.
	^ {
		  (times min asString , ' ms').
		  ((memory / 1000000) rounded asString , ' MB').
		  text size asStringWithCommas }
]

{ #category : 'accessing' }
HTML5MarkdownBenchmark >> page: aFileOrPath [
	"The file is in UTF-8."

	page := HTML5Parser parse: (aFileOrPath asFileReference binaryReadStreamDo: [ :stream | stream upToEnd utf8Decoded ])
]

{ #category : 'reporting' }
HTML5MarkdownBenchmark >> report [
	"Answer a table with a row for each kind of text of the page."

	^ String streamContents: [ :stream |
			  self write: #( 'Text' 'Time' 'Memory' 'Characters' ) on: stream.
			  self write: #( '---' '---:' '---:' '---:' ) on: stream.
			  self class writings do: [ :each | self write: { ('`' , each key , '`') } , (self measure: each value on: page) on: stream ] ]
]

{ #category : 'private' }
HTML5MarkdownBenchmark >> write: cells on: aStream [

	aStream nextPutAll: '| '.
	cells do: [ :each | aStream nextPutAll: each ] separatedBy: [ aStream nextPutAll: ' | ' ].
	aStream
		nextPutAll: ' |';
		lf
]
