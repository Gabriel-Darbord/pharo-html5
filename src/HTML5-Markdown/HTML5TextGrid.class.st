"
I am a table in columns, for a text with letters of one width. A column is as wide as its longest line, and there are two spaces between two columns.
"
Class {
	#name : 'HTML5TextGrid',
	#superclass : 'Object',
	#instVars : [
		'header',
		'rows',
		'alignments',
		'sizes'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Markdown-Printing',
	#package : 'HTML5-Markdown',
	#tag : 'Printing'
}

{ #category : 'instance creation' }
HTML5TextGrid class >> on: aTableBlock [

	^ self new
		  table: aTableBlock;
		  yourself
]

{ #category : 'enumerating' }
HTML5TextGrid >> linesDo: aBlock [

	header ifNotEmpty: [
			self linesOf: header do: aBlock.
			aBlock value: ('  ' join: (sizes collect: [ :each | String new: each withAll: $- ])) ].
	rows do: [ :each | self linesOf: each do: aBlock ]
]

{ #category : 'private' }
HTML5TextGrid >> linesOf: aRow do: aBlock [

	| height |
	height := aRow inject: 1 into: [ :most :each | most max: each size ].
	1 to: height do: [ :line |
			aBlock value: (String streamContents: [ :stream |
						 aRow withIndexDo: [ :texts :index |
								 index > 1 ifTrue: [ stream nextPutAll: '  ' ].
								 self write: (texts at: line ifAbsent: [ '' ]) at: index on: stream ] ]) trimRight ]
]

{ #category : 'private' }
HTML5TextGrid >> measure: aRow [

	aRow withIndexDo: [ :texts :index | texts do: [ :each | sizes at: index put: ((sizes at: index) max: each size) ] ]
]

{ #category : 'initialization' }
HTML5TextGrid >> table: aTableBlock [

	header := self textsOf: aTableBlock header.
	rows := aTableBlock rows collect: [ :each | self textsOf: each ].
	alignments := aTableBlock alignments.
	sizes := Array new: alignments size withAll: 0.
	self measure: header.
	rows do: [ :each | self measure: each ]
]

{ #category : 'private' }
HTML5TextGrid >> textsOf: aRow [
	"Answer the lines of each cell."

	^ aRow collect: [ :each | each contents splitOn: LineFeed ] as: Array
]

{ #category : 'accessing' }
HTML5TextGrid >> width [

	^ sizes sum + ((sizes size - 1) * 2)
]

{ #category : 'private' }
HTML5TextGrid >> write: aString at: anInteger on: aStream [

	| free before |
	free := (sizes at: anInteger) - aString size.
	before := 0.
	(alignments at: anInteger) == #right ifTrue: [ before := free ].
	(alignments at: anInteger) == #center ifTrue: [ before := free // 2 ].
	aStream
		space: before;
		nextPutAll: aString;
		space: free - before
]
