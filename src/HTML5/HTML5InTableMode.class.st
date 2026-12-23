"
I hold the rules for 13.2.6.4.9 The ""in table"" insertion mode.
"
Class {
	#name : 'HTML5InTableMode',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5InTableMode class >> modeName [

	^ #inTable
]

{ #category : 'tokens' }
HTML5InTableMode >> anyOtherEndTag: aTag [

	self asInBody: [ :inBody | inBody endTag: aTag ]
]

{ #category : 'tokens' }
HTML5InTableMode >> anyOtherStartTag: aTag [

	self asInBody: [ :inBody | inBody startTag: aTag ]
]

{ #category : 'private' }
HTML5InTableMode >> asInBody: aBlock [
	"The paragraph 'Anything else': what is wrong in a table goes before it."

	builder error: #'unexpected-token-in-table'.
	builder fosterParentWhile: [ aBlock value: (builder modeNamed: #inBody) ]
]

{ #category : 'tokens' }
HTML5InTableMode >> charactersIn: aString from: start to: stop [

	self collectText ifTrue: [ ^ builder mode charactersIn: aString from: start to: stop ].
	self asInBody: [ :inBody | inBody charactersIn: aString from: start to: stop ]
]

{ #category : 'private' }
HTML5InTableMode >> clearTo: anArray [

	[ self current isNamedOneOf: anArray ] whileFalse: [ self stack pop ]
]

{ #category : 'private' }
HTML5InTableMode >> clearToTable [
	"Clear the stack back to a table context."

	self clearTo: #( table template html )
]

{ #category : 'private' }
HTML5InTableMode >> closeTable [
	"Answer whether a table was open."

	^ (self stack inTableScope: #table) ifNil: [ false ] ifNotNil: [ :entry |
			  self stack popTo: entry.
			  builder resetInsertionMode.
			  true ]
]

{ #category : 'private' }
HTML5InTableMode >> collectText [
	"Text between the parts of a table waits in another mode until the next tag. Answer whether that is so here."

	(self current isNamedOneOf: #( table tbody template tfoot thead tr )) ifFalse: [ ^ false ].
	builder switchToTextMode: #inTableText.
	^ true
]

{ #category : 'rules' }
HTML5InTableMode >> endIgnored: aTag [

	<endTags: #( body caption col colgroup html tbody td tfoot th thead tr )>
	self ignoreEnd: aTag
]

{ #category : 'tokens' }
HTML5InTableMode >> endOfFile [

	(builder modeNamed: #inBody) endOfFile
]

{ #category : 'rules' }
HTML5InTableMode >> endTable: aTag [

	<endTags: #( table )>
	self closeTable ifFalse: [ self ignoreEnd: aTag ]
]

{ #category : 'rules' }
HTML5InTableMode >> endTemplate: aTag [

	<endTags: #( template )>
	builder endTemplate
]

{ #category : 'tokens' }
HTML5InTableMode >> nullCharacter [

	self collectText ifTrue: [ ^ builder mode nullCharacter ].
	self asInBody: [ :inBody | inBody nullCharacter ]
]

{ #category : 'rules' }
HTML5InTableMode >> startCaption: aTag [

	<startTags: #( caption )>
	self clearToTable.
	builder insertMarker.
	builder insert: aTag.
	builder switchTo: #inCaption
]

{ #category : 'rules' }
HTML5InTableMode >> startColumn: aTag [

	<startTags: #( col )>
	self clearToTable.
	builder insertNamed: #colgroup.
	builder switchTo: #inColumnGroup.
	builder mode startTag: aTag
]

{ #category : 'rules' }
HTML5InTableMode >> startColumnGroup: aTag [

	<startTags: #( colgroup )>
	self clearToTable.
	builder insert: aTag.
	builder switchTo: #inColumnGroup
]

{ #category : 'rules' }
HTML5InTableMode >> startForm: aTag [
	"The form is empty: what follows is not inside it."

	<startTags: #( form )>
	| entry isInTemplate |
	self ignoreStart: aTag.
	isInTemplate := builder isInTemplate.
	(builder hasFormPointer and: [ isInTemplate not ]) ifTrue: [ ^ self ].
	entry := builder insert: aTag.
	isInTemplate ifFalse: [ builder formEntry: entry ].
	self stack pop
]

{ #category : 'rules' }
HTML5InTableMode >> startHtml: aTag [

	<startTags: #( html )>
	self anyOtherStartTag: aTag
]

{ #category : 'rules' }
HTML5InTableMode >> startInHead: aTag [

	<startTags: #( style script template )>
	(builder modeNamed: #inHead) startTag: aTag
]

{ #category : 'rules' }
HTML5InTableMode >> startInput: aTag [

	<startTags: #( input )>
	aTag isHiddenInput ifFalse: [ ^ self anyOtherStartTag: aTag ].
	self ignoreStart: aTag.
	builder insertVoid: aTag
]

{ #category : 'rules' }
HTML5InTableMode >> startRowOrCell: aTag [

	<startTags: #( td th tr )>
	self clearToTable.
	builder insertNamed: #tbody.
	builder switchTo: #inTableBody.
	builder mode startTag: aTag
]

{ #category : 'rules' }
HTML5InTableMode >> startTable: aTag [

	<startTags: #( table )>
	self ignoreStart: aTag.
	self closeTable ifTrue: [ builder mode startTag: aTag ]
]

{ #category : 'rules' }
HTML5InTableMode >> startTableBody: aTag [

	<startTags: #( tbody tfoot thead )>
	self clearToTable.
	builder insert: aTag.
	builder switchTo: #inTableBody
]
