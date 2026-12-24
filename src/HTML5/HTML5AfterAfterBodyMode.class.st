"
I hold the rules for 13.2.6.4.20 The ""after after body"" insertion mode.
"
Class {
	#name : 'HTML5AfterAfterBodyMode',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5AfterAfterBodyMode class >> modeName [

	^ #afterAfterBody
]

{ #category : 'tokens' }
HTML5AfterAfterBodyMode >> anythingElse: aBlock [

	builder error: #'unexpected-token-after-body'.
	builder switchTo: #inBody.
	aBlock value
]

{ #category : 'tokens' }
HTML5AfterAfterBodyMode >> comment: aString [

	builder insertComment: aString into: builder document
]

{ #category : 'tokens' }
HTML5AfterAfterBodyMode >> endOfFile [
	"Stop parsing."

	
]

{ #category : 'tokens' }
HTML5AfterAfterBodyMode >> processingInstruction: aTarget data: aString [

	builder insertProcessingInstruction: aTarget data: aString into: builder document
]

{ #category : 'tokens' }
HTML5AfterAfterBodyMode >> whitespaceIn: aString from: start to: stop [

	(builder modeNamed: #inBody) charactersIn: aString from: start to: stop
]
