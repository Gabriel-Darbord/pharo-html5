"
I hold the rules for 13.2.6.4.19 The ""after frameset"" insertion mode.
"
Class {
	#name : 'HTML5AfterFramesetMode',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5AfterFramesetMode class >> modeName [

	^ #afterFrameset
]

{ #category : 'tokens' }
HTML5AfterFramesetMode >> anythingElse: aBlock [
	"Ignore the token."

	builder error: #'unexpected-token-after-frameset'
]

{ #category : 'rules' }
HTML5AfterFramesetMode >> endHtml: aTag [

	<endTags: #( html )>
	builder switchTo: #afterAfterFrameset
]

{ #category : 'tokens' }
HTML5AfterFramesetMode >> endOfFile [
	"Stop parsing."

	
]

{ #category : 'tokens' }
HTML5AfterFramesetMode >> nullCharacter [
	"Ignore the token. The tokenizer has the error already."

	
]

{ #category : 'rules' }
HTML5AfterFramesetMode >> startNoframes: aTag [

	<startTags: #( noframes )>
	builder insertRawText: aTag
]

{ #category : 'tokens' }
HTML5AfterFramesetMode >> textIn: aString from: start to: stop [
	"Only the whitespace stays."

	builder error: #'unexpected-token-after-frameset'.
	^ (self endOfTextIn: aString from: start to: stop) + 1
]
