"
I hold the rules for 13.2.6.4.17 The ""after body"" insertion mode.
"
Class {
	#name : 'HTML5AfterBodyMode',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5AfterBodyMode class >> modeName [

	^ #afterBody
]

{ #category : 'tokens' }
HTML5AfterBodyMode >> anythingElse: aBlock [

	builder error: #'unexpected-token-after-body'.
	builder switchTo: #inBody.
	aBlock value
]

{ #category : 'tokens' }
HTML5AfterBodyMode >> comment: aString [

	builder insertComment: aString into: self stack first container
]

{ #category : 'rules' }
HTML5AfterBodyMode >> endHtml: aTag [

	<endTags: #( html )>
	builder isFragment
		ifTrue: [ self ignoreEnd: aTag ]
		ifFalse: [ builder switchTo: #afterAfterBody ]
]

{ #category : 'tokens' }
HTML5AfterBodyMode >> endOfFile [
	"Stop parsing."

	
]

{ #category : 'tokens' }
HTML5AfterBodyMode >> processingInstruction: aTarget data: aString [

	builder insertProcessingInstruction: aTarget data: aString into: self stack first container
]

{ #category : 'tokens' }
HTML5AfterBodyMode >> whitespaceIn: aString from: start to: stop [

	(builder modeNamed: #inBody) charactersIn: aString from: start to: stop
]
