"
I write an element as HTML that can stand in Markdown. A block of HTML ends there at an empty line, so I write a line feed of the text as a reference:

```smalltalk
| table |
table := (HTML5Parser parse: '<table><tr><td colspan=""2"" class=""x""><pre>a', String lf, String lf, 'b</pre></table>') querySelector: 'table'.
table markdown. ""'<table><tbody><tr><td colspan=""""2""""><pre>a&#10;&#10;b</pre></td></tr></tbody></table>'""
```

Unless the writer keeps all HTML, I leave out scripts, style sheets and comments, and the attributes that are only for them. Addresses are absolute when the writer has a base.

In the middle of a paragraph, a reader takes the text between two tags for Markdown. There I write its signs as references too.
"
Class {
	#name : 'HTML5MarkupWriter',
	#superclass : 'HTML5Writer',
	#instVars : [
		'writer',
		'isInline',
		'preserved',
		'isLineStart'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Markdown-Spelling',
	#package : 'HTML5-Markdown',
	#tag : 'Spelling'
}

{ #category : 'instance creation' }
HTML5MarkupWriter class >> for: aWriter [
	"The argument is the writer whose settings I follow."

	^ self new
		  writer: aWriter;
		  yourself
]

{ #category : 'private' }
HTML5MarkupWriter >> closeLast [

	(self preservesSpaceIn: ends last) ifTrue: [ preserved := preserved - 1 ].
	super closeLast.
	isLineStart := false
]

{ #category : 'accessing' }
HTML5MarkupWriter >> escaped: aString [
	"Answer the text for a place between tags."

	^ String streamContents: [ :output |
			  stream := output.
			  self writeEscaped: aString inAttribute: false ]
]

{ #category : 'accessing' }
HTML5MarkupWriter >> escapedValue: aString [
	"Answer the string for a place between the quotes of an attribute."

	^ String streamContents: [ :output |
			  stream := output.
			  self writeEscaped: aString inAttribute: true ]
]

{ #category : 'initialization' }
HTML5MarkupWriter >> initialize [

	super initialize.
	isInline := false.
	preserved := 0.
	isLineStart := false
]

{ #category : 'initialization' }
HTML5MarkupWriter >> isInline: aBoolean [

	isInline := aBoolean
]

{ #category : 'testing' }
HTML5MarkupWriter >> isKept: anAttribute of: anElement [
	"The attributes for scripts and style sheets say nothing to a reader of the text."

	| name |
	name := anAttribute name.
	writer isFaithful ifTrue: [ ^ true ].
	(#( 'class' 'id' 'style' 'role' 'tabindex' ) includes: name) ifTrue: [ ^ false ].
	^ (#( 'on' 'data-' 'aria-' ) anySatisfy: [ :each | name beginsWith: each ]) not
]

{ #category : 'testing' }
HTML5MarkupWriter >> isLeftOut: anElement [

	writer isFaithful ifTrue: [ ^ false ].
	^ (HTML5Display of: anElement) == #none and: [
			  (#( source track param area map col colgroup rp ) includes: anElement name asSymbol) not and: [
				  (anElement isHTMLNamed: #input) not ] ]
]

{ #category : 'writing' }
HTML5MarkupWriter >> leaveOut: anElement [
	"As everywhere, what an attribute hides is a loss, and what is never shown is none."

	(HTML5Display isNeverShown: anElement) ifFalse: [ writer lose: anElement ]
]

{ #category : 'accessing' }
HTML5MarkupWriter >> markupOf: aNode [

	^ String streamContents: [ :output |
			  stream := output.
			  self write: aNode ]
]

{ #category : 'testing' }
HTML5MarkupWriter >> preservesSpaceIn: aNameOrNil [

	^ #( 'pre' 'textarea' 'listing' ) includes: aNameOrNil
]

{ #category : 'private' }
HTML5MarkupWriter >> referenceFor: aCharacter inAttribute: aBoolean [

	aCharacter == LineFeed ifTrue: [ ^ (aBoolean or: [ preserved > 0 ]) ifTrue: [ '&#10;' ] ].
	aCharacter == CarriageReturn ifTrue: [ ^ '&#13;' ].
	(isInline and: [ aBoolean not and: [ '\`*_~[]!:@' includes: aCharacter ] ]) ifTrue: [
		^ '&#' , aCharacter asInteger printString , ';' ].
	^ super referenceFor: aCharacter inAttribute: aBoolean
]

{ #category : 'accessing' }
HTML5MarkupWriter >> startTagOf: anElement [

	^ String streamContents: [ :output |
			  stream := output.
			  self writeStartTagOf: anElement ]
]

{ #category : 'private' }
HTML5MarkupWriter >> valueOf: anAttribute in: anElement [

	^ (#( 'href' 'src' 'poster' 'action' 'cite' 'formaction' 'srcset' ) includes: anAttribute name)
		  ifTrue: [
				  anAttribute name = 'srcset'
					  ifTrue: [ writer addressesOf: anAttribute value ]
					  ifFalse: [ writer addressOf: anAttribute value ] ]
		  ifFalse: [ anAttribute value ]
]

{ #category : 'private' }
HTML5MarkupWriter >> writeBlank: aString from: start to: stop [
	"White space is one space, or one line feed where the page had one. Two in a row would end the block."

	isLineStart ifTrue: [ ^ self ].
	(isInline not and: [ (start to: stop) anySatisfy: [ :index | (aString at: index) == LineFeed ] ])
		ifTrue: [
				stream nextPut: LineFeed.
				isLineStart := true ]
		ifFalse: [ stream nextPut: Space ]
]

{ #category : 'nodes' }
HTML5MarkupWriter >> writeComment: aComment [
	"An empty line in a comment would end the block."

	writer isFaithful ifFalse: [ ^ self ].
	(aComment data includesSubstring: String lf , String lf) ifTrue: [ ^ writer lose: aComment ].
	super writeComment: aComment.
	isLineStart := false
]

{ #category : 'nodes' }
HTML5MarkupWriter >> writeElement: anElement [

	| name |
	(self isLeftOut: anElement) ifTrue: [ ^ self leaveOut: anElement ].
	name := anElement name.
	self writeStartTagOf: anElement.
	isLineStart := false.
	(self isVoid: anElement) ifTrue: [ ^ self ].
	(self preservesSpaceIn: name) ifTrue: [
			preserved := preserved + 1.
			(anElement firstChild isNotNil and: [ anElement firstChild isText and: [ anElement firstChild data beginsWith: String lf ] ])
				ifTrue: [ stream nextPutAll: '&#10;' ] ].
	self writeContentOfElement: anElement end: name
]

{ #category : 'writing' }
HTML5MarkupWriter >> writeRaw: aText [
	"No sign of such a text can be a reference. In a paragraph a reader takes them for Markdown, so there only words can stay. What is in an iframe is never shown."

	(isInline not or: [ aText data allSatisfy: [ :each | each isAlphaNumeric or: [ each == Space ] ] ]) ifTrue: [
		^ stream nextPutAll: aText data ].
	(writer isFaithful or: [ aText parent name ~~ #iframe ]) ifTrue: [ writer lose: aText parent ]
]

{ #category : 'private' }
HTML5MarkupWriter >> writeStartTagOf: anElement [

	stream
		nextPut: $<;
		nextPutAll: anElement name.
	anElement attributesDo: [ :each |
			(self isKept: each of: anElement) ifTrue: [
					stream
						space;
						nextPutAll: each name;
						nextPutAll: '="'.
					self writeEscaped: (self valueOf: each in: anElement) inAttribute: true.
					stream nextPut: $" ] ].
	stream nextPut: $>
]

{ #category : 'nodes' }
HTML5MarkupWriter >> writeText: aText [

	| data index |
	data := aText data.
	(self isRawIn: aText parent) ifTrue: [ ^ self writeRaw: aText ].
	preserved > 0 ifTrue: [ ^ self writeEscaped: data inAttribute: false ].
	index := 1.
	[ index <= data size ] whileTrue: [
			| start isBlank |
			start := index.
			isBlank := Whitespace includes: (data at: start).
			[ index <= data size and: [ (Whitespace includes: (data at: index)) = isBlank ] ] whileTrue: [ index := index + 1 ].
			isBlank
				ifTrue: [ self writeBlank: data from: start to: index - 1 ]
				ifFalse: [
						self writeEscaped: (data copyFrom: start to: index - 1) inAttribute: false.
						isLineStart := false ] ]
]

{ #category : 'initialization' }
HTML5MarkupWriter >> writer: aWriter [

	writer := aWriter
]
