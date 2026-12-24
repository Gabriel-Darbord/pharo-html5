"
I hold the rules for 13.2.6.4.4 The ""in head"" insertion mode.
"
Class {
	#name : 'HTML5InHeadMode',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5InHeadMode class >> modeName [

	^ #inHead
]

{ #category : 'tokens' }
HTML5InHeadMode >> anyOtherEndTag: aTag [

	self ignoreEnd: aTag
]

{ #category : 'tokens' }
HTML5InHeadMode >> anythingElse: aBlock [

	self stack pop.
	builder switchTo: #afterHead.
	aBlock value
]

{ #category : 'rules' }
HTML5InHeadMode >> endAsAnythingElse: aTag [

	<endTags: #( body html br )>
	self anythingElse: [ builder mode endTag: aTag ]
]

{ #category : 'rules' }
HTML5InHeadMode >> endHead: aTag [

	<endTags: #( head )>
	self stack pop.
	builder switchTo: #afterHead
]

{ #category : 'rules' }
HTML5InHeadMode >> endTemplate: aTag [

	<endTags: #( template )>
	builder endTemplate
]

{ #category : 'rules' }
HTML5InHeadMode >> startHead: aTag [

	<startTags: #( head )>
	self ignoreStart: aTag
]

{ #category : 'rules' }
HTML5InHeadMode >> startMeta: aTag [

	<startTags: #( meta )>
	builder insertVoid: aTag.
	builder noteEncodingIn: aTag
]

{ #category : 'rules' }
HTML5InHeadMode >> startNoscript: aTag [

	<startTags: #( noscript )>
	builder isScripting ifTrue: [ ^ builder insertRawText: aTag ].
	builder insert: aTag.
	builder switchTo: #inHeadNoscript
]

{ #category : 'rules' }
HTML5InHeadMode >> startRawText: aTag [

	<startTags: #( noframes style )>
	builder insertRawText: aTag
]

{ #category : 'rules' }
HTML5InHeadMode >> startScript: aTag [
	"Nothing runs the script, so its element is like others."

	<startTags: #( script )>
	builder insertText: aTag state: #scriptDataState
]

{ #category : 'rules' }
HTML5InHeadMode >> startTemplate: aTag [

	<startTags: #( template )>
	builder startTemplate: aTag
]

{ #category : 'rules' }
HTML5InHeadMode >> startTitle: aTag [

	<startTags: #( title )>
	builder insertRCDATA: aTag
]

{ #category : 'rules' }
HTML5InHeadMode >> startVoid: aTag [

	<startTags: #( base basefont bgsound link )>
	builder insertVoid: aTag
]
