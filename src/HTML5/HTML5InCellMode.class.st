"
I hold the rules for 13.2.6.4.15 The ""in cell"" insertion mode. A token without a rule here follows those of the ""in body"" mode, which I inherit.
"
Class {
	#name : 'HTML5InCellMode',
	#superclass : 'HTML5InBodyMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5InCellMode class >> modeName [

	^ #inCell
]

{ #category : 'private' }
HTML5InCellMode >> closeCell [
	"Exactly one of the two kinds of cell is open."

	self closeCell: ((self stack inTableScope: #td) ifNil: [ self stack inTableScope: #th ])
]

{ #category : 'private' }
HTML5InCellMode >> closeCell: anEntry [

	builder close: anEntry.
	builder clearToMarker.
	builder switchTo: #inRow
]

{ #category : 'rules' }
HTML5InCellMode >> endCell: aTag [

	<endTags: #( td th )>
	(self stack inTableScope: aTag name) ifNil: [ self ignoreEnd: aTag ] ifNotNil: [ :entry | self closeCell: entry ]
]

{ #category : 'rules' }
HTML5InCellMode >> endIgnored: aTag [

	<endTags: #( body caption col colgroup html )>
	self ignoreEnd: aTag
]

{ #category : 'rules' }
HTML5InCellMode >> endTablePart: aTag [

	<endTags: #( table tbody tfoot thead tr )>
	(self stack inTableScope: aTag name) ifNil: [ ^ self ignoreEnd: aTag ].
	self closeCell.
	builder mode endTag: aTag
]

{ #category : 'rules' }
HTML5InCellMode >> startTablePart: aTag [

	<startTags: #( caption col colgroup tbody td tfoot th thead tr )>
	self closeCell.
	builder mode startTag: aTag
]
