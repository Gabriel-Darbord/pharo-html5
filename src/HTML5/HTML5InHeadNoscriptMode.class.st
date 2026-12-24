"
I hold the rules for 13.2.6.4.5 The ""in head noscript"" insertion mode.
"
Class {
	#name : 'HTML5InHeadNoscriptMode',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5InHeadNoscriptMode class >> modeName [

	^ #inHeadNoscript
]

{ #category : 'tokens' }
HTML5InHeadNoscriptMode >> anyOtherEndTag: aTag [

	self ignoreEnd: aTag
]

{ #category : 'tokens' }
HTML5InHeadNoscriptMode >> anythingElse: aBlock [

	builder error: #'unexpected-token-in-head-noscript'.
	self stack pop.
	builder switchTo: #inHead.
	aBlock value
]

{ #category : 'rules' }
HTML5InHeadNoscriptMode >> endBr: aTag [

	<endTags: #( br )>
	self anythingElse: [ builder mode endTag: aTag ]
]

{ #category : 'rules' }
HTML5InHeadNoscriptMode >> endNoscript: aTag [

	<endTags: #( noscript )>
	self stack pop.
	builder switchTo: #inHead
]

{ #category : 'rules' }
HTML5InHeadNoscriptMode >> startIgnored: aTag [

	<startTags: #( head noscript )>
	self ignoreStart: aTag
]

{ #category : 'rules' }
HTML5InHeadNoscriptMode >> startInHead: aTag [

	<startTags: #( basefont bgsound link meta noframes style )>
	(builder modeNamed: #inHead) startTag: aTag
]
