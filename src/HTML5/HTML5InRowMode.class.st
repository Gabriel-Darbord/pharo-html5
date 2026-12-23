"
I hold the rules for 13.2.6.4.14 The ""in row"" insertion mode. A token without a rule here follows those of the ""in table"" mode, which I inherit.
"
Class {
	#name : 'HTML5InRowMode',
	#superclass : 'HTML5InTableMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5InRowMode class >> modeName [

	^ #inRow
]

{ #category : 'private' }
HTML5InRowMode >> clearToRow [
	"Clear the stack back to a table row context."

	self clearTo: #( tr template html )
]

{ #category : 'rules' }
HTML5InRowMode >> endIgnored: aTag [

	<endTags: #( body caption col colgroup html td th )>
	self ignoreEnd: aTag
]

{ #category : 'rules' }
HTML5InRowMode >> endRow: aTag [

	<endTags: #( tr )>
	self leaveRow ifFalse: [ self ignoreEnd: aTag ]
]

{ #category : 'rules' }
HTML5InRowMode >> endTable: aTag [

	<endTags: #( table )>
	self leaveRow
		ifTrue: [ builder mode endTag: aTag ]
		ifFalse: [ self ignoreEnd: aTag ]
]

{ #category : 'rules' }
HTML5InRowMode >> endTableBody: aTag [

	<endTags: #( tbody tfoot thead )>
	(self stack inTableScope: aTag name) ifNil: [ ^ self ignoreEnd: aTag ].
	self leaveRow ifTrue: [ builder mode endTag: aTag ]
]

{ #category : 'private' }
HTML5InRowMode >> leaveRow [
	"Answer whether a row was open."

	(self stack inTableScope: #tr) ifNil: [ ^ false ].
	self clearToRow.
	self stack pop.
	builder switchTo: #inTableBody.
	^ true
]

{ #category : 'rules' }
HTML5InRowMode >> startCell: aTag [

	<startTags: #( td th )>
	self clearToRow.
	builder insert: aTag.
	builder switchTo: #inCell.
	builder insertMarker
]

{ #category : 'rules' }
HTML5InRowMode >> startTablePart: aTag [

	<startTags: #( caption col colgroup tbody tfoot thead tr )>
	self leaveRow
		ifTrue: [ builder mode startTag: aTag ]
		ifFalse: [ self ignoreStart: aTag ]
]
