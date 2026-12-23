"
I hold the rules for 13.2.6.4.8 The ""text"" insertion mode.
"
Class {
	#name : 'HTML5TextMode',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5TextMode class >> modeName [

	^ #text
]

{ #category : 'tokens' }
HTML5TextMode >> charactersIn: aString from: start to: stop [

	builder insertCharactersIn: aString from: start to: stop
]

{ #category : 'tokens' }
HTML5TextMode >> endOfFile [

	builder error: #'unclosed-element-at-end-of-file'.
	self stack pop.
	builder switchBack.
	builder mode endOfFile
]

{ #category : 'tokens' }
HTML5TextMode >> endTag: aTag [

	self stack pop.
	builder switchBack
]
