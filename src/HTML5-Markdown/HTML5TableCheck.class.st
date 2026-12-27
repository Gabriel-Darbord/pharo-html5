"
I find out whether a table is one that GitHub's Markdown makes: one line of headers in a thead, all other lines in one tbody, as many cells in each, and one alignment for a whole column.

```smalltalk
| table |
table := (HTML5Parser parse: '<table><thead><tr><th>a</thead><tbody><tr><td>b</table>') querySelector: 'table'.
HTML5TableCheck new isExact: table in: (HTML5OutlineSurvey of: table rules: #()). ""true""
```
"
Class {
	#name : 'HTML5TableCheck',
	#superclass : 'Object',
	#instVars : [
		'alignments',
		'survey'
	],
	#category : 'HTML5-Markdown-Building',
	#package : 'HTML5-Markdown',
	#tag : 'Building'
}

{ #category : 'testing' }
HTML5TableCheck >> is: aNode named: aName [
	"Answer whether this is such an element, without attributes."

	(aNode isElement and: [ aNode isHTMLNamed: aName ]) ifFalse: [ ^ false ].
	aNode attributesDo: [ :each | ^ false ].
	^ true
]

{ #category : 'testing' }
HTML5TableCheck >> isBody: anElement [

	| rows |
	rows := self partsOf: anElement.
	^ rows isNotEmpty and: [
			  rows allSatisfy: [ :row |
					  (self is: row named: #tr) and: [
							  | cells |
							  cells := self partsOf: row.
							  (cells allSatisfy: [ :each | self isCell: each named: #td ]) and: [
								  (cells collect: [ :each | each attributeAt: 'align' ifAbsent: [ nil ] ]) = alignments ] ] ] ]
]

{ #category : 'testing' }
HTML5TableCheck >> isCell: aNode named: aName [
	"A cell of Markdown has no place for a block, also not for one in an inline element."

	(aNode isElement and: [ aNode isHTMLNamed: aName ]) ifFalse: [ ^ false ].
	aNode attributesDo: [ :each |
		(each name = 'align' and: [ #( 'left' 'center' 'right' ) includes: each value ]) ifFalse: [ ^ false ] ].
	^ aNode childElements noneSatisfy: [ :each | (HTML5Display isBlock: each) or: [ survey hasBlocks: each ] ]
]

{ #category : 'testing' }
HTML5TableCheck >> isExact: aTable in: aSurvey [

	| parts |
	survey := aSurvey.
	((survey isComplex: aTable) or: [ (survey isSpanned: aTable) or: [ (self is: aTable named: #table) not ] ]) ifTrue: [ ^ false ].
	parts := self partsOf: aTable.
	((parts size between: 1 and: 2) and: [ (self is: parts first named: #thead) and: [ self isHead: parts first ] ]) ifFalse: [
		^ false ].
	^ parts size = 1 or: [ (self is: parts second named: #tbody) and: [ self isBody: parts second ] ]
]

{ #category : 'testing' }
HTML5TableCheck >> isHead: anElement [

	| rows cells |
	rows := self partsOf: anElement.
	(rows size = 1 and: [ self is: rows first named: #tr ]) ifFalse: [ ^ false ].
	cells := self partsOf: rows first.
	(cells isNotEmpty and: [ cells allSatisfy: [ :each | self isCell: each named: #th ] ]) ifFalse: [ ^ false ].
	alignments := cells collect: [ :each | each attributeAt: 'align' ifAbsent: [ nil ] ].
	^ true
]

{ #category : 'private' }
HTML5TableCheck >> partsOf: anElement [
	"Answer the children, without the white space between them."

	^ anElement children asOrderedCollection reject: [ :each | each isText and: [ each isBlank ] ]
]
