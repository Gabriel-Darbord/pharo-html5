"
I hold the rules for 13.2.6.4.18 The ""in frameset"" insertion mode.
"
Class {
	#name : 'HTML5InFramesetMode',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5InFramesetMode class >> modeName [

	^ #inFrameset
]

{ #category : 'tokens' }
HTML5InFramesetMode >> anythingElse: aBlock [
	"Ignore the token."

	builder error: #'unexpected-token-in-frameset'
]

{ #category : 'rules' }
HTML5InFramesetMode >> endFrameset: aTag [

	<endTags: #( frameset )>
	self current == self stack first ifTrue: [ ^ self ignoreEnd: aTag ].
	self stack pop.
	(builder isFragment or: [ self current isNamed: #frameset ]) ifFalse: [ builder switchTo: #afterFrameset ]
]

{ #category : 'tokens' }
HTML5InFramesetMode >> endOfFile [

	self current == self stack first ifFalse: [ builder error: #'unclosed-element-at-end-of-file' ]
]

{ #category : 'tokens' }
HTML5InFramesetMode >> nullCharacter [
	"Ignore the token. The tokenizer has the error already."

	
]

{ #category : 'rules' }
HTML5InFramesetMode >> startFrame: aTag [

	<startTags: #( frame )>
	builder insertVoid: aTag
]

{ #category : 'rules' }
HTML5InFramesetMode >> startFrameset: aTag [

	<startTags: #( frameset )>
	builder insert: aTag
]

{ #category : 'rules' }
HTML5InFramesetMode >> startNoframes: aTag [

	<startTags: #( noframes )>
	builder insertRawText: aTag
]

{ #category : 'tokens' }
HTML5InFramesetMode >> textIn: aString from: start to: stop [
	"Only the whitespace of a frameset stays."

	builder error: #'unexpected-token-in-frameset'.
	^ (self endOfTextIn: aString from: start to: stop) + 1
]
