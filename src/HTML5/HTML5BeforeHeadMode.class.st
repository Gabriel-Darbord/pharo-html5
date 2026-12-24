"
I hold the rules for 13.2.6.4.3 The ""before head"" insertion mode.
"
Class {
	#name : 'HTML5BeforeHeadMode',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5BeforeHeadMode class >> modeName [

	^ #beforeHead
]

{ #category : 'tokens' }
HTML5BeforeHeadMode >> anyOtherEndTag: aTag [

	self ignoreEnd: aTag
]

{ #category : 'tokens' }
HTML5BeforeHeadMode >> anythingElse: aBlock [

	builder headEntry: (builder insertNamed: #head).
	builder switchTo: #inHead.
	aBlock value
]

{ #category : 'rules' }
HTML5BeforeHeadMode >> endAsAnythingElse: aTag [

	<endTags: #( head body html br )>
	self anythingElse: [ builder mode endTag: aTag ]
]

{ #category : 'rules' }
HTML5BeforeHeadMode >> startHead: aTag [

	<startTags: #( head )>
	builder headEntry: (builder insert: aTag).
	builder switchTo: #inHead
]

{ #category : 'tokens' }
HTML5BeforeHeadMode >> whitespaceIn: aString from: start to: stop [
	"Ignore the token."

	
]
