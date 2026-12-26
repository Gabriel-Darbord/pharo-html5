"
I make blocks from which a reader of Markdown gets the same elements back. Where Markdown would change something, such as an attribute, an `i` that comes back as `em`, or an empty paragraph, I keep the HTML.

```smalltalk
| writer |
writer := HTML5MarkdownWriter new keepAllHTML; yourself.
writer textOf: (HTML5Parser parse: '<p>an <i class=""x"">old</i> <em>word</em>'). ""'an <i class=""""x"""">old</i> *word*'""
```
"
Class {
	#name : 'HTML5FaithfulBuilder',
	#superclass : 'HTML5OutlineBuilder',
	#category : 'HTML5-Markdown-Building',
	#package : 'HTML5-Markdown',
	#tag : 'Building'
}

{ #category : 'building' }
HTML5FaithfulBuilder >> add: aContainer [

	(aContainer isList and: [ aContainer isExact not ]) ifTrue: [ ^ self addMarkupOf: aContainer element ].
	aContainer isItem
		ifTrue: [ container addItem: aContainer ]
		ifFalse: [ container add: aContainer ]
]

{ #category : 'building' }
HTML5FaithfulBuilder >> addOther: anElement [
	"The tags stay as HTML. Markdown can stand between them when no text is there without an element around it."

	(self hasOnlyBlocks: anElement) ifFalse: [ ^ self addMarkupOf: anElement ].
	self
		visitContainer: (HTML5ElementBlock new
				 startTag: (blockMarkup startTagOf: anElement);
				 yourself)
		of: anElement
]

{ #category : 'building' }
HTML5FaithfulBuilder >> addTagsOf: anElement [

	| span |
	(survey hasBlocks: anElement) ifTrue: [ ^ self addOther: anElement ].
	(blockMarkup isVoid: anElement) ifTrue: [ ^ self openRun addRaw: (blockMarkup startTagOf: anElement) ].
	span := HTML5InlineSpan kind: #html element: anElement.
	span staysEmpty: true.
	self visitSpan: span
]

{ #category : 'building' }
HTML5FaithfulBuilder >> endContainer: aBlock [

	self endRun.
	aBlock isItem ifFalse: [ aBlock finish ]
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> hasInlinesTogether: anElement [
	"Answer whether two inline elements with blocks in them stand next to each other. The line feed between two blocks would be a space there."

	| isAfterInline |
	isAfterInline := false.
	anElement contentNode children do: [ :each |
			each isText ifTrue: [ isAfterInline := false ].
			(each isElement and: [ (self isHiddenPart: each) not ]) ifTrue: [
					| isInline |
					isInline := (HTML5Display isBlock: each) not.
					(isInline and: [ isAfterInline ]) ifTrue: [ ^ true ].
					isAfterInline := isInline ] ].
	^ false
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> hasOnlyBlocks: anElement [

	^ (anElement contentNode children allSatisfy: [ :each |
			   each isElement
				   ifTrue: [ each isHTML and: [ (self isBlockLevel: each) or: [ self isHiddenPart: each ] ] ]
				   ifFalse: [ each isText not or: [ each isBlank ] ] ]) and: [ (self hasInlinesTogether: anElement) not ]
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> hasOnlyInlines: anElement [

	^ anElement children noneSatisfy: [ :each | each isElement and: [ each isHTML and: [ self isBlockLevel: each ] ] ]
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> hasOnlyItems: aList [

	| items |
	items := aList childElements.
	^ items isNotEmpty and: [
			  (items allSatisfy: [ :each |
				   (each isHTMLNamed: #li) and: [ (self isBare: each) and: [ (self hasInlinesTogether: each) not ] ] ]) and: [
				  aList children allSatisfy: [ :each | each isElement or: [ each isText and: [ each isBlank ] ] ] ] ]
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> hasUsual: aName in: anElement [
	"An address in Markdown is in one line."

	| address |
	address := anElement attributeAt: aName ifAbsent: [ ^ false ].
	^ address noneSatisfy: [ :each | each asInteger < 32 ]
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> hasUsualTitle: anElement [
	"A reader writes no attribute for an empty title."

	^ (anElement includesAttribute: 'title') not or: [ (self titleOf: anElement) isNotNil ]
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> hasWords: anElement [
	"Answer whether there is more than white space and line breaks in the element."

	| hasElements |
	hasElements := false.
	anElement elementsDo: [ :each | each name == #br ifFalse: [ hasElements := true ] ].
	^ hasElements or: [ (self collapsed: anElement text) isNotEmpty ]
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> is: anElement onlyWith: someNames [

	anElement attributesDo: [ :each | (someNames includes: each name) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> isBare: anElement [

	anElement attributesDo: [ :each | ^ false ].
	^ true
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> isBeforeWord: anElement [
	"Answer whether a space and some text come after the box."

	| next |
	next := anElement nextSibling.
	^ next isNotNil and: [ next isText and: [ next isBlank not and: [ Whitespace includes: next data first ] ] ]
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> isBlockLevel: anElement [

	^ (HTML5Display isBlock: anElement) or: [ survey hasBlocks: anElement ]
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> isBlockPlace [
	"Answer whether no text is open, so that a block can stand here."

	^ run isNil and: [ mode isNil and: [ isParagraph not and: [ spans isEmpty ] ] ]
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> isHidden: anElement [

	^ false
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> isHiddenPart: anElement [

	^ #( script style template title link meta base noframes ) includes: anElement name
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> isUsualCode: anElement [

	| text name |
	text := anElement text.
	((self is: anElement onlyWith: #( 'class' )) and: [
			 (anElement children allSatisfy: [ :each | each isText ]) and: [
				 (text includes: CarriageReturn) not and: [ text isEmpty or: [ text endsWith: String lf ] ] ] ]) ifFalse: [ ^ false ].
	name := anElement attributeAt: 'class' ifAbsent: [ 'language-c' ].
	((name beginsWith: 'language-') and: [
		 name size > 9 and: [ name noneSatisfy: [ :each | each asInteger <= 32 or: [ '\&~`' includes: each ] ] ] ]) ifFalse: [ ^ false ].
	^ (blockMarkup hasLostSpaces: text in: anElement) not
]

{ #category : 'testing' }
HTML5FaithfulBuilder >> isVisible: aRun [

	^ aRun isEmpty not
]

{ #category : 'visiting - inlines' }
HTML5FaithfulBuilder >> visit: anElement asSpan: aSymbol [

	| span |
	(survey hasBlocks: anElement) ifTrue: [ ^ self addOther: anElement ].
	(self isBare: anElement) ifFalse: [ ^ self addTagsOf: anElement ].
	span := HTML5InlineSpan kind: aSymbol element: anElement.
	span staysEmpty: true.
	self visitSpan: span
]

{ #category : 'visiting - inlines' }
HTML5FaithfulBuilder >> visitBreak: anElement [

	<elements: #( br )>
	(self isBare: anElement)
		ifTrue: [ self openRun addBreak ]
		ifFalse: [ self addTagsOf: anElement ]
]

{ #category : 'visiting - blocks' }
HTML5FaithfulBuilder >> visitBulletList: anElement [

	<elements: #( ul )>
	((self isBare: anElement) and: [ self hasOnlyItems: anElement ]) ifFalse: [ ^ self addOther: anElement ].
	super visitBulletList: anElement
]

{ #category : 'visiting - inlines' }
HTML5FaithfulBuilder >> visitCode: anElement [

	<elements: #( code )>
	(survey hasBlocks: anElement) ifTrue: [ ^ self addOther: anElement ].
	((self isBare: anElement) and: [
		 (anElement children allSatisfy: [ :each | each isText ]) and: [ (self collapsed: anElement text) isNotEmpty ] ]) ifFalse: [
		^ self addTagsOf: anElement ].
	self addInlineCode: anElement text
]

{ #category : 'visiting' }
HTML5FaithfulBuilder >> visitComment: aComment [
	"An empty line in a comment would end the paragraph, and some signs at the start of a line too. A heading and a cell have only one line."

	| text lines |
	text := aComment html.
	self isBlockPlace ifTrue: [
			(blockMarkup hasLostSpaces: text in: aComment) ifTrue: [ ^ writer lose: aComment ].
			^ container add: (HTML5RawBlock new
					   contents: text startState: #block endState: #closed;
					   yourself) ].
	lines := text splitOn: LineFeed.
	(lines size = 1 or: [
		 mode isNil and: [
			 lines allButFirst allSatisfy: [ :each | each isNotEmpty and: [ HTML5BaseAddress isASCIILetter: each first ] ] ] ]) ifFalse: [
		^ writer lose: aComment ].
	self openRun addRaw: text
]

{ #category : 'visiting - inlines' }
HTML5FaithfulBuilder >> visitEmphasis: anElement [

	<elements: #( em )>
	self visit: anElement asSpan: #emphasis
]

{ #category : 'visiting - inlines' }
HTML5FaithfulBuilder >> visitForeign: anElement [

	self openRun addRaw: (inlineMarkup markupOf: anElement)
]

{ #category : 'visiting - blocks' }
HTML5FaithfulBuilder >> visitHeading: anElement [

	<elements: #( h1 h2 h3 h4 h5 h6 )>
	((self isBare: anElement) and: [ self hasOnlyInlines: anElement ]) ifFalse: [ ^ self addOther: anElement ].
	(self hasWords: anElement) ifTrue: [ ^ super visitHeading: anElement ].
	(anElement children allSatisfy: [ :each | each isText ]) ifFalse: [ ^ self addOther: anElement ].
	self endRun.
	container add: (HTML5HeadingBlock new
			 contents: '' level: anElement name last digitValue;
			 yourself)
]

{ #category : 'visiting - inlines' }
HTML5FaithfulBuilder >> visitImage: anElement [

	<elements: #( img )>
	((self is: anElement onlyWith: #( 'src' 'alt' 'title' )) and: [
		 (self hasUsual: 'src' in: anElement) and: [ (anElement includesAttribute: 'alt') and: [ self hasUsualTitle: anElement ] ] ])
		ifFalse: [ ^ self addTagsOf: anElement ].
	self openRun addToken: (HTML5InlineImage new
			 address: (writer addressOf: (anElement attributeAt: 'src'))
			 alternative: (self collapsed: (anElement attributeAt: 'alt'))
			 title: (self titleOf: anElement);
			 yourself)
]

{ #category : 'visiting - inlines' }
HTML5FaithfulBuilder >> visitInput: anElement [
	"GitHub writes a task with a checkbox that a reader cannot change."

	<elements: #( input )>
	((self is: anElement onlyWith: #( 'type' 'disabled' 'checked' )) and: [
			 (anElement includesAttribute: 'disabled') and: [
				 (anElement attributeAt: 'type' ifAbsent: [ '' ]) = 'checkbox' and: [
					 self isPlaceForTask and: [ self isBeforeWord: anElement ] ] ] ])
		ifTrue: [ super visitInput: anElement ]
		ifFalse: [ self addTagsOf: anElement ]
]

{ #category : 'visiting - blocks' }
HTML5FaithfulBuilder >> visitItem: anElement [

	<elements: #( li )>
	container isList ifFalse: [ ^ self addOther: anElement ].
	super visitItem: anElement
]

{ #category : 'visiting - inlines' }
HTML5FaithfulBuilder >> visitLink: anElement [

	<elements: #( a )>
	| span |
	(survey hasBlocks: anElement) ifTrue: [ ^ self addOther: anElement ].
	((self is: anElement onlyWith: #( 'href' 'title' )) and: [
		 (self hasUsual: 'href' in: anElement) and: [ (self hasUsualTitle: anElement) and: [ (openKinds includes: #link) not ] ] ])
		ifFalse: [ ^ self addTagsOf: anElement ].
	span := HTML5InlineSpan kind: #link element: anElement.
	span staysEmpty: true.
	span address: (writer addressOf: (anElement attributeAt: 'href')) title: (self titleOf: anElement).
	self visitSpan: span
]

{ #category : 'visiting - blocks' }
HTML5FaithfulBuilder >> visitNumberedList: anElement [
	"A reader writes the attribute start only when it is not 1."

	<elements: #( ol )>
	| start |
	start := anElement attributeAt: 'start' ifAbsent: [ nil ].
	((self is: anElement onlyWith: #( 'start' )) and: [
			 (self hasOnlyItems: anElement) and: [
					 start isNil or: [
							 start size < 10 and: [
								 (HTML5Display numberIn: start ifNone: [ 1 ]) printString = start and: [ start ~= '1' and: [ start first ~~ $- ] ] ] ] ] ])
		ifFalse: [ ^ self addOther: anElement ].
	super visitNumberedList: anElement
]

{ #category : 'visiting - blocks' }
HTML5FaithfulBuilder >> visitParagraph: anElement [

	<elements: #( p )>
	((self isBare: anElement) and: [ (self hasOnlyInlines: anElement) and: [ self hasWords: anElement ] ]) ifFalse: [
		^ self addOther: anElement ].
	super visitParagraph: anElement
]

{ #category : 'visiting - blocks' }
HTML5FaithfulBuilder >> visitPreformatted: anElement [
	"Markdown has a code element in the pre element, and a line feed at the end of its text."

	<elements: #( pre )>
	| code text |
	code := anElement firstChild.
	((self isBare: anElement) and: [
			 code isNotNil and: [
				 code nextSibling isNil and: [ code isElement and: [ (code isHTMLNamed: #code) and: [ self isUsualCode: code ] ] ] ] ])
		ifFalse: [ ^ self addMarkupOf: anElement ].
	text := code text.
	self endRun.
	self addCode: (text ifEmpty: [ nil ] ifNotEmpty: [ text allButLast ]) of: anElement
]

{ #category : 'visiting - blocks' }
HTML5FaithfulBuilder >> visitQuote: anElement [

	<elements: #( blockquote )>
	((self isBare: anElement) and: [ self hasOnlyBlocks: anElement ]) ifFalse: [ ^ self addOther: anElement ].
	super visitQuote: anElement
]

{ #category : 'visiting' }
HTML5FaithfulBuilder >> visitRawText: anElement [
	"Inside a paragraph, the text of a script would be read as Markdown."

	<elements: #( script style template title noembed noframes noscript iframe xmp plaintext )>
	(self isBlockPlace and: [ anElement name ~~ #iframe ]) ifTrue: [ ^ self addMarkupOf: anElement ].
	self openRun addRaw: (inlineMarkup markupOf: anElement)
]

{ #category : 'visiting - blocks' }
HTML5FaithfulBuilder >> visitRule: anElement [

	<elements: #( hr )>
	(self isBare: anElement)
		ifTrue: [ super visitRule: anElement ]
		ifFalse: [ self addMarkupOf: anElement ]
]

{ #category : 'building' }
HTML5FaithfulBuilder >> visitSpan: aSpan [

	self openSpan: aSpan.
	self visitChildrenOf: aSpan element then: [ self closeSpan ]
]

{ #category : 'visiting - inlines' }
HTML5FaithfulBuilder >> visitStrike: anElement [

	<elements: #( del )>
	self visit: anElement asSpan: #strike
]

{ #category : 'visiting - inlines' }
HTML5FaithfulBuilder >> visitStrong: anElement [

	<elements: #( strong )>
	self visit: anElement asSpan: #strong
]

{ #category : 'visiting - tables' }
HTML5FaithfulBuilder >> visitTable: anElement [

	<elements: #( table )>
	(writer isGitHub and: [ HTML5TableCheck new isExact: anElement in: survey ]) ifFalse: [ ^ self addMarkupOf: anElement ].
	self visitSimpleTable: anElement
]

{ #category : 'visiting - blocks' }
HTML5FaithfulBuilder >> visitTablePart: anElement [

	<elements: #( caption thead tbody tfoot tr td th colgroup col )>
	table ifNil: [ ^ self addMarkupOf: anElement ].
	self perform: (HTML5OutlineBuilder handlers at: anElement name) with: anElement
]

{ #category : 'visiting - blocks' }
HTML5FaithfulBuilder >> visitUnknown: anElement [
	"All elements that are not in the methods of the other categories."

	(self isBlockLevel: anElement) ifTrue: [ ^ self addOther: anElement ].
	self addTagsOf: anElement
]

{ #category : 'visiting' }
HTML5FaithfulBuilder >> visitWhole: anElement [

	<elements: #( select textarea object audio video embed math svg button )>
	(survey hasBlocks: anElement) ifTrue: [ ^ self addOther: anElement ].
	self openRun addRaw: (inlineMarkup markupOf: anElement)
]
