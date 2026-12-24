"
I hold the rules for 13.2.6.4.21 The ""after after frameset"" insertion mode. I inherit those that are the same in the ""after frameset"" mode.
"
Class {
	#name : 'HTML5AfterAfterFramesetMode',
	#superclass : 'HTML5AfterFramesetMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5AfterAfterFramesetMode class >> modeName [

	^ #afterAfterFrameset
]

{ #category : 'tokens' }
HTML5AfterAfterFramesetMode >> comment: aString [

	builder insertComment: aString into: builder document
]

{ #category : 'rules' }
HTML5AfterAfterFramesetMode >> endHtml: aTag [
	"There is no rule for a second one."

	<endTags: #( html )>
	self anyOtherEndTag: aTag
]

{ #category : 'tokens' }
HTML5AfterAfterFramesetMode >> processingInstruction: aTarget data: aString [

	builder insertProcessingInstruction: aTarget data: aString into: builder document
]

{ #category : 'tokens' }
HTML5AfterAfterFramesetMode >> whitespaceIn: aString from: start to: stop [

	(builder modeNamed: #inBody) charactersIn: aString from: start to: stop
]
