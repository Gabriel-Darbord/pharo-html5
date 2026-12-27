"
I write the tokens of a run as Markdown.

First I choose how each emphasis is written. Its signs work only next to certain characters, and two emphases next to each other cannot have the same signs. When neither `*` nor `_` works, the emphasis becomes HTML, or nothing if the writer keeps no HTML.

```smalltalk
| page |
page := HTML5Parser parse: '<p><b><i>both</i></b> <b>un</b>known <b>un.</b>known'.
page markdown. ""'**_both_** **un**known <b>un.</b>known'""
```

Then I write a draft, and `HTML5MarkdownDraft` finds the characters that need a backslash.
"
Class {
	#name : 'HTML5MarkdownSpeller',
	#superclass : 'Object',
	#instVars : [
		'writer',
		'definitions',
		'draft',
		'tokens',
		'index',
		'context',
		'openMarks',
		'outerMarks',
		'markup',
		'linkStart'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Markdown-Spelling',
	#package : 'HTML5-Markdown',
	#tag : 'Spelling'
}

{ #category : 'instance creation' }
HTML5MarkdownSpeller class >> for: aWriter [

	^ self new
		  writer: aWriter;
		  yourself
]

{ #category : 'spelling' }
HTML5MarkdownSpeller >> addMarkup: aString [

	draft addMarkup: aString
]

{ #category : 'spelling' }
HTML5MarkdownSpeller >> addTag: aString [
	"In a cell the sign | needs an escape, and in a tag not every reader takes the backslash away."

	self addMarkup: ((context == #cell and: [ (aString includes: $|) and: [ (aString beginsWith: '<!') not ] ])
			 ifTrue: [ aString copyReplaceAll: '|' with: '&#124;' ]
			 ifFalse: [ aString ])
]

{ #category : 'spelling' }
HTML5MarkdownSpeller >> addText: aString [

	linkStart ifNil: [ draft addText: aString ] ifNotNil: [ draft addLinkText: aString ]
]

{ #category : 'accessing' }
HTML5MarkdownSpeller >> cellOf: aRun [

	self draft: aRun in: #cell.
	draft isCell: true.
	^ draft contents
]

{ #category : 'choosing marks' }
HTML5MarkdownSpeller >> chooseFormOf: aCode after: aTokenOrNil [
	"Code has no escapes. Two pieces with backticks next to each other would be one."

	| isPossible |
	isPossible := (aCode text isEmpty or: [
			               (aTokenOrNil isNotNil and: [ aTokenOrNil isCode and: [ aTokenOrNil form == #mark ] ]) or: [
				               context == #cell and: [ aCode text includesSubstring: '\|' ] ] ]) not.
	aCode form: (isPossible
			 ifTrue: [ #mark ]
			 ifFalse: [
					 writer keepsMarkup
						 ifTrue: [ #html ]
						 ifFalse: [ #nothing ] ])
]

{ #category : 'choosing marks' }
HTML5MarkdownSpeller >> chooseMarkFor: aStart [

	| mark |
	aStart form == #nothing ifTrue: [ ^ self ].
	mark := (writer marksFor: aStart span kind) detect: [ :each | self isUsable: each for: aStart ] ifNone: [ nil ].
	aStart mark: mark.
	mark ifNotNil: [ ^ aStart form: #mark ].
	writer keepsMarkup ifTrue: [ ^ aStart form: #html ].
	aStart form: #nothing.
	writer lose: aStart span element
]

{ #category : 'choosing marks' }
HTML5MarkdownSpeller >> chooseMarks [
	"The marks are chosen from the left to the right. An emphasis without any, and a code without any, change what is next to their neighbours, so all is looked at once more then."

	| count changed |
	count := nil.
	changed := { 0. 0 }.
	[ count = changed ] whileFalse: [
			count := changed.
			self chooseMarksOnce.
			changed := {
				           (tokens count: [ :each | each isSpanStart and: [ each isDropped ] ]).
				           (tokens count: [ :each | each isCode and: [ each form == #nothing ] ]) } ]
]

{ #category : 'choosing marks' }
HTML5MarkdownSpeller >> chooseMarksOnce [

	| previous |
	openMarks := Bag new.
	outerMarks := OrderedCollection new.
	tokens do: [ :each |
			each isCode ifTrue: [ self chooseFormOf: each after: previous ].
			each isSpanStart ifTrue: [ self enter: each ].
			each isSpanEnd ifTrue: [ self leave: each start ].
			each isDropped ifFalse: [ previous := each ] ]
]

{ #category : 'accessing' }
HTML5MarkdownSpeller >> definitions [

	^ definitions
]

{ #category : 'private' }
HTML5MarkdownSpeller >> destinationOf: aString [

	| address |
	address := aString reject: [ :each | each == LineFeed or: [ each == CarriageReturn or: [ each == Tab ] ] ].
	address ifEmpty: [ ^ '' ].
	((address anySatisfy: [ :each | each asInteger <= 32 or: [ each asInteger = 127 ] ]) or: [ address first == $< ]) ifTrue: [
		^ '<' , (self escape: address for: '<>') , '>' ].
	^ self escape: address for: ((self hasPairs: address)
			   ifTrue: [ '' ]
			   ifFalse: [ '()' ])
]

{ #category : 'private' }
HTML5MarkdownSpeller >> draft: aRun in: aSymbol [

	context := aSymbol.
	tokens := aRun tokens.
	self placeSpans.
	self chooseMarks.
	draft := self draftClass new.
	draft
		isGitHub: writer isGitHub;
		hasDefinitions: definitions isInline not.
	linkStart := nil.
	index := 1.
	[ index <= tokens size ] whileTrue: [
			(tokens at: index) spellWith: self.
			index := index + 1 ]
]

{ #category : 'private' }
HTML5MarkdownSpeller >> draftClass [

	^ HTML5MarkdownDraft
]

{ #category : 'spelling' }
HTML5MarkdownSpeller >> endLink: aLink [

	| target |
	target := self targetOf: aLink.
	definitions isInline
		ifTrue: [ draft addMarkup: '](' , target , ')' ]
		ifFalse: [
				target ifEmpty: [ target := '<>' ].
				draft referFrom: linkStart to: [ :label :next | definitions referenceFor: label target: target before: next ] ].
	linkStart := nil
]

{ #category : 'private' }
HTML5MarkdownSpeller >> endsWithSign: aTokenOrNil [

	aTokenOrNil ifNil: [ ^ false ].
	^ aTokenOrNil mark isNotNil or: [ aTokenOrNil isText and: [ '*_~' includes: aTokenOrNil text last ] ]
]

{ #category : 'choosing marks' }
HTML5MarkdownSpeller >> enter: aStart [
	"Signs in the text of a link have nothing to do with those outside."

	aStart span isLink ifTrue: [
			outerMarks addLast: openMarks.
			^ openMarks := Bag new ].
	aStart span isDelimited ifFalse: [ ^ aStart form: #html ].
	self chooseMarkFor: aStart.
	aStart form == #mark ifTrue: [ openMarks add: aStart mark ]
]

{ #category : 'private' }
HTML5MarkdownSpeller >> escape: aString for: signs [
	"Put a backslash before these signs, and where the string has a backslash or a reference that means something."

	| inner |
	(aString anySatisfy: [ :each | each == $\ or: [ each == $& or: [ signs includes: each ] ] ]) ifFalse: [ ^ aString ].
	inner := HTML5MarkdownDraft new addMarkup: aString.
	^ inner contentsEscaping: signs
]

{ #category : 'private' }
HTML5MarkdownSpeller >> fenceSizeFor: aString [
	"Answer the smallest number of backticks that are nowhere in a row in the string."

	| sizes size |
	(aString includes: $`) ifFalse: [ ^ 1 ].
	sizes := Set new.
	size := 0.
	aString do: [ :each |
			each == $`
				ifTrue: [ size := size + 1 ]
				ifFalse: [
						sizes add: size.
						size := 0 ] ].
	sizes add: size.
	size := 1.
	[ sizes includes: size ] whileTrue: [ size := size + 1 ].
	^ size
]

{ #category : 'private' }
HTML5MarkdownSpeller >> firstKindAt: anInteger [

	anInteger = 0 ifTrue: [ ^ #space ].
	^ (self isWrittenBreakAt: anInteger)
		  ifTrue: [ #punctuation ]
		  ifFalse: [ (tokens at: anInteger) firstKind ]
]

{ #category : 'testing' }
HTML5MarkdownSpeller >> hasPairs: anAddress [
	"Answer whether each parenthesis has its other one. Some readers take 32 open ones at most."

	| depth |
	depth := 0.
	anAddress do: [ :each |
			each == $( ifTrue: [ depth := depth + 1 ].
			each == $) ifTrue: [ depth := depth - 1 ].
			(depth between: 0 and: 30) ifFalse: [ ^ false ] ].
	^ depth = 0
]

{ #category : 'private' }
HTML5MarkdownSpeller >> is: aCharacter in: aToken [
	"Answer whether the token is written with this sign of emphasis."

	^ aToken mark isNotNil and: [ aToken mark first == aCharacter ]
]

{ #category : 'testing' }
HTML5MarkdownSpeller >> isAutomatic: aStart [
	"Answer whether the text of the link is its address, so that <address> says all."

	| text address |
	(aStart endIndex = (aStart index + 2) and: [ aStart span title isNil and: [ (tokens at: aStart index + 1) isText ] ]) ifFalse: [
		^ false ].
	text := (tokens at: aStart index + 1) text.
	address := aStart span address.
	(text anySatisfy: [ :each | each asInteger <= 32 or: [ '<>|\`' includes: each ] ]) ifTrue: [ ^ false ].
	text = address ifTrue: [ ^ (HTML5BaseAddress schemeSizeOf: address) between: 3 and: 33 ].
	^ address = ('mailto:' , text) and: [ self isMailbox: text ]
]

{ #category : 'testing' }
HTML5MarkdownSpeller >> isMailbox: aString [

	| parts |
	parts := aString splitOn: $@.
	^ parts size = 2 and: [
			  parts first isNotEmpty and: [
					  (parts first allSatisfy: [ :each | self isPlain: each or: '.!#$%&''*+/=?^_{|}~-' ]) and: [
							  (parts second splitOn: $.) allSatisfy: [ :name |
									  (name size between: 1 and: 63) and: [
										  name first ~~ $- and: [ name last ~~ $- and: [ name allSatisfy: [ :each | self isPlain: each or: '-' ] ] ] ] ] ] ] ]
]

{ #category : 'testing' }
HTML5MarkdownSpeller >> isPlain: aCharacter or: aString [

	^ (HTML5BaseAddress isASCIILetter: aCharacter) or: [ (aCharacter between: $0 and: $9) or: [ aString includes: aCharacter ] ]
]

{ #category : 'choosing marks' }
HTML5MarkdownSpeller >> isUsable: aString for: aStart [
	"Answer whether every reader sees the start and the end of the emphasis. Next to other signs, some readers let any sign be an end too."

	| sign previous inner last next opening closing before after |
	sign := aString first.
	before := self placeBefore: aStart index.
	inner := self placeAfter: aStart index.
	last := self placeBefore: aStart endIndex.
	after := self placeAfter: aStart endIndex.
	(tokens at: inner) isSpanEnd ifTrue: [ ^ false ].
	previous := self tokenAt: before.
	next := self tokenAt: after.
	(previous isNotNil and: [ self is: sign in: previous ]) ifTrue: [ ^ false ].
	(next isNotNil and: [ next isSpanEnd and: [ self is: sign in: next ] ]) ifTrue: [ ^ false ].
	opening := HTML5DelimiterPlace sign: sign before: (self lastKindAt: before) after: (self firstKindAt: inner).
	closing := HTML5DelimiterPlace sign: sign before: (self lastKindAt: last) after: (self firstKindAt: after).
	(opening surelyOpens and: [ closing surelyCloses ]) ifFalse: [ ^ false ].
	(openMarks includes: aString) ifFalse: [ ^ true ].
	^ (opening mayClose or: [ self endsWithSign: previous ]) not
]

{ #category : 'private' }
HTML5MarkdownSpeller >> isWrittenBreakAt: anInteger [
	"Answer whether this is a line break that is written as an element. Between a line break and HTML there can be no new line, as that line would start a block of HTML."

	| next |
	((tokens at: anInteger) isBreak and: [ writer keepsMarkup ]) ifFalse: [ ^ false ].
	context == #text ifFalse: [ ^ true ].
	next := self tokenAt: (self placeAfter: anInteger).
	^ next isNotNil and: [ next startsMarkup ]
]

{ #category : 'private' }
HTML5MarkdownSpeller >> lastKindAt: anInteger [

	anInteger = 0 ifTrue: [ ^ #space ].
	^ (self isWrittenBreakAt: anInteger)
		  ifTrue: [ #punctuation ]
		  ifFalse: [ (tokens at: anInteger) lastKind ]
]

{ #category : 'choosing marks' }
HTML5MarkdownSpeller >> leave: aStart [

	aStart span isLink ifTrue: [ ^ openMarks := outerMarks removeLast ].
	aStart form == #mark ifTrue: [ openMarks remove: aStart mark ]
]

{ #category : 'private' }
HTML5MarkdownSpeller >> lineBreakAt: anInteger [
	"Two spaces in a line of their own would be an empty line, and after a tag they would make it a block of HTML."

	| previous |
	writer lineBreakStyle == #backslash ifTrue: [ ^ String with: $\ with: LineFeed ].
	previous := self tokenAt: (self placeBefore: anInteger).
	^ (previous isNotNil and: [ previous isText or: [ previous isSpanEnd ] ])
		  ifTrue: [ String with: Space with: Space with: LineFeed ]
		  ifFalse: [ String with: $\ with: LineFeed ]
]

{ #category : 'accessing' }
HTML5MarkdownSpeller >> lineOf: aRun [
	"Answer the Markdown of a heading of one line."

	self draft: aRun in: #line.
	draft isLine: true.
	^ draft contents
]

{ #category : 'private' }
HTML5MarkdownSpeller >> placeAfter: anInteger [
	"Answer the place of the token that is written after this place, or 0."

	| place |
	place := anInteger + 1.
	[ place <= tokens size and: [ (tokens at: place) isDropped ] ] whileTrue: [ place := place + 1 ].
	^ place > tokens size
		  ifTrue: [ 0 ]
		  ifFalse: [ place ]
]

{ #category : 'private' }
HTML5MarkdownSpeller >> placeBefore: anInteger [
	"Answer the place of the token that is written before this place, or 0."

	| place |
	place := anInteger - 1.
	[ place > 0 and: [ (tokens at: place) isDropped ] ] whileTrue: [ place := place - 1 ].
	^ place
]

{ #category : 'choosing marks' }
HTML5MarkdownSpeller >> placeSpans [

	tokens withIndexDo: [ :each :place |
			each isSpanStart ifTrue: [ each index: place ].
			each isSpanEnd ifTrue: [ each start endIndex: place ] ]
]

{ #category : 'spelling' }
HTML5MarkdownSpeller >> spellBreak [

	(self isWrittenBreakAt: index) ifTrue: [ ^ self addMarkup: '<br>' ].
	self addMarkup: (context == #text
			 ifTrue: [ self lineBreakAt: index ]
			 ifFalse: [ ' ' ])
]

{ #category : 'spelling' }
HTML5MarkdownSpeller >> spellCode: aCode [
	"The backticks around the code are more than any in it."

	| text fence isPadded |
	text := aCode text.
	aCode form == #nothing ifTrue: [ ^ self addText: text ].
	aCode form == #html ifTrue: [
			self addMarkup: '<code>'.
			self addText: text.
			^ self addMarkup: '</code>' ].
	fence := String new: (self fenceSizeFor: text) withAll: $`.
	isPadded := text first == $` or: [
		            text last == $` or: [
			            text first == Space and: [ text last == Space and: [ text anySatisfy: [ :each | each ~~ Space ] ] ] ] ].
	self
		addMarkup: fence;
		addMarkup: (isPadded
				 ifTrue: [ ' ' , text , ' ' ]
				 ifFalse: [ text ]);
		addMarkup: fence
]

{ #category : 'spelling' }
HTML5MarkdownSpeller >> spellEnd: aStart [

	aStart span isLink ifTrue: [ ^ self endLink: aStart span ].
	aStart form == #nothing ifTrue: [ ^ self ].
	aStart form == #html ifTrue: [ ^ self addMarkup: '</' , aStart span element name , '>' ].
	draft addDelimiter: aStart mark
]

{ #category : 'spelling' }
HTML5MarkdownSpeller >> spellImage: anImage [

	self addMarkup: '!['.
	draft addLinkText: anImage alternative.
	self addMarkup: '](' , (self targetOf: anImage) , ')'
]

{ #category : 'spelling' }
HTML5MarkdownSpeller >> spellRaw: aString [

	self addTag: aString
]

{ #category : 'spelling' }
HTML5MarkdownSpeller >> spellStart: aStart [

	aStart span isLink ifTrue: [ ^ self startLink: aStart ].
	aStart form == #nothing ifTrue: [ ^ self ].
	aStart form == #html ifTrue: [ ^ self addTag: (markup startTagOf: aStart span element) ].
	draft addDelimiter: aStart mark
]

{ #category : 'spelling' }
HTML5MarkdownSpeller >> spellText: aText [

	self addText: aText text
]

{ #category : 'spelling' }
HTML5MarkdownSpeller >> startLink: aStart [

	(self isAutomatic: aStart) ifTrue: [
			self addMarkup: '<' , (tokens at: index + 1) text , '>'.
			^ index := aStart endIndex ].
	self addMarkup: '['.
	linkStart := draft position
]

{ #category : 'private' }
HTML5MarkdownSpeller >> targetOf: aLinkOrImage [
	"Answer the address and the title as they stand in the parentheses."

	| address title |
	address := self destinationOf: aLinkOrImage address.
	title := aLinkOrImage title ifNil: [ ^ address ].
	address ifEmpty: [ address := '<>' ].
	^ address , ' "' , (self escape: title for: '"') , '"'
]

{ #category : 'accessing' }
HTML5MarkdownSpeller >> textOf: aRun [
	"Answer the Markdown of a paragraph, or nil when it would start a block of HTML."

	^ self textOf: aRun startsItem: false followsBox: false
]

{ #category : 'accessing' }
HTML5MarkdownSpeller >> textOf: aRun startsItem: aBoolean followsBox: anotherBoolean [

	self draft: aRun in: #text.
	draft
		startsItem: (aBoolean and: [ anotherBoolean not ]);
		followsBox: anotherBoolean.
	(writer keepsMarkup and: [ draft startsMarkup ]) ifTrue: [ ^ nil ].
	^ draft contents
]

{ #category : 'private' }
HTML5MarkdownSpeller >> tokenAt: anInteger [

	^ anInteger = 0 ifFalse: [ tokens at: anInteger ]
]

{ #category : 'initialization' }
HTML5MarkdownSpeller >> writer: aWriter [

	writer := aWriter.
	definitions := HTML5LinkDefinitions style: aWriter linkStyle.
	markup := HTML5MarkupWriter for: aWriter
]
