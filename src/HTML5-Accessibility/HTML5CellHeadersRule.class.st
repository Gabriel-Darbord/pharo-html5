"
The attribute headers of a cell must have ids of other cells of the same table.
"
Class {
	#name : 'HTML5CellHeadersRule',
	#superclass : 'HTML5AccessibilityRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5CellHeadersRule class >> criteria [

	^ #( '1.3.1' )
]

{ #category : 'accessing' }
HTML5CellHeadersRule class >> id [

	^ 'a25f45'
]

{ #category : 'accessing' }
HTML5CellHeadersRule class >> title [

	^ 'Headers attribute specified on a cell refers to cells in the same table element'
]

{ #category : 'checking' }
HTML5CellHeadersRule >> appliesTo: anAccessibleElement [

	| element table |
	element := anAccessibleElement element.
	((element isHTMLNamed: 'td') or: [ element isHTMLNamed: 'th' ]) ifFalse: [ ^ false ].
	(self isBlank: (anAccessibleElement attributeAt: 'headers')) ifTrue: [ ^ false ].
	table := anAccessibleElement table ifNil: [ ^ false ].
	^ (#( 'table' 'grid' 'treegrid' ) includes: table role) and: [ table isIncluded and: [ self showsSomething: table element ] ]
]

{ #category : 'checking' }
HTML5CellHeadersRule >> checkElement: anAccessibleElement [

	(self wordsIn: (anAccessibleElement attributeAt: 'headers')) do: [ :each |
			(self problemWith: each of: anAccessibleElement) ifNotNil: [ :problem |
					^ self
						  fail: anAccessibleElement
						  because: problem
						  advice:
						  'Write the ids of the header cells of this cell. In a simple table, remove the attribute: the th elements are enough.' ] ].
	self pass: anAccessibleElement because: 'The attribute headers names cells of the same table.'
]

{ #category : 'private' }
HTML5CellHeadersRule >> problemWith: anId of: anAccessibleElement [

	| found |
	found := anAccessibleElement controls elementWithId: anId.
	found ifNil: [ ^ 'The page has no element with the id {1}.' format: { anId } ].
	found == anAccessibleElement element ifTrue: [ ^ 'The cell names itself as its header.' ].
	^ ((tree gridOf: anAccessibleElement table element) cellOf: found)
		  ifNil: [ 'The element with the id {1} is no cell of this table.' format: { anId } ]
		  ifNotNil: [ nil ]
]
