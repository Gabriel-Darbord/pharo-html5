"
A header cell must belong to at least one other cell. Else it is no header, or the table is not made as it looks.

For a table element I follow the HTML standard: see HTML5TableGrid. For a table that is made with roles, a header belongs to the cells of its row or of its column.
"
Class {
	#name : 'HTML5HeaderCellRule',
	#superclass : 'HTML5AccessibilityRule',
	#instVars : [
		'used'
	],
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5HeaderCellRule class >> criteria [

	^ #( '1.3.1' )
]

{ #category : 'accessing' }
HTML5HeaderCellRule class >> id [

	^ 'd0f69e'
]

{ #category : 'accessing' }
HTML5HeaderCellRule class >> title [

	^ 'Table header cell has assigned cells'
]

{ #category : 'checking' }
HTML5HeaderCellRule >> appliesTo: anAccessibleElement [

	| table |
	(anAccessibleElement element isHTML and: [
		 (#( 'rowheader' 'columnheader' ) includes: anAccessibleElement role) and: [ anAccessibleElement isIncluded ] ]) ifFalse: [
		^ false ].
	table := self tableOf: anAccessibleElement.
	^ table isNotNil and: [ table isIncluded and: [ self showsSomething: anAccessibleElement element ] ]
]

{ #category : 'checking' }
HTML5HeaderCellRule >> checkElement: anAccessibleElement [

	| table |
	table := self tableOf: anAccessibleElement.
	(self usedHeadersOf: table) ifNotNil: [ :found |
			(found includes: anAccessibleElement element) ifTrue: [
				^ self pass: anAccessibleElement because: 'It is the header of at least one cell.' ] ].
	(self isPartOfTable: table) ifTrue: [
			^ self
				  doubt: anAccessibleElement
				  because: 'No cell belongs to it, but the table says that it has more rows or columns than the page.'
				  advice: 'Look at the whole table.' ].
	self
		fail: anAccessibleElement
		because: 'No cell of the table belongs to this header.'
		advice:
		'Give the cells for it, or make it a cell that is no header. In a table with many headers, look at the attributes scope and headers.'
]

{ #category : 'initialization' }
HTML5HeaderCellRule >> initialize [

	super initialize.
	used := IdentityDictionary new
]

{ #category : 'private' }
HTML5HeaderCellRule >> isHeader: aPair in: aRow of: aBag [
	"The bag knows how many rows have a cell in each column."

	aPair key role = 'rowheader' ifTrue: [ ^ aRow size > 1 ].
	^ aPair key role = 'columnheader' and: [ aPair value anySatisfy: [ :each | (aBag occurrencesOf: each) > 1 ] ]
]

{ #category : 'private' }
HTML5HeaderCellRule >> isPartOfTable: anAccessibleElement [
	"A page can show only some rows of a long table, and get the others when a person asks for them."

	^ (anAccessibleElement wordAt: 'aria-busy') = 'true' or: [
		  #( 'aria-rowcount' 'aria-colcount' ) anySatisfy: [ :each | anAccessibleElement element includesAttribute: each ] ]
]

{ #category : 'private' }
HTML5HeaderCellRule >> numberAt: aName of: anAccessibleElement [
	"Answer nil for all that is no number above zero."

	| text number |
	text := anAccessibleElement wordAt: aName.
	(text isEmpty or: [ (text allSatisfy: [ :each | each between: $0 and: $9 ]) not ]) ifTrue: [ ^ nil ].
	number := text asInteger.
	^ number > 0 ifTrue: [ number ]
]

{ #category : 'private' }
HTML5HeaderCellRule >> placesIn: aRow [
	"Answer pairs: a cell, and the numbers of its columns."

	| place |
	place := 1.
	^ aRow readerChildren select: [ :each | (each is: 'cell') or: [ each is: 'gridcell' ] ] thenCollect: [ :each |
			  | width |
			  place := (self numberAt: 'aria-colindex' of: each) ifNil: [ place ].
			  width := ((self numberAt: 'aria-colspan' of: each) ifNil: [ 1 ]) min: 1000.
			  place := place + width.
			  each -> (place - width to: place - 1) ]
]

{ #category : 'private' }
HTML5HeaderCellRule >> tableOf: anAccessibleElement [

	| found |
	found := tree flat
		         inherited: #tableAround
		         of: (tree flat parentOf: anAccessibleElement element)
		         default: #none
		         do: [ :each | (each isElement and: [ (tree at: each) is: 'table' ]) ifTrue: [ tree at: each ] ].
	^ found == #none ifFalse: [ found ]
]

{ #category : 'private' }
HTML5HeaderCellRule >> usedHeadersInGrid: aGrid [

	| found |
	found := IdentitySet new.
	aGrid cells do: [ :each | (aGrid headersOf: each) do: [ :header | found add: header element ] ].
	^ found
]

{ #category : 'private' }
HTML5HeaderCellRule >> usedHeadersInRowsOf: anAccessibleElement [
	"The table is made with roles. A header of a column needs a cell in another row at the same place, and one of a row needs any other cell of the row."

	| columns rows found |
	rows := tree elements
		        select: [ :each | each role = 'row' and: [ (self tableOf: each) == anAccessibleElement ] ]
		        thenCollect: [ :each | self placesIn: each ].
	columns := Bag new.
	rows do: [ :row | columns addAll: (row flatCollectAsSet: [ :pair | pair value ]) ].
	found := IdentitySet new.
	rows do: [ :row | row do: [ :pair | (self isHeader: pair in: row of: columns) ifTrue: [ found add: pair key element ] ] ].
	^ found
]

{ #category : 'private' }
HTML5HeaderCellRule >> usedHeadersOf: anAccessibleElement [
	"Answer the elements that are a header of some cell of the table."

	^ used at: anAccessibleElement element ifAbsentPut: [
			  (anAccessibleElement element isHTMLNamed: 'table')
				  ifTrue: [ self usedHeadersInGrid: (tree gridOf: anAccessibleElement element) ]
				  ifFalse: [ self usedHeadersInRowsOf: anAccessibleElement ] ]
]
