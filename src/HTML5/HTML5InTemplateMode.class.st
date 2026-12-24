"
I hold the rules for 13.2.6.4.16 The ""in template"" insertion mode.
"
Class {
	#name : 'HTML5InTemplateMode',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5InTemplateMode class >> modeName [

	^ #inTemplate
]

{ #category : 'tokens' }
HTML5InTemplateMode >> anyOtherEndTag: aTag [

	self ignoreEnd: aTag
]

{ #category : 'tokens' }
HTML5InTemplateMode >> anyOtherStartTag: aTag [

	self change: #inBody for: aTag
]

{ #category : 'private' }
HTML5InTemplateMode >> change: aSymbol for: aTag [

	builder changeTemplateMode: aSymbol.
	builder mode startTag: aTag
]

{ #category : 'tokens' }
HTML5InTemplateMode >> charactersIn: aString from: start to: stop [

	(builder modeNamed: #inBody) charactersIn: aString from: start to: stop
]

{ #category : 'tokens' }
HTML5InTemplateMode >> endOfFile [
	"Close one template after the other. Without one this is the end of a fragment."

	(self stack lastNamed: #template) ifNotNil: [ :entry |
			builder error: #'unclosed-element-at-end-of-file'.
			builder popTemplate: entry.
			builder mode endOfFile ]
]

{ #category : 'rules' }
HTML5InTemplateMode >> endTemplate: aTag [

	<endTags: #( template )>
	builder endTemplate
]

{ #category : 'tokens' }
HTML5InTemplateMode >> nullCharacter [
	"Ignore the token. The tokenizer has the error already."

	
]

{ #category : 'rules' }
HTML5InTemplateMode >> startCell: aTag [

	<startTags: #( td th )>
	self change: #inRow for: aTag
]

{ #category : 'rules' }
HTML5InTemplateMode >> startColumn: aTag [

	<startTags: #( col )>
	self change: #inColumnGroup for: aTag
]

{ #category : 'rules' }
HTML5InTemplateMode >> startHtml: aTag [

	<startTags: #( html )>
	self anyOtherStartTag: aTag
]

{ #category : 'rules' }
HTML5InTemplateMode >> startInHead: aTag [

	<startTags: #( base basefont bgsound link meta noframes script style template title )>
	(builder modeNamed: #inHead) startTag: aTag
]

{ #category : 'rules' }
HTML5InTemplateMode >> startRow: aTag [

	<startTags: #( tr )>
	self change: #inTableBody for: aTag
]

{ #category : 'rules' }
HTML5InTemplateMode >> startTablePart: aTag [

	<startTags: #( caption colgroup tbody tfoot thead )>
	self change: #inTable for: aTag
]
