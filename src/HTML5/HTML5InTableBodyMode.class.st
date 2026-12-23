"
I hold the rules for 13.2.6.4.13 The ""in table body"" insertion mode. A token without a rule here follows those of the ""in table"" mode, which I inherit.
"
Class {
	#name : 'HTML5InTableBodyMode',
	#superclass : 'HTML5InTableMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5InTableBodyMode class >> modeName [

	^ #inTableBody
]

{ #category : 'private' }
HTML5InTableBodyMode >> clearToTableBody [
	"Clear the stack back to a table body context."

	self clearTo: #( tbody tfoot thead template html )
]

{ #category : 'rules' }
HTML5InTableBodyMode >> endIgnored: aTag [

	<endTags: #( body caption col colgroup html td th tr )>
	self ignoreEnd: aTag
]

{ #category : 'rules' }
HTML5InTableBodyMode >> endTable: aTag [

	<endTags: #( table )>
	self hasOpenTableBody ifFalse: [ ^ self ignoreEnd: aTag ].
	self leaveTableBody.
	builder mode endTag: aTag
]

{ #category : 'rules' }
HTML5InTableBodyMode >> endTableBody: aTag [

	<endTags: #( tbody tfoot thead )>
	(self stack inTableScope: aTag name) ifNil: [ ^ self ignoreEnd: aTag ].
	self leaveTableBody
]

{ #category : 'private' }
HTML5InTableBodyMode >> hasOpenTableBody [

	^ #( tbody thead tfoot ) anySatisfy: [ :each | (self stack inTableScope: each) isNotNil ]
]

{ #category : 'private' }
HTML5InTableBodyMode >> leaveTableBody [

	self clearToTableBody.
	self stack pop.
	builder switchTo: #inTable
]

{ #category : 'rules' }
HTML5InTableBodyMode >> startCell: aTag [

	<startTags: #( td th )>
	self ignoreStart: aTag.
	self clearToTableBody.
	builder insertNamed: #tr.
	builder switchTo: #inRow.
	builder mode startTag: aTag
]

{ #category : 'rules' }
HTML5InTableBodyMode >> startRow: aTag [

	<startTags: #( tr )>
	self clearToTableBody.
	builder insert: aTag.
	builder switchTo: #inRow
]

{ #category : 'rules' }
HTML5InTableBodyMode >> startTablePart: aTag [

	<startTags: #( caption col colgroup tbody tfoot thead )>
	self hasOpenTableBody ifFalse: [ ^ self ignoreStart: aTag ].
	self leaveTableBody.
	builder mode startTag: aTag
]
