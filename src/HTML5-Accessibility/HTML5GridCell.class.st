"
I am a cell of a table, a td or a th element, with my place in an HTML5TableGrid. The first column and the first row have the number 1.
"
Class {
	#name : 'HTML5GridCell',
	#superclass : 'Object',
	#instVars : [
		'element',
		'x',
		'y',
		'width',
		'height',
		'grid'
	],
	#category : 'HTML5-Accessibility-Tree',
	#package : 'HTML5-Accessibility',
	#tag : 'Tree'
}

{ #category : 'accessing' }
HTML5GridCell >> columns [

	^ x to: x + width - 1
]

{ #category : 'accessing' }
HTML5GridCell >> element [

	^ element
]

{ #category : 'initialization' }
HTML5GridCell >> grid: aGrid element: anElement [

	grid := aGrid.
	element := anElement
]

{ #category : 'accessing' }
HTML5GridCell >> height [

	^ height
]

{ #category : 'testing' }
HTML5GridCell >> isColumnGroupHeader [

	^ self isHeader and: [ self scope = 'colgroup' ]
]

{ #category : 'testing' }
HTML5GridCell >> isColumnHeader [
	"Without a scope, it is one when its rows have only headers."

	^ self isHeader and: [ self scope = 'col' or: [ self scope isEmpty and: [ (grid hasDataInRowsOf: self) not ] ] ]
]

{ #category : 'testing' }
HTML5GridCell >> isEmpty [
	"A cell with only a picture is not empty."

	^ element childElements isEmpty and: [ element text allSatisfy: [ :each | HTML5Characters whitespace includes: each ] ]
]

{ #category : 'testing' }
HTML5GridCell >> isHeader [

	^ element isNamed: 'th'
]

{ #category : 'testing' }
HTML5GridCell >> isRowGroupHeader [

	^ self isHeader and: [ self scope = 'rowgroup' ]
]

{ #category : 'testing' }
HTML5GridCell >> isRowHeader [
	"Without a scope, it is one when it is no column header and its columns have only headers."

	^ self isHeader and: [
		  self scope = 'row' or: [ self scope isEmpty and: [ self isColumnHeader not and: [ (grid hasDataInColumnsOf: self) not ] ] ] ]
]

{ #category : 'printing' }
HTML5GridCell >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		print: x @ y;
		space;
		print: width @ height
]

{ #category : 'accessing' }
HTML5GridCell >> rows [

	^ y to: y + height - 1
]

{ #category : 'accessing' }
HTML5GridCell >> scope [
	"Answer col, row, colgroup, rowgroup, or an empty text when the page does not say it."

	| word |
	word := HTML5Characters lowercase: (element attributeAt: 'scope' ifAbsent: [ '' ]).
	^ (#( 'col' 'row' 'colgroup' 'rowgroup' ) includes: word)
		  ifTrue: [ word ]
		  ifFalse: [ '' ]
]

{ #category : 'accessing' }
HTML5GridCell >> width [

	^ width
]

{ #category : 'accessing' }
HTML5GridCell >> x [

	^ x
]

{ #category : 'initialization' }
HTML5GridCell >> x: anInteger y: anotherInteger width: aWidth height: aHeight [

	x := anInteger.
	y := anotherInteger.
	width := aWidth.
	height := aHeight
]

{ #category : 'accessing' }
HTML5GridCell >> y [

	^ y
]
