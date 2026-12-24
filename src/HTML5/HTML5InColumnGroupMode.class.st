"
I hold the rules for 13.2.6.4.12 The ""in column group"" insertion mode.
"
Class {
	#name : 'HTML5InColumnGroupMode',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5InColumnGroupMode class >> modeName [

	^ #inColumnGroup
]

{ #category : 'tokens' }
HTML5InColumnGroupMode >> anythingElse: aBlock [

	(self current isNamed: #colgroup) ifFalse: [ ^ builder error: #'unexpected-token-in-column-group' ].
	self stack pop.
	builder switchTo: #inTable.
	aBlock value
]

{ #category : 'rules' }
HTML5InColumnGroupMode >> endColumn: aTag [

	<endTags: #( col )>
	self ignoreEnd: aTag
]

{ #category : 'rules' }
HTML5InColumnGroupMode >> endColumnGroup: aTag [

	<endTags: #( colgroup )>
	self anythingElse: [ ]
]

{ #category : 'tokens' }
HTML5InColumnGroupMode >> endOfFile [

	(builder modeNamed: #inBody) endOfFile
]

{ #category : 'rules' }
HTML5InColumnGroupMode >> endTemplate: aTag [

	<endTags: #( template )>
	builder endTemplate
]

{ #category : 'rules' }
HTML5InColumnGroupMode >> startColumn: aTag [

	<startTags: #( col )>
	builder insertVoid: aTag
]

{ #category : 'rules' }
HTML5InColumnGroupMode >> startTemplate: aTag [

	<startTags: #( template )>
	builder startTemplate: aTag
]

{ #category : 'tokens' }
HTML5InColumnGroupMode >> textIn: aString from: start to: stop [
	"In a template there is no column group to close. Then the characters are ignored, and only the whitespace between them stays."

	(self current isNamed: #colgroup) ifTrue: [ ^ super textIn: aString from: start to: stop ].
	builder error: #'unexpected-token-in-column-group'.
	^ (self endOfTextIn: aString from: start to: stop) + 1
]
