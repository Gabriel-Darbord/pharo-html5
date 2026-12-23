"
I hold the rules for parsing tokens in foreign content (13.2.6.5 of the HTML Standard): those for the inside of `svg` and `math`. The standard says that I am no insertion mode. I look like one because my rules are written in the same way.
"
Class {
	#name : 'HTML5ForeignContent',
	#superclass : 'HTML5InsertionMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'tokens' }
HTML5ForeignContent >> anyOtherEndTag: aTag [
	"The loop of the standard walks up through the elements of SVG and MathML, and leaves the rest to the insertion mode when it comes to one of HTML."

	| entry |
	self current == self stack first ifTrue: [ ^ self ignoreEnd: aTag ].
	self current chainName = aTag name ifFalse: [ builder error: #'unexpected-end-tag' ].
	entry := self stack lastForeignNamed: aTag name.
	(entry isNil or: [ entry nearestHTML ~~ self current nearestHTML ]) ifTrue: [ ^ builder mode endTag: aTag ].
	self stack popTo: entry
]

{ #category : 'tokens' }
HTML5ForeignContent >> anyOtherStartTag: aTag [

	builder insertForeign: aTag namespace: builder adjustedCurrent element namespace
]

{ #category : 'tokens' }
HTML5ForeignContent >> charactersIn: aString from: start to: stop [

	builder insertCharactersIn: aString from: start to: stop.
	(builder isFramesetOk and: [ (self endOfWhitespaceIn: aString from: start to: stop) < stop ]) ifTrue: [ builder framesetNotOk ]
]

{ #category : 'rules' }
HTML5ForeignContent >> endHTMLElement: aTag [

	<endTags: #( br p )>
	self ignoreEnd: aTag.
	self leaveForeignContent.
	builder mode endTag: aTag
]

{ #category : 'private' }
HTML5ForeignContent >> leaveForeignContent [

	[ self current isHTML or: [ self current kind isMathMLTextIntegrationPoint or: [ self current isHTMLIntegrationPoint ] ] ]
		whileFalse: [ self stack pop ]
]

{ #category : 'tokens' }
HTML5ForeignContent >> nullCharacter [
	"The tokenizer has the error already."

	builder insertCharactersIn: (String with: ReplacementCharacter) from: 1 to: 1
]

{ #category : 'rules' }
HTML5ForeignContent >> startFont: aTag [
	"SVG has a font element too, without these attributes."

	<startTags: #( font )>
	(#( 'color' 'face' 'size' ) anySatisfy: [ :each | aTag includesAttribute: each ])
		ifTrue: [ self startHTMLElement: aTag ]
		ifFalse: [ self anyOtherStartTag: aTag ]
]

{ #category : 'rules' }
HTML5ForeignContent >> startHTMLElement: aTag [
	"These elements of HTML end the SVG or MathML around them."

	<startTags:
	#( b big blockquote body br center code dd div dl dt em embed h1 h2 h3 h4 h5 h6 head hr i img li listing menu meta nobr ol p pre
	   ruby s small span strong strike sub sup table tt u ul var )>
	self ignoreStart: aTag.
	self leaveForeignContent.
	builder mode startTag: aTag
]

{ #category : 'rules' }
HTML5ForeignContent >> startHtml: aTag [
	"An html tag has no rule here."

	<startTags: #( html )>
	self anyOtherStartTag: aTag
]
