"
I hold the rules for 13.2.6.4.1 The ""initial"" insertion mode.
"
Class {
	#name : 'HTML5InitialMode',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5InitialMode class >> modeName [

	^ #initial
]

{ #category : 'tokens' }
HTML5InitialMode >> anythingElse: aBlock [

	builder error: #'missing-doctype'.
	builder document quirksMode: #quirks.
	builder switchTo: #beforeHtml.
	aBlock value
]

{ #category : 'tokens' }
HTML5InitialMode >> comment: aString [

	builder insertComment: aString into: builder document
]

{ #category : 'tokens' }
HTML5InitialMode >> doctype: aToken [

	| document |
	aToken isConforming ifFalse: [ builder error: #'non-conforming-doctype' ].
	document := builder document.
	document
		link: (HTML5DocumentType new
				 name: (aToken name ifNil: [ '' ])
				 publicIdentifier: (aToken publicIdentifier ifNil: [ '' ])
				 systemIdentifier: (aToken systemIdentifier ifNil: [ '' ]);
				 yourself)
		before: nil.
	document quirksMode: (aToken isQuirks
			 ifTrue: [ #quirks ]
			 ifFalse: [
					 aToken isLimitedQuirks
						 ifTrue: [ #limitedQuirks ]
						 ifFalse: [ #noQuirks ] ]).
	builder switchTo: #beforeHtml
]

{ #category : 'tokens' }
HTML5InitialMode >> processingInstruction: aTarget data: aString [

	builder insertProcessingInstruction: aTarget data: aString into: builder document
]

{ #category : 'tokens' }
HTML5InitialMode >> startHtml: aTag [

	<startTags: #( html )>
	self anyOtherStartTag: aTag
]

{ #category : 'tokens' }
HTML5InitialMode >> whitespaceIn: aString from: start to: stop [
	"Ignore the token."

	
]
