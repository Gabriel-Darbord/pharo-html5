"
I hold the rules for 13.2.6.4.2 The ""before html"" insertion mode.
"
Class {
	#name : 'HTML5BeforeHtmlMode',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5BeforeHtmlMode class >> modeName [

	^ #beforeHtml
]

{ #category : 'tokens' }
HTML5BeforeHtmlMode >> anyOtherEndTag: aTag [

	self ignoreEnd: aTag
]

{ #category : 'tokens' }
HTML5BeforeHtmlMode >> anythingElse: aBlock [

	self startHtml: (HTML5Tag new
			 name: #html;
			 yourself).
	aBlock value
]

{ #category : 'tokens' }
HTML5BeforeHtmlMode >> comment: aString [

	builder insertComment: aString into: builder document
]

{ #category : 'rules' }
HTML5BeforeHtmlMode >> endAsAnythingElse: aTag [

	<endTags: #( head body html br )>
	self anythingElse: [ builder mode endTag: aTag ]
]

{ #category : 'tokens' }
HTML5BeforeHtmlMode >> processingInstruction: aTarget data: aString [

	builder insertProcessingInstruction: aTarget data: aString into: builder document
]

{ #category : 'rules' }
HTML5BeforeHtmlMode >> startHtml: aTag [

	<startTags: #( html )>
	builder insertRoot: aTag.
	builder switchTo: #beforeHead
]

{ #category : 'tokens' }
HTML5BeforeHtmlMode >> whitespaceIn: aString from: start to: stop [
	"Ignore the token."

	
]
