"
I am the Markdown of one paragraph, heading or cell, before its characters are escaped. For each character I know where it is from: the signs of Markdown, or the text of the page.

A character of the text gets a backslash only where a reader would take it for a sign. That depends on what is around it, so I look when all is there:

```smalltalk
| draft |
draft := HTML5MarkdownDraft new.
draft addText: '2 * 3 * 4, *a*, snake_case, [x], 1. b, &amp; & c'.
draft contents. ""'2 * 3 * 4, \*a\*, snake_case, [x], 1. b, \&amp; & c'""
```

My questions go forwards or backwards over the text once each, and not from every character to the end, so a long paragraph takes a time in proportion to its size.
"
Class {
	#name : 'HTML5MarkdownDraft',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'origins',
		'text',
		'masks',
		'escapes',
		'references',
		'isGitHub',
		'hasDefinitions',
		'isCell',
		'isLine',
		'startsItem',
		'followsBox'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Markdown-Spelling',
	#package : 'HTML5-Markdown',
	#tag : 'Spelling'
}

{ #category : 'adding' }
HTML5MarkdownDraft >> add: aString origin: anInteger [

	stream nextPutAll: aString.
	aString size timesRepeat: [ origins nextPut: anInteger ]
]

{ #category : 'adding' }
HTML5MarkdownDraft >> addDelimiter: aString [
	"The signs of an emphasis."

	self add: aString origin: 3
]

{ #category : 'adding' }
HTML5MarkdownDraft >> addLinkText: aString [
	"The text of a link or an image. Its brackets would end it."

	self add: aString origin: 2
]

{ #category : 'adding' }
HTML5MarkdownDraft >> addMarkup: aString [
	"What is to stay as it is."

	self add: aString origin: 0
]

{ #category : 'adding' }
HTML5MarkdownDraft >> addText: aString [

	self add: aString origin: 1
]

{ #category : 'accessing' }
HTML5MarkdownDraft >> contents [

	self read.
	escapes := ByteArray new: text size.
	(text anySatisfy: [ :each | '\`*_~[]!<&' includes: each ]) ifTrue: [ self markSigns ].
	isLine ifTrue: [ self markEndOfHeading ].
	(isLine or: [ isCell ]) ifFalse: [ self linesDo: [ :start :stop | self markLineFrom: start to: stop ] ].
	^ String streamContents: [ :output | self writeOn: output ]
]

{ #category : 'accessing' }
HTML5MarkdownDraft >> contentsEscaping: signs [
	"Answer an address or a title. Only these signs have a meaning in it, and backslashes and references."

	self read.
	escapes := ByteArray new: text size.
	text withIndexDo: [ :each :index |
			((signs includes: each) or: [
				 (each == $\ and: [ index = text size or: [ self isBackslashAt: index ] ]) or: [
					 each == $& and: [ self isReferenceAt: index ] ] ]) ifTrue: [ self escape: index ] ].
	^ String streamContents: [ :output | self writeOn: output ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> escape: anInteger [

	escapes at: anInteger put: 1
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> escapeFrom: start to: stop [

	start to: stop do: [ :index | self escape: index ]
]

{ #category : 'initialization' }
HTML5MarkdownDraft >> followsBox: aBoolean [
	"The box of a task stands before the text, in the same line."

	followsBox := aBoolean
]

{ #category : 'initialization' }
HTML5MarkdownDraft >> hasDefinitions: aBoolean [
	"In a text with definitions of links, [word] can be a link."

	hasDefinitions := aBoolean
]

{ #category : 'initialization' }
HTML5MarkdownDraft >> initialize [

	super initialize.
	stream := WriteStream on: String new.
	origins := WriteStream on: ByteArray new.
	references := OrderedCollection new.
	isGitHub := true.
	hasDefinitions := false.
	isCell := false.
	isLine := false.
	startsItem := false.
	followsBox := false
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> is: aString allFrom: start to: stop [

	start to: stop do: [ :index | (aString includes: (text at: index)) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> isAfterCode: anInteger [
	"Answer whether the backticks before this one are the end of code."

	| index |
	index := anInteger - 1.
	[ index > 0 and: [ (text at: index) == $` ] ] whileTrue: [
			(self isTextAt: index) ifFalse: [ ^ true ].
			index := index - 1 ].
	^ false
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> isBackslashAt: anInteger [
	"Answer whether a backslash here would do something to the next character."

	| next |
	anInteger = text size ifTrue: [ ^ false ].
	next := text at: anInteger + 1.
	^ next == LineFeed or: [ (HTML5CharacterKind isSign: next) or: [ (self referenceFor: next at: anInteger + 1) isNotNil ] ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> isBullet: start to: stop [

	^ ('-+*' includes: (text at: start)) and: [ self isSpaceAt: start + 1 to: stop ]
]

{ #category : 'initialization' }
HTML5MarkdownDraft >> isCell: aBoolean [

	isCell := aBoolean
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> isDelimiter: aCharacter besides: start to: stop [

	^ (start > 1 and: [ (text at: start - 1) == aCharacter and: [ (self isTextAt: start - 1) not ] ]) or: [
		  stop < text size and: [ (text at: stop + 1) == aCharacter and: [ (self isTextAt: stop + 1) not ] ] ]
]

{ #category : 'initialization' }
HTML5MarkdownDraft >> isGitHub: aBoolean [

	isGitHub := aBoolean
]

{ #category : 'initialization' }
HTML5MarkdownDraft >> isLine: aBoolean [
	"The text comes after the signs of a heading, and not at the start of a line."

	isLine := aBoolean
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> isNumberFrom: start to: stop [

	start > stop ifTrue: [ ^ false ].
	(start < stop and: [ (text at: start) == $x or: [ (text at: start) == $X ] ]) ifTrue: [
		^ stop - start <= 6 and: [ (start + 1 to: stop) allSatisfy: [ :index | '0123456789abcdefABCDEF' includes: (text at: index) ] ] ].
	^ stop - start < 7 and: [ (start to: stop) allSatisfy: [ :index | (text at: index) between: $0 and: $9 ] ]
]

{ #category : 'testing' }
HTML5MarkdownDraft >> isReferenceAt: anInteger [
	"Answer whether the text from here on is a character reference, such as &lt; or &#60;."

	| stop |
	stop := anInteger + 1.
	[ stop <= text size and: [ (text at: stop) ~~ $; and: [ stop - anInteger < 34 ] ] ] whileTrue: [ stop := stop + 1 ].
	(stop <= text size and: [ (text at: stop) == $; and: [ stop - anInteger > 1 ] ]) ifFalse: [ ^ false ].
	(text at: anInteger + 1) == $# ifTrue: [ ^ self isNumberFrom: anInteger + 2 to: stop - 1 ].
	HTML5NamedReferences default
		match: text
		from: anInteger + 1
		to: stop
		do: [ :size :characters | ^ anInteger + size = stop ].
	^ false
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> isRuleFrom: start to: stop [
	"Three or more of the same sign, with or without spaces, are a line across the page. The bullet before the text counts too."

	| sign |
	sign := text at: start.
	^ ('-*_' includes: sign) and: [
			  (self is: (String with: sign with: Space) allFrom: start to: stop) and: [
				  startsItem or: [ ((start to: stop) count: [ :index | (text at: index) == sign ]) > 2 ] ] ]
]

{ #category : 'testing' }
HTML5MarkdownDraft >> isSignAt: anInteger [

	^ (anInteger between: 1 and: text size) and: [ ('*_~' includes: (text at: anInteger)) and: [ (masks at: anInteger) > 0 ] ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> isSpaceAt: anInteger to: stop [
	"The end of a line counts too."

	^ anInteger > stop or: [ (text at: anInteger) == Space ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> isTagStart: aCharacter [

	^ (HTML5BaseAddress isASCIILetter: aCharacter) or: [ '/!?' includes: aCharacter ]
]

{ #category : 'testing' }
HTML5MarkdownDraft >> isTextAt: anInteger [

	| origin |
	origin := masks at: anInteger.
	^ origin = 1 or: [ origin = 2 ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> isUnderFirstLine: start to: stop [
	"Under a line of text, some lines make that one a heading, or the head of a table."

	start = 1 ifTrue: [ ^ false ].
	(self is: '= ' allFrom: start to: stop) ifTrue: [ ^ true ].
	^ (self is: '-:| ' allFrom: start to: stop) and: [ (start to: stop) anySatisfy: [ :index | (text at: index) == $- ] ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> kindAt: anInteger [

	^ (anInteger between: 1 and: text size)
		  ifTrue: [ HTML5CharacterKind of: (text at: anInteger) ]
		  ifFalse: [ #space ]
]

{ #category : 'enumerating' }
HTML5MarkdownDraft >> linesDo: aBlock [

	| start stop |
	start := 1.
	[ start <= text size ] whileTrue: [
			stop := text indexOf: LineFeed startingAt: start.
			stop = 0 ifTrue: [ stop := text size + 1 ].
			start < stop ifTrue: [ aBlock value: start value: stop - 1 ].
			start := stop + 1 ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> markBackticks [
	"A backtick starts code when there is another one later."

	| last index |
	last := text size.
	[ (text at: last) == $` ] whileFalse: [ last := last - 1 ].
	[ last > 1 and: [ (text at: last - 1) == $` and: [ (self isTextAt: last) = (self isTextAt: last - 1) ] ] ] whileTrue: [
		last := last - 1 ].
	index := 0.
	[ (index := text indexOf: $` startingAt: index + 1) > 0 ] whileTrue: [
		((self isTextAt: index) and: [ index < last or: [ self isAfterCode: index ] ]) ifTrue: [ self escape: index ] ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> markBracketFrom: start to: stop [
	"[label]: is a definition, and only the first paragraph of an item can start with a box."

	| end |
	start = 1 ifFalse: [ ^ self ].
	end := text indexOf: $] startingAt: start.
	end = 0 ifTrue: [ ^ self ].
	(end < text size and: [ (text at: end + 1) == $: ]) ifTrue: [ ^ self escape: start ].
	(startsItem and: [ isGitHub and: [ end = 3 and: [ (' xX' includes: (text at: 2)) and: [ self isSpaceAt: 4 to: stop ] ] ] ])
		ifTrue: [ self escape: start ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> markBrackets [
	"The brackets of the text make a link when an address follows, or when they could be a label."

	| isOpen |
	isOpen := false.
	text withIndexDo: [ :each :index |
			each == $[ ifTrue: [
					(self isTextAt: index)
						ifTrue: [
								(hasDefinitions or: [ (masks at: index) = 2 ])
									ifTrue: [ self escape: index ]
									ifFalse: [ isOpen := true ] ]
						ifFalse: [ self markExclamationBefore: index ] ].
			(each == $] and: [ self isTextAt: index ]) ifTrue: [
					((masks at: index) = 2 or: [ isOpen and: [ index < text size and: [ (text at: index + 1) == $( ] ] ]) ifTrue: [
						self escape: index ] ] ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> markEndOfHeading [
	"The signs # at the end of a heading are not shown."

	| index |
	index := text size.
	[ index > 0 and: [ (text at: index) == $# ] ] whileTrue: [ index := index - 1 ].
	(index < text size and: [ (index = 0 or: [ (text at: index) == Space ]) and: [ self isTextAt: index + 1 ] ]) ifTrue: [
		self escape: index + 1 ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> markExclamationBefore: anInteger [
	"The link that starts here would be an image."

	((masks at: anInteger) = 0 and: [ anInteger > 1 and: [ (text at: anInteger - 1) == $! and: [ self isTextAt: anInteger - 1 ] ] ])
		ifTrue: [ self escape: anInteger - 1 ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> markFenceFrom: start to: stop [
	"The signs of code or of an emphasis can follow those of the text. They stay as they are."

	| index |
	index := start.
	[ index < stop and: [ (text at: index + 1) == (text at: start) ] ] whileTrue: [ index := index + 1 ].
	index - start > 1 ifFalse: [ ^ self ].
	start to: index do: [ :each | (self isTextAt: each) ifTrue: [ self escape: each ] ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> markHeadingFrom: start to: stop [

	| index |
	index := start.
	[ index <= stop and: [ (text at: index) == $# ] ] whileTrue: [ index := index + 1 ].
	(index - start <= 6 and: [ self isSpaceAt: index to: stop ]) ifTrue: [ self escape: start ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> markLineFrom: start to: stop [
	"Find the signs that mean something at the start of a line only."

	| first |
	(self isTextAt: start) ifFalse: [ ^ self ].
	first := text at: start.
	(first between: $0 and: $9) ifTrue: [ ^ self markNumberFrom: start to: stop ].
	first == $> ifTrue: [ ^ self escape: start ].
	first == $# ifTrue: [ ^ self markHeadingFrom: start to: stop ].
	first == $[ ifTrue: [ ^ self markBracketFrom: start to: stop ].
	(first == $` or: [ first == $~ ]) ifTrue: [ ^ self markFenceFrom: start to: stop ].
	(first == $< and: [ start < stop and: [ self isTagStart: (text at: start + 1) ] ]) ifTrue: [ ^ self escape: start ].
	('-+*_=|:' includes: first) ifFalse: [ ^ self ].
	(self isRuleFrom: start to: stop) ifTrue: [ ^ self markRuleFrom: start to: stop ].
	((self isBullet: start to: stop) or: [ self isUnderFirstLine: start to: stop ]) ifTrue: [ self escape: start ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> markNumberFrom: start to: stop [
	"A line inside a paragraph can start a list only with the number 1, and not with an empty item."

	| index |
	index := start.
	[ index <= stop and: [ (text at: index) between: $0 and: $9 ] ] whileTrue: [ index := index + 1 ].
	(index <= stop and: [ index - start < 10 and: [ (self isTextAt: index) and: [ '.)' includes: (text at: index) ] ] ]) ifFalse: [
		^ self ].
	(self isSpaceAt: index + 1 to: stop) ifFalse: [ ^ self ].
	(start = 1 or: [ index < stop and: [ (text copyFrom: start to: index - 1) asInteger = 1 ] ]) ifTrue: [ self escape: index ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> markRuleFrom: start to: stop [
	"With a backslash before the first sign only, those next to it could end an emphasis."

	| index sign |
	sign := text at: start.
	index := start.
	self escape: start.
	sign == $- ifTrue: [ ^ self ].
	[ index < stop and: [ (text at: index + 1) == sign ] ] whileTrue: [
			index := index + 1.
			(self isTextAt: index) ifTrue: [ self escape: index ] ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> markRunsOf: aCharacter [
	"Signs of the text need a backslash when they could start an emphasis that ends later, or end one that starts earlier, and when they stand next to signs of mine."

	| lastEnd firstStart |
	lastEnd := 0.
	firstStart := text size + 1.
	self runsOf: aCharacter do: [ :start :stop :isStart :isEnd |
			isEnd ifTrue: [ lastEnd := start ].
			isStart ifTrue: [ firstStart := firstStart min: start ] ].
	self runsOf: aCharacter do: [ :start :stop :isStart :isEnd |
			((self isTextAt: start) and: [
					 (lastEnd > start and: [ isStart ]) or: [
						 (firstStart < start and: [ isEnd ]) or: [ self isDelimiter: aCharacter besides: start to: stop ] ] ]) ifTrue: [
				self escapeFrom: start to: stop ] ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> markSigns [
	"Find the signs that mean something anywhere in a line."

	(isGitHub
		 ifTrue: [ '*_~' ]
		 ifFalse: [ '*_' ]) do: [ :sign | (text includes: sign) ifTrue: [ self markRunsOf: sign ] ].
	(text includes: $`) ifTrue: [ self markBackticks ].
	((text includes: $[) or: [ text includes: $] ]) ifTrue: [ self markBrackets ].
	(text includes: $<) ifTrue: [ self markTags ].
	text withIndexDo: [ :each :index |
			(each == $\ and: [ (self isTextAt: index) and: [ self isBackslashAt: index ] ]) ifTrue: [ self escape: index ].
			(each == $& and: [ (self isTextAt: index) and: [ self isReferenceAt: index ] ]) ifTrue: [ self escape: index ] ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> markTags [

	| lastEnd lastAt |
	lastEnd := text lastIndexOf: $>.
	lastAt := text lastIndexOf: $@.
	1 to: lastEnd - 2 do: [ :index |
			((text at: index) == $< and: [
					 (self isTextAt: index) and: [
						 (self isTagStart: (text at: index + 1)) or: [ lastAt > index and: [ (text at: index + 1) ~~ Space ] ] ] ]) ifTrue: [
				self escape: index ] ]
]

{ #category : 'accessing' }
HTML5MarkdownDraft >> position [

	^ stream position
]

{ #category : 'private' }
HTML5MarkdownDraft >> read [

	text := stream contents.
	masks := origins contents
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> referFrom: anInteger to: aBlock [
	"A link has its address at the end of the text. Its label starts after so many characters of the draft, and ends here. The block gets the label and the next character, and answers what comes after the label."

	references add: {
			(anInteger + 1).
			(stream position + 1).
			aBlock }.
	self addMarkup: ']'
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> referenceFor: aCharacter at: anInteger [
	"Answer the reference for a character that would be lost, or nil. Some readers take all spaces of Unicode away from both ends of a paragraph."

	| code |
	code := aCharacter asInteger.
	code < 32 ifTrue: [ ^ (code = 13 or: [ code = 11 or: [ code = 12 ] ]) ifTrue: [ '&#' , code printString , ';' ] ].
	((anInteger = 1 or: [ anInteger = text size ]) and: [ HTML5CharacterKind isBlankCode: code ]) ifFalse: [ ^ nil ].
	^ aCharacter == NoBreakSpace
		  ifTrue: [ '&nbsp;' ]
		  ifFalse: [ '&#' , code printString , ';' ]
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> runsOf: aCharacter do: aBlock [
	"Evaluate the block with the start and the end of each run of this sign, and whether an emphasis can start and end with it. Next to other signs, some readers allow both."

	| start stop |
	start := 1.
	[ (start := text indexOf: aCharacter startingAt: start) > 0 ] whileTrue: [
			| origin |
			origin := masks at: start.
			stop := start.
			[ stop < text size and: [ (text at: stop + 1) == aCharacter and: [ (masks at: stop + 1) = origin ] ] ] whileTrue: [
				stop := stop + 1 ].
			origin = 0 ifFalse: [
					| place |
					place := HTML5DelimiterPlace sign: aCharacter before: (self kindAt: start - 1) after: (self kindAt: stop + 1).
					aBlock
						value: start
						value: stop
						value: (place mayOpen or: [ self isSignAt: stop + 1 ])
						value: (place mayClose or: [ self isSignAt: start - 1 ]) ].
			start := stop + 1 ]
]

{ #category : 'initialization' }
HTML5MarkdownDraft >> startsItem: aBoolean [
	"The text is the first in an item, where [x] is the box of a task."

	startsItem := aBoolean
]

{ #category : 'testing' }
HTML5MarkdownDraft >> startsMarkup [
	"Answer whether a reader takes one of my lines for the start of a block of HTML."

	self read.
	self linesDo: [ :start :stop |
			((text at: start) == $< and: [
					 (masks at: start) = 0 and: [
						 (start > 1 or: [ followsBox not ]) and: [ HTML5MarkupStart is: (text copyFrom: start to: stop) afterText: start > 1 ] ] ])
				ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> writeCharacterAt: anInteger on: aStream [

	| character isEscaped |
	character := text at: anInteger.
	isEscaped := (escapes at: anInteger) = 1.
	(isEscaped or: [ isCell and: [ character == $| ] ]) ifTrue: [
			aStream
				nextPut: $\;
				nextPut: character.
			^ self ].
	(self isTextAt: anInteger) ifTrue: [
		(self referenceFor: character at: anInteger) ifNotNil: [ :reference | ^ aStream nextPutAll: reference ] ].
	aStream nextPut: character
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> writeOn: aStream [

	| index |
	index := 1.
	references do: [ :each |
			| label stop |
			self writeOn: aStream from: index to: each first - 1.
			stop := each second.
			label := String streamContents: [ :output | self writeOn: output from: each first to: stop - 1 ].
			aStream
				nextPutAll: label;
				nextPut: $];
				nextPutAll: (each third value: label value: (stop < text size ifTrue: [ text at: stop + 1 ])).
			index := stop + 1 ].
	self writeOn: aStream from: index to: text size
]

{ #category : 'escaping' }
HTML5MarkdownDraft >> writeOn: aStream from: start to: stop [

	start to: stop do: [ :index | self writeCharacterAt: index on: aStream ]
]
