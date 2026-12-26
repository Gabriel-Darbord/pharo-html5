"
I know where the cells of a table are, and which headers a cell has, as the chapter Processing model of the HTML standard says: https://html.spec.whatwg.org/multipage/tables.html

A cell can be wider than one column and higher than one row, so its place is not its number in the row.

```smalltalk
| page grid cell |
page := HTML5Parser parse: '<table><tr><th>Name<th>Age<tr><td>Ann<td>30</table>'.
grid := HTML5TableGrid on: (page firstElementNamed: 'table').
cell := grid cellAt: 2 @ 2.
(grid headersOf: cell) collect: [ :each | each element text ] """"#('Age')""""
```
"
Class {
	#name : 'HTML5TableGrid',
	#superclass : 'Object',
	#instVars : [
		'table',
		'rows',
		'cells',
		'groups',
		'width'
	],
	#category : 'HTML5-Accessibility-Tree',
	#package : 'HTML5-Accessibility',
	#tag : 'Tree'
}

{ #category : 'instance creation' }
HTML5TableGrid class >> on: aTableElement [

	^ self new
		  table: aTableElement;
		  yourself
]

{ #category : 'private' }
HTML5TableGrid >> addCell: aCell [
	"When a page puts two cells in one place, the first stays there."

	cells add: aCell.
	width := width max: aCell x + aCell width - 1.
	aCell rows do: [ :y | aCell columns do: [ :x | (rows at: y) at: x ifAbsentPut: [ aCell ] ] ]
]

{ #category : 'private' }
HTML5TableGrid >> addCellsOf: aRowElement at: anInteger [

	| place row |
	place := 1.
	row := rows at: anInteger.
	aRowElement childElements do: [ :each |
			((each isHTMLNamed: 'td') or: [ each isHTMLNamed: 'th' ]) ifTrue: [
					| cell |
					[ row includesKey: place ] whileTrue: [ place := place + 1 ].
					cell := HTML5TableCell new.
					cell
						grid: self element: each;
						x: place
						y: anInteger
						width: (self columnsOf: each)
						height: (self rowsOf: each at: anInteger).
					self addCell: cell.
					place := place + cell width ] ]
]

{ #category : 'private' }
HTML5TableGrid >> addGroup: someRows [
	"No cell is higher than what is left of its group."

	| start |
	someRows isEmpty ifTrue: [ ^ self ].
	start := rows size + 1.
	someRows do: [ :each | rows add: Dictionary new ].
	groups add: (start to: rows size).
	someRows withIndexDo: [ :each :index | self addCellsOf: each at: start + index - 1 ]
]

{ #category : 'accessing' }
HTML5TableGrid >> cellAt: aPoint [
	"Answer nil for a place without a cell."

	^ (aPoint y between: 1 and: rows size) ifTrue: [ (rows at: aPoint y) at: aPoint x ifAbsent: [ nil ] ]
]

{ #category : 'accessing' }
HTML5TableGrid >> cellOf: anElement [
	"Answer nil when the element is no cell of this table."

	^ cells detect: [ :each | each element == anElement ] ifNone: [ nil ]
]

{ #category : 'accessing' }
HTML5TableGrid >> cells [

	^ cells asArray
]

{ #category : 'private' }
HTML5TableGrid >> columnsOf: anElement [

	| number |
	number := (HTML5FormControls new wholeNumberIn: (anElement attributeAt: 'colspan' ifAbsent: [ '' ])) ifNil: [ 1 ].
	^ number = 0
		  ifTrue: [ 1 ]
		  ifFalse: [ number min: 1000 ]
]

{ #category : 'headers' }
HTML5TableGrid >> groupHeadersOf: aCell [

	| group |
	group := groups detect: [ :each | each includes: aCell y ].
	^ cells select: [ :each |
			  (each isRowGroupHeader and: [
				   (group includes: each y) and: [ each y <= (aCell y + aCell height - 1) and: [ each x <= (aCell x + aCell width - 1) ] ] ])
				  or: [
				  each isColumnGroupHeader and: [ each y <= (aCell y + aCell height - 1) and: [ self is: aCell inColumnGroupOf: each ] ] ] ]
]

{ #category : 'testing' }
HTML5TableGrid >> hasDataInColumnsOf: aCell [

	^ rows anySatisfy: [ :row |
		  aCell columns anySatisfy: [ :x | (row at: x ifAbsent: [ nil ]) in: [ :found | found isNotNil and: [ found isHeader not ] ] ] ]
]

{ #category : 'testing' }
HTML5TableGrid >> hasDataInRowsOf: aCell [

	^ aCell rows anySatisfy: [ :y | (rows at: y) anySatisfy: [ :each | each isHeader not ] ]
]

{ #category : 'headers' }
HTML5TableGrid >> headersFrom: aPoint step: aStep for: aCell to: aCollection [
	"Go to the left or up. Behind data cells, a header that is like one we passed does not count any more."

	| place opaque block isInBlock |
	opaque := OrderedCollection new.
	block := OrderedCollection new.
	isInBlock := aCell isHeader.
	isInBlock ifTrue: [ block add: aCell ].
	place := aPoint + aStep.
	[ place x >= 1 and: [ place y >= 1 ] ] whileTrue: [
			(self cellAt: place) ifNotNil: [ :cell |
					cell isHeader
						ifTrue: [
								isInBlock := true.
								block add: cell.
								(self is: cell blockedBy: opaque step: aStep) ifFalse: [ aCollection add: cell ] ]
						ifFalse: [
								isInBlock ifTrue: [
										isInBlock := false.
										opaque addAll: block.
										block := OrderedCollection new ] ] ].
			place := place + aStep ]
]

{ #category : 'headers' }
HTML5TableGrid >> headersOf: aCell [
	"Answer the header cells that belong to the cell."

	| found |
	found := OrderedCollection new.
	(aCell element includesAttribute: 'headers')
		ifTrue: [ found addAll: (self namedHeadersOf: aCell) ]
		ifFalse: [
				aCell rows do: [ :y |
						self
							headersFrom: aCell x @ y
							step: -1 @ 0
							for: aCell
							to: found ].
				aCell columns do: [ :x |
						self
							headersFrom: x @ aCell y
							step: 0 @ -1
							for: aCell
							to: found ].
				found addAll: (self groupHeadersOf: aCell) ].
	^ (found asOrderedCollection
		   removeDuplicates;
		   yourself) asArray reject: [ :each | each == aCell or: [ each isEmpty ] ]
]

{ #category : 'accessing' }
HTML5TableGrid >> height [

	^ rows size
]

{ #category : 'initialization' }
HTML5TableGrid >> initialize [

	super initialize.
	rows := OrderedCollection new.
	cells := OrderedCollection new.
	groups := OrderedCollection new.
	width := 0
]

{ #category : 'headers' }
HTML5TableGrid >> is: aCell blockedBy: someHeaders step: aStep [

	aStep x = 0 ifTrue: [
		^ aCell isColumnHeader not or: [ someHeaders anySatisfy: [ :each | each x = aCell x and: [ each width = aCell width ] ] ] ].
	^ aCell isRowHeader not or: [ someHeaders anySatisfy: [ :each | each y = aCell y and: [ each height = aCell height ] ] ]
]

{ #category : 'headers' }
HTML5TableGrid >> is: aCell inColumnGroupOf: aHeader [
	"I read the group as the columns under the header. The standard takes them from the colgroup elements, which most pages do not have."

	^ aCell x between: aHeader x and: aHeader x + aHeader width - 1
]

{ #category : 'headers' }
HTML5TableGrid >> namedHeadersOf: aCell [
	"The attribute headers has the ids of cells of the same table."

	| names |
	names := (aCell element attributeAt: 'headers') substrings: HTML5Characters whitespace.
	^ names
		  collect: [ :name | cells detect: [ :each | each element id = name ] ifNone: [ nil ] ]
		  thenSelect: [ :each | each isNotNil ]
]

{ #category : 'private' }
HTML5TableGrid >> rowsOf: anElement at: anInteger [
	"The number zero stands for all rows of the group."

	| number rest |
	number := (HTML5FormControls new wholeNumberIn: (anElement attributeAt: 'rowspan' ifAbsent: [ '' ])) ifNil: [ 1 ].
	rest := groups last last - anInteger + 1.
	^ number = 0
		  ifTrue: [ rest ]
		  ifFalse: [ number min: rest ]
]

{ #category : 'accessing' }
HTML5TableGrid >> table [

	^ table
]

{ #category : 'initialization' }
HTML5TableGrid >> table: anElement [
	"The rows of the foot stay where the page has them: the standard puts them last, but no header changes by that."

	| single |
	table := anElement.
	single := OrderedCollection new.
	anElement childElements do: [ :each |
			(each isHTMLNamed: 'tr') ifTrue: [ single add: each ].
			(#( 'thead' 'tbody' 'tfoot' ) anySatisfy: [ :name | each isHTMLNamed: name ]) ifTrue: [
					self addGroup: single.
					single := OrderedCollection new.
					self addGroup: (each childElements select: [ :child | child isHTMLNamed: 'tr' ]) ] ].
	self addGroup: single
]

{ #category : 'accessing' }
HTML5TableGrid >> width [

	^ width
]
