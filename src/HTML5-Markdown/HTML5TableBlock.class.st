"
I am a table as rows of `HTML5TableCell`s: those of the head, of the body and of the foot, which comes last also when the page has it first.

A cell that spans several columns or rows is in the first place that it covers. The others are empty.
"
Class {
	#name : 'HTML5TableBlock',
	#superclass : 'HTML5Block',
	#instVars : [
		'head',
		'body',
		'foot',
		'section',
		'waiting'
	],
	#category : 'HTML5-Markdown-Blocks',
	#package : 'HTML5-Markdown',
	#tag : 'Blocks'
}

{ #category : 'adding' }
HTML5TableBlock >> addCell: aCell columns: columns rows: rows [
	"Put the cell in the next free place of the last row. It covers so many columns and rows; 0 rows are all the others of this part of the table."

	| row column |
	row := section last.
	self skipCoveredPlacesIn: row.
	column := row size + 1.
	row add: aCell.
	rows = 1 ifFalse: [ column to: column + columns - 1 do: [ :each | self cover: each rows: rows - 1 ] ].
	columns - 1 timesRepeat: [ row add: HTML5TableCell new ]
]

{ #category : 'adding' }
HTML5TableBlock >> addRow [

	section add: OrderedCollection new
]

{ #category : 'private' }
HTML5TableBlock >> alignmentOf: aRow at: anInteger [

	^ anInteger <= aRow size ifTrue: [ (aRow at: anInteger) alignment ]
]

{ #category : 'accessing' }
HTML5TableBlock >> alignments [
	"Answer the alignment of each column: that of its header, or that of its cell in the first row."

	| header first |
	header := self header.
	first := self rows ifEmpty: [ #(  ) ] ifNotEmpty: [ :rows | rows first ].
	^ (1 to: self numberOfColumns) collect: [ :index |
		  (self alignmentOf: header at: index) ifNil: [ self alignmentOf: first at: index ] ]
]

{ #category : 'testing' }
HTML5TableBlock >> canFollow: aBlock [
	"Directly under a text, my first line would be more of it. Directly under a quote, some readers add it to a table at the end of the quote."

	^ aBlock endState == #closed and: [ aBlock isQuote not ]
]

{ #category : 'private' }
HTML5TableBlock >> cover: anInteger rows: count [
	"The next rows, so many of them, have no place in this column."

	[ waiting size < anInteger ] whileTrue: [ waiting add: 0 ].
	waiting at: anInteger put: (count < 0
			 ifTrue: [ SmallInteger maxVal ]
			 ifFalse: [ count ])
]

{ #category : 'adding' }
HTML5TableBlock >> endRow [
	"Take the empty places at the end away: Markdown does not need them."

	| row |
	row := section last.
	row size + 1 to: waiting size do: [ :index | self skipPlace: index ].
	[ row isNotEmpty and: [ row last contents isEmpty and: [ row last isHeader not and: [ row last alignment isNil ] ] ] ]
		whileTrue: [ row removeLast ]
]

{ #category : 'accessing' }
HTML5TableBlock >> endState [
	"A line under a table is one more row."

	^ #raw
]

{ #category : 'accessing' }
HTML5TableBlock >> header [
	"Answer the row of the headers: the first one of the head, or else the first one of the body when it has only headers. Answer an empty array when there is none."

	head ifNotEmpty: [ ^ head first ].
	^ self isFirstRowHeader
		  ifTrue: [ body first ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'initialization' }
HTML5TableBlock >> initialize [

	super initialize.
	head := OrderedCollection new.
	body := OrderedCollection new.
	foot := OrderedCollection new.
	self startSection: #tbody
]

{ #category : 'testing' }
HTML5TableBlock >> isEmpty [

	^ self numberOfColumns = 0
]

{ #category : 'private' }
HTML5TableBlock >> isFirstRowHeader [

	^ head isEmpty and: [ body isNotEmpty and: [ body first isNotEmpty and: [ body first allSatisfy: [ :each | each isHeader ] ] ] ]
]

{ #category : 'accessing' }
HTML5TableBlock >> numberOfColumns [

	^ {
		  head.
		  body.
		  foot } inject: 0 into: [ :most :rows | rows inject: most into: [ :largest :row | largest max: row size ] ]
]

{ #category : 'accessing' }
HTML5TableBlock >> rows [
	"Answer all rows but the one of the headers."

	| all |
	all := OrderedCollection new.
	head size > 1 ifTrue: [ all addAll: head allButFirst ].
	all addAll: (self isFirstRowHeader
			 ifTrue: [ body allButFirst ]
			 ifFalse: [ body ]).
	all addAll: foot.
	^ all
]

{ #category : 'private' }
HTML5TableBlock >> skipCoveredPlacesIn: aRow [

	[ aRow size < waiting size and: [ (waiting at: aRow size + 1) > 0 ] ] whileTrue: [
			self skipPlace: aRow size + 1.
			aRow add: HTML5TableCell new ]
]

{ #category : 'private' }
HTML5TableBlock >> skipPlace: anInteger [
	"One row less has no place in this column."

	waiting at: anInteger put: ((waiting at: anInteger) - 1 max: 0)
]

{ #category : 'adding' }
HTML5TableBlock >> startSection: aName [
	"The next rows are in the head, the body or the foot. No cell goes over the border of a section."

	section := aName == #thead
		           ifTrue: [ head ]
		           ifFalse: [
				           aName == #tfoot
					           ifTrue: [ foot ]
					           ifFalse: [ body ] ].
	waiting := OrderedCollection new
]

{ #category : 'writing' }
HTML5TableBlock >> writeWith: aWriter [

	aWriter writeTable: self
]
