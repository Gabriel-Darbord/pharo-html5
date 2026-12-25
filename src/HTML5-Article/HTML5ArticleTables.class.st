"
I tell the tables with data from those that a page uses to put things side by side. The rules are those that Firefox has for screen readers, as Readability has them.

A table says itself what it is with the role `presentation`, with a `summary`, with a caption, with a head or a foot, or with columns that have a name. When it says nothing, one with another table in it is for the layout, and so is one with a single row or column. The others have data when they have ten rows, more than four columns, or more than ten cells.

```smalltalk
| tables |
tables := (HTML5Parser parse: '<table><tr><th>City<tr><td>Oslo</table><table><tr><td>Menu<td>Text</table>') body.
tables := HTML5ArticleElement copyOf: tables.
HTML5ArticleTables new markIn: tables.
(tables elementsNamed: 'table') collect: [ :each | each isDataTable ]. ""#(true false)""
```
"
Class {
	#name : 'HTML5ArticleTables',
	#superclass : 'Object',
	#category : 'HTML5-Article-Steps',
	#package : 'HTML5-Article',
	#tag : 'Steps'
}

{ #category : 'testing' }
HTML5ArticleTables >> hasData: aTable [

	| measure |
	(aTable attributeAt: 'role') = 'presentation' ifTrue: [ ^ false ].
	(aTable attributeAt: 'datatable') = '0' ifTrue: [ ^ false ].
	(aTable attributeAt: 'summary') isEmptyOrNil ifFalse: [ ^ true ].
	measure := aTable measure.
	measure tableHeads > 0 ifTrue: [ ^ true ].
	measure tables > 0 ifTrue: [ ^ false ].
	^ self isLarge: aTable
]

{ #category : 'private' }
HTML5ArticleTables >> isLarge: aTable [

	| rows columns widest |
	rows := columns := widest := 0.
	aTable elementsDo: [ :each |
			(each isHTMLNamed: #tr) ifTrue: [
					rows := rows + (self spanOf: each at: 'rowspan').
					columns := 0 ].
			(each isHTMLNamed: #td) ifTrue: [
					columns := columns + (self spanOf: each at: 'colspan').
					widest := widest max: columns ] ].
	(rows = 1 or: [ widest = 1 ]) ifTrue: [ ^ false ].
	^ rows >= 10 or: [ widest > 4 or: [ rows * widest > 10 ] ]
]

{ #category : 'marking' }
HTML5ArticleTables >> markIn: anElement [
	"Tell the tables of data what they are, and all elements whether they are in one."

	(anElement elementsNamedAnyOf: #( table )) do: [ :each | (self hasData: each) ifTrue: [ each beDataTable ] ].
	anElement elementsDo: [ :each | each isInDataTable: (each parent isInDataTable or: [ each parent isDataTable ]) ]
]

{ #category : 'private' }
HTML5ArticleTables >> spanOf: anElement at: aName [
	"Answer the number at the start of the attribute, or 1. A longer number is none: a browser takes no more than 1000 columns."

	| digits |
	digits := String streamContents: [ :stream |
			          ((anElement attributeAt: aName) ifNil: [ '' ]) trimBoth
				          detect: [ :each |
						          | isDigit |
						          isDigit := each between: $0 and: $9.
						          isDigit ifTrue: [ stream nextPut: each ].
						          isDigit not ]
				          ifNone: [ ] ].
	^ (digits size between: 1 and: 4)
		  ifTrue: [ digits asInteger max: 1 ]
		  ifFalse: [ 1 ]
]
