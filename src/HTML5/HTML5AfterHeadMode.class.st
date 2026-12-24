"
I hold the rules for 13.2.6.4.6 The ""after head"" insertion mode.
"
Class {
	#name : 'HTML5AfterHeadMode',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5AfterHeadMode class >> modeName [

	^ #afterHead
]

{ #category : 'tokens' }
HTML5AfterHeadMode >> anyOtherEndTag: aTag [

	self ignoreEnd: aTag
]

{ #category : 'tokens' }
HTML5AfterHeadMode >> anythingElse: aBlock [

	builder insertNamed: #body.
	builder framesetOk.
	builder switchTo: #inBody.
	aBlock value
]

{ #category : 'rules' }
HTML5AfterHeadMode >> endAsAnythingElse: aTag [

	<endTags: #( body html br )>
	self anythingElse: [ builder mode endTag: aTag ]
]

{ #category : 'rules' }
HTML5AfterHeadMode >> endTemplate: aTag [

	<endTags: #( template )>
	(builder modeNamed: #inHead) endTag: aTag
]

{ #category : 'rules' }
HTML5AfterHeadMode >> startBody: aTag [

	<startTags: #( body )>
	builder insert: aTag.
	builder framesetNotOk.
	builder switchTo: #inBody
]

{ #category : 'rules' }
HTML5AfterHeadMode >> startFrameset: aTag [

	<startTags: #( frameset )>
	builder insert: aTag.
	builder switchTo: #inFrameset
]

{ #category : 'rules' }
HTML5AfterHeadMode >> startHead: aTag [

	<startTags: #( head )>
	self ignoreStart: aTag
]

{ #category : 'rules' }
HTML5AfterHeadMode >> startInHead: aTag [
	"The element goes into the head, which has been closed, so the head comes back to the stack for this tag."

	<startTags: #( base basefont bgsound link meta noframes script style template title )>
	builder error: #'unexpected-start-tag'.
	self stack push: builder headEntry.
	(builder modeNamed: #inHead) startTag: aTag.
	self stack remove: builder headEntry
]
