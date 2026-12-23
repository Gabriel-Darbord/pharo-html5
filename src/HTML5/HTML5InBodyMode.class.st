"
I hold the rules for 13.2.6.4.7 The ""in body"" insertion mode.
"
Class {
	#name : 'HTML5InBodyMode',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5InBodyMode class >> modeName [

	^ #inBody
]

{ #category : 'tokens' }
HTML5InBodyMode >> anyOtherEndTag: aTag [
	"The loop of the standard walks up until it finds the name, or an element of the special category. No special element is in between when both entries have the same one."

	| entry |
	entry := self stack lastNamed: aTag name.
	(entry isNil or: [ entry special ~~ self current special ]) ifTrue: [ ^ self ignoreEnd: aTag ].
	builder close: entry
]

{ #category : 'tokens' }
HTML5InBodyMode >> anyOtherStartTag: aTag [

	builder reconstructFormatting.
	builder insert: aTag
]

{ #category : 'private' }
HTML5InBodyMode >> bodyEntry [
	"Answer the second element on the stack of open elements when it is a body, or nil. It is not there for a fragment."

	| second |
	second := self stack first below.
	^ (second isNotNil and: [ second isNamed: #body ])
		  ifTrue: [ second ]
		  ifFalse: [ nil ]
]

{ #category : 'tokens' }
HTML5InBodyMode >> charactersIn: aString from: start to: stop [

	builder reconstructFormatting.
	builder insertCharactersIn: aString from: start to: stop.
	(builder isFramesetOk and: [ (self endOfWhitespaceIn: aString from: start to: stop) < stop ]) ifTrue: [ builder framesetNotOk ]
]

{ #category : 'private' }
HTML5InBodyMode >> checkOptionsClosed [

	((self stack inScope: #option) isNotNil or: [ (self stack inScope: #optgroup) isNotNil ]) ifTrue: [
		builder error: #'unclosed-option' ]
]

{ #category : 'private' }
HTML5InBodyMode >> closeBodyWith: aTag [
	"Answer whether the tag was not ignored."

	(self stack inScope: #body) ifNil: [
			self ignoreEnd: aTag.
			^ false ].
	self stack hasUnclosedElements ifTrue: [ builder error: #'end-tag-with-unclosed-elements' ].
	builder switchTo: #afterBody.
	^ true
]

{ #category : 'rules' }
HTML5InBodyMode >> endBlock: aTag [
	"Closing an element starts with the implied end tags. The standard says so with an exception for dd and dt, which makes no difference: the element is in the end popped with all that is in it."

	<endTags:
	#( address article aside blockquote button center details dialog dir div dl fieldset figcaption figure footer header hgroup
	   listing main menu nav ol pre search section select summary ul dd dt )>
	(self stack inScope: aTag name) ifNil: [ self ignoreEnd: aTag ] ifNotNil: [ :entry | builder close: entry ]
]

{ #category : 'rules' }
HTML5InBodyMode >> endBody: aTag [

	<endTags: #( body )>
	self closeBodyWith: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> endBr: aTag [
	"It counts as a start tag without attributes."

	<endTags: #( br )>
	self ignoreEnd: aTag.
	self startReplaced: (HTML5Tag new
			 name: #br;
			 yourself)
]

{ #category : 'rules' }
HTML5InBodyMode >> endForm: aTag [
	"Outside of a template the form leaves the stack, and the elements that are open inside it stay."

	<endTags: #( form )>
	| entry |
	builder isInTemplate ifTrue: [ ^ self endBlock: aTag ].
	entry := builder formEntry.
	builder formEntry: nil.
	(entry isNil or: [ (self stack isInScope: entry) not ]) ifTrue: [ ^ self ignoreEnd: aTag ].
	builder generateImpliedEndTags.
	self current == entry ifFalse: [ builder error: #'end-tag-with-unclosed-elements' ].
	self stack remove: entry
]

{ #category : 'rules' }
HTML5InBodyMode >> endFormatting: aTag [

	<endTags: #( a b big code em font i nobr s small strike strong tt u )>
	(builder runAdoptionAgencyFor: aTag) ifFalse: [ self anyOtherEndTag: aTag ]
]

{ #category : 'rules' }
HTML5InBodyMode >> endHeading: aTag [
	"Any heading closes the last open one."

	<endTags: #( h1 h2 h3 h4 h5 h6 )>
	(self headingNames noneSatisfy: [ :each | (self stack inScope: each) isNotNil ]) ifTrue: [ ^ self ignoreEnd: aTag ].
	builder generateImpliedEndTags.
	(self current isNamed: aTag name) ifFalse: [ builder error: #'end-tag-with-unclosed-elements' ].
	[ self stack pop isNamedOneOf: self headingNames ] whileFalse
]

{ #category : 'rules' }
HTML5InBodyMode >> endHtml: aTag [

	<endTags: #( html )>
	(self closeBodyWith: aTag) ifTrue: [ builder mode endTag: aTag ]
]

{ #category : 'rules' }
HTML5InBodyMode >> endListItem: aTag [

	<endTags: #( li )>
	(self stack inListScope: #li) ifNil: [ self ignoreEnd: aTag ] ifNotNil: [ :entry | builder close: entry ]
]

{ #category : 'rules' }
HTML5InBodyMode >> endObject: aTag [

	<endTags: #( applet marquee object )>
	(self stack inScope: aTag name) ifNil: [ self ignoreEnd: aTag ] ifNotNil: [ :entry |
			builder close: entry.
			builder clearToMarker ]
]

{ #category : 'tokens' }
HTML5InBodyMode >> endOfFile [

	builder templateModes isEmpty ifFalse: [ ^ (builder modeNamed: #inTemplate) endOfFile ].
	self stack hasUnclosedElements ifTrue: [ builder error: #'unclosed-element-at-end-of-file' ]
]

{ #category : 'rules' }
HTML5InBodyMode >> endParagraph: aTag [

	<endTags: #( p )>
	(self stack inButtonScope: #p) ifNil: [
			self ignoreEnd: aTag.
			builder insertNamed: #p ].
	builder closeParagraph
]

{ #category : 'rules' }
HTML5InBodyMode >> endTemplate: aTag [

	<endTags: #( template )>
	builder endTemplate
]

{ #category : 'private' }
HTML5InBodyMode >> headingNames [

	^ #( h1 h2 h3 h4 h5 h6 )
]

{ #category : 'tokens' }
HTML5InBodyMode >> nullCharacter [
	"Ignore the token. The tokenizer has the error already."

	
]

{ #category : 'rules' }
HTML5InBodyMode >> startAnchor: aTag [

	<startTags: #( a )>
	(builder formatting lastNamed: #a) ifNotNil: [ :entry |
			self ignoreStart: aTag.
			self endFormatting: aTag.
			entry isActive ifTrue: [ builder formatting remove: entry ].
			entry isOpen ifTrue: [ self stack remove: entry ] ].
	self startFormatting: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startBlock: aTag [

	<startTags:
	#( address article aside blockquote center details dialog dir div dl fieldset figcaption figure footer header hgroup main menu
	   nav ol p search section summary ul )>
	builder closeParagraph.
	builder insert: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startBody: aTag [

	<startTags: #( body )>
	| body |
	self ignoreStart: aTag.
	body := self bodyEntry.
	(body isNil or: [ builder isInTemplate ]) ifTrue: [ ^ self ].
	builder framesetNotOk.
	builder addAttributesOf: aTag to: body element
]

{ #category : 'rules' }
HTML5InBodyMode >> startButton: aTag [

	<startTags: #( button )>
	(self stack inScope: #button) ifNotNil: [ :entry |
			self ignoreStart: aTag.
			builder generateImpliedEndTags.
			self stack popTo: entry ].
	builder reconstructFormatting.
	builder insert: aTag.
	builder framesetNotOk
]

{ #category : 'rules' }
HTML5InBodyMode >> startDefinition: aTag [

	<startTags: #( dd dt )>
	self startItem: aTag closing: #( dd dt )
]

{ #category : 'rules' }
HTML5InBodyMode >> startForm: aTag [

	<startTags: #( form )>
	| entry isInTemplate |
	isInTemplate := builder isInTemplate.
	(builder hasFormPointer and: [ isInTemplate not ]) ifTrue: [ ^ self ignoreStart: aTag ].
	builder closeParagraph.
	entry := builder insert: aTag.
	isInTemplate ifFalse: [ builder formEntry: entry ]
]

{ #category : 'rules' }
HTML5InBodyMode >> startFormatting: aTag [

	<startTags: #( b big code em font i s small strike strong tt u )>
	builder reconstructFormatting.
	builder insertFormatting: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startFrameset: aTag [
	"A frameset can still take the place of a body that shows nothing."

	<startTags: #( frameset )>
	| body |
	self ignoreStart: aTag.
	body := self bodyEntry.
	(body isNil or: [ builder isFramesetOk not ]) ifTrue: [ ^ self ].
	body element remove.
	self stack popTo: body.
	builder insert: aTag.
	builder switchTo: #inFrameset
]

{ #category : 'rules' }
HTML5InBodyMode >> startHeading: aTag [

	<startTags: #( h1 h2 h3 h4 h5 h6 )>
	builder closeParagraph.
	(self current isNamedOneOf: self headingNames) ifTrue: [
			self ignoreStart: aTag.
			self stack pop ].
	builder insert: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startHtml: aTag [

	<startTags: #( html )>
	self ignoreStart: aTag.
	builder isInTemplate ifFalse: [ builder addAttributesOf: aTag to: self stack first element ]
]

{ #category : 'rules' }
HTML5InBodyMode >> startIframe: aTag [

	<startTags: #( iframe )>
	builder framesetNotOk.
	builder insertRawText: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startImage: aTag [
	"Don't ask, says the standard."

	<startTags: #( image )>
	self ignoreStart: aTag.
	aTag name: #img.
	self startTag: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startInHead: aTag [

	<startTags: #( base basefont bgsound link meta noframes script style template title )>
	(builder modeNamed: #inHead) startTag: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startInput: aTag [

	<startTags: #( input )>
	(builder isContextNamed: #select) ifTrue: [ ^ self ignoreStart: aTag ].
	(self stack inScope: #select) ifNotNil: [ :entry |
			self ignoreStart: aTag.
			self stack popTo: entry ].
	builder reconstructFormatting.
	builder insertVoid: aTag.
	aTag isHiddenInput ifFalse: [ builder framesetNotOk ]
]

{ #category : 'private' }
HTML5InBodyMode >> startItem: aTag closing: anArray [

	| entry |
	builder framesetNotOk.
	entry := self current itemBoundary.
	(entry isNamedOneOf: anArray) ifTrue: [ builder close: entry ].
	builder closeParagraph.
	builder insert: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startListItem: aTag [
	"The loop of the standard stops at the first item or at the first special element that is not address, div or p. An entry of the stack knows it."

	<startTags: #( li )>
	self startItem: aTag closing: #( li )
]

{ #category : 'rules' }
HTML5InBodyMode >> startMath: aTag [

	<startTags: #( math )>
	builder reconstructFormatting.
	builder insertForeign: aTag namespace: #mathml
]

{ #category : 'rules' }
HTML5InBodyMode >> startMisplaced: aTag [

	<startTags: #( caption col colgroup frame head tbody td tfoot th thead tr )>
	self ignoreStart: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startNobr: aTag [

	<startTags: #( nobr )>
	builder reconstructFormatting.
	(self stack inScope: #nobr) ifNotNil: [
			self ignoreStart: aTag.
			self endFormatting: aTag.
			builder reconstructFormatting ].
	builder insertFormatting: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startNoembed: aTag [

	<startTags: #( noembed )>
	builder insertRawText: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startNoscript: aTag [

	<startTags: #( noscript )>
	builder isScripting
		ifTrue: [ builder insertRawText: aTag ]
		ifFalse: [ self anyOtherStartTag: aTag ]
]

{ #category : 'rules' }
HTML5InBodyMode >> startObject: aTag [

	<startTags: #( applet marquee object )>
	builder reconstructFormatting.
	builder insert: aTag.
	builder insertMarker.
	builder framesetNotOk
]

{ #category : 'rules' }
HTML5InBodyMode >> startOption: aTag [

	<startTags: #( option )>
	(self stack inScope: #select) ifNil: [ (self current isNamed: #option) ifTrue: [ self stack pop ] ] ifNotNil: [
			builder generateImpliedEndTagsExcept: #optgroup.
			(self stack inScope: #option) ifNotNil: [ builder error: #'unclosed-option' ] ].
	builder reconstructFormatting.
	builder insertOption: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startOptionGroup: aTag [

	<startTags: #( optgroup )>
	(self stack inScope: #select) ifNil: [ (self current isNamed: #option) ifTrue: [ self stack pop ] ] ifNotNil: [
			builder generateImpliedEndTags.
			self checkOptionsClosed ].
	builder reconstructFormatting.
	builder insert: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startParameter: aTag [

	<startTags: #( param source track )>
	builder insertVoid: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startPlaintext: aTag [

	<startTags: #( plaintext )>
	builder closeParagraph.
	builder insert: aTag.
	builder tokenizer switchTo: #plaintextState
]

{ #category : 'rules' }
HTML5InBodyMode >> startPreformatted: aTag [

	<startTags: #( pre listing )>
	builder closeParagraph.
	builder insert: aTag.
	builder skipNewline.
	builder framesetNotOk
]

{ #category : 'rules' }
HTML5InBodyMode >> startReplaced: aTag [

	<startTags: #( area br embed img keygen wbr )>
	builder reconstructFormatting.
	builder insertVoid: aTag.
	builder framesetNotOk
]

{ #category : 'rules' }
HTML5InBodyMode >> startRubyBase: aTag [

	<startTags: #( rb rtc )>
	(self stack inScope: #ruby) ifNotNil: [
			builder generateImpliedEndTags.
			(self current isNamed: #ruby) ifFalse: [ self ignoreStart: aTag ] ].
	builder insert: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startRubyText: aTag [

	<startTags: #( rp rt )>
	(self stack inScope: #ruby) ifNotNil: [
			builder generateImpliedEndTagsExcept: #rtc.
			(self current isNamedOneOf: #( rtc ruby )) ifFalse: [ self ignoreStart: aTag ] ].
	builder insert: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startRule: aTag [

	<startTags: #( hr )>
	builder closeParagraph.
	(self stack inScope: #select) ifNotNil: [
			builder generateImpliedEndTags.
			self checkOptionsClosed ].
	builder insertVoid: aTag.
	builder framesetNotOk
]

{ #category : 'rules' }
HTML5InBodyMode >> startSVG: aTag [

	<startTags: #( svg )>
	builder reconstructFormatting.
	builder insertForeign: aTag namespace: #svg
]

{ #category : 'rules' }
HTML5InBodyMode >> startSelect: aTag [
	"A select inside a select closes the outer one."

	<startTags: #( select )>
	(builder isContextNamed: #select) ifTrue: [ ^ self ignoreStart: aTag ].
	(self stack inScope: #select) ifNotNil: [ :entry |
			self ignoreStart: aTag.
			^ self stack popTo: entry ].
	builder reconstructFormatting.
	builder insert: aTag.
	builder framesetNotOk
]

{ #category : 'rules' }
HTML5InBodyMode >> startSelectedContent: aTag [
	"4.10.17 The selectedcontent element: it gets a copy of what is in the selected option."

	<startTags: #( selectedcontent )>
	builder reconstructFormatting.
	builder insertSelectedContent: aTag
]

{ #category : 'rules' }
HTML5InBodyMode >> startTable: aTag [

	<startTags: #( table )>
	builder document quirksMode == #quirks ifFalse: [ builder closeParagraph ].
	builder insert: aTag.
	builder framesetNotOk.
	builder switchTo: #inTable
]

{ #category : 'rules' }
HTML5InBodyMode >> startTextarea: aTag [

	<startTags: #( textarea )>
	builder insertRCDATA: aTag.
	builder skipNewline.
	builder framesetNotOk
]

{ #category : 'rules' }
HTML5InBodyMode >> startXmp: aTag [

	<startTags: #( xmp )>
	builder closeParagraph.
	builder reconstructFormatting.
	builder framesetNotOk.
	builder insertRawText: aTag
]
