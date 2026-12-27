"
I collect what stands in one paragraph, heading or cell, as `HTML5InlineToken`s. I make the white space that of the screen: one space for any white space, and none at the edges of a line, also where the space is in one element and the word in the next.

A space, and the start of an element, wait in me until something visible comes. So a space goes out of an element at whose edge it is, and an element with nothing in it is not there:

```smalltalk
| run span |
run := HTML5InlineRun new.
span := HTML5InlineSpan kind: #emphasis element: (HTML5Element named: 'em').
run addText: 'a'.
run start: span.
run addText: '  b '.
run end: span.
run addText: 'c'.
run tokens collect: [ :each | each text ]. ""an OrderedCollection('a ' '' 'b' '' ' c')""
```
"
Class {
	#name : 'HTML5InlineRun',
	#superclass : 'Object',
	#instVars : [
		'tokens',
		'pendingStarts',
		'openStarts',
		'hasSpace',
		'hasBreak',
		'isLineOpen'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Markdown-Inlines',
	#package : 'HTML5-Markdown',
	#tag : 'Inlines'
}

{ #category : 'adding' }
HTML5InlineRun >> addBreak [
	"No emphasis can start with a line break, so the break goes before it."

	self endLine.
	self flushStartsForSpace.
	tokens add: HTML5InlineBreak new
]

{ #category : 'adding' }
HTML5InlineRun >> addCode: aString [

	self addToken: (HTML5InlineCode new
			 text: aString;
			 yourself)
]

{ #category : 'adding' }
HTML5InlineRun >> addRaw: aString [

	aString ifNotEmpty: [
			self addToken: (HTML5InlineRaw new
					 contents: aString;
					 yourself) ]
]

{ #category : 'adding' }
HTML5InlineRun >> addText: aString [
	"Add the words of the text, with one space for any white space between them."

	| start |
	1 to: aString size do: [ :index |
			(self isSpace: (aString at: index))
				ifFalse: [ start ifNil: [ start := index ] ]
				ifTrue: [
						(start isNotNil and: [ self isSingleSpaceAt: index in: aString ]) ifFalse: [
								start ifNotNil: [ self addWords: aString from: start to: index - 1 ].
								start := nil.
								self requestSpace ] ] ].
	start ifNotNil: [ self addWords: aString from: start to: aString size ]
]

{ #category : 'adding' }
HTML5InlineRun >> addToken: aToken [

	self flushSpace.
	self flushStarts.
	tokens add: aToken.
	isLineOpen := true
]

{ #category : 'private' }
HTML5InlineRun >> addWords: aString from: start to: stop [
	"The first character is not white space of HTML, but it can be a no-break space. That one goes before the emphasis that starts here."

	| first |
	self flushSpace.
	first := start.
	(pendingStarts isNotEmpty and: [ pendingStarts last span isDelimited ]) ifTrue: [
			[ first <= stop and: [ (HTML5CharacterKind of: (aString at: first)) == #space ] ] whileTrue: [ first := first + 1 ].
			first > start ifTrue: [
					self flushStartsForSpace.
					self append: aString from: start to: first - 1 ] ].
	first > stop ifTrue: [ ^ self ].
	self flushStarts.
	self append: aString from: first to: stop
]

{ #category : 'private' }
HTML5InlineRun >> append: aString from: start to: stop [

	(tokens isEmpty or: [ tokens last isText not ]) ifTrue: [ tokens add: HTML5InlineText new ].
	tokens last append: aString from: start to: stop.
	isLineOpen := true
]

{ #category : 'private' }
HTML5InlineRun >> dropBreaksAtEnd [
	"A browser shows no line for a break at the end of a block."

	[ tokens isNotEmpty and: [ tokens last isBreak ] ] whileTrue: [ tokens removeLast ]
]

{ #category : 'changing' }
HTML5InlineRun >> dropBreaksAtStart [
	"An empty line at the start of a block says nothing in Markdown."

	[ tokens isNotEmpty and: [ tokens first isBreak ] ] whileTrue: [ tokens removeFirst ]
]

{ #category : 'adding' }
HTML5InlineRun >> end: aSpan [
	"The spans end in the opposite order of their starts. The space at the end of an emphasis goes after it."

	| start blank |
	pendingStarts ifNotEmpty: [
			aSpan staysEmpty ifFalse: [
					pendingStarts removeLast.
					^ self ].
			self flushSpace.
			self flushStarts.
			isLineOpen := true ].
	start := openStarts removeLast.
	blank := aSpan isDelimited
		         ifTrue: [ self takeBlankEnd ]
		         ifFalse: [ #(  ) ].
	tokens add: (HTML5SpanEnd new
			 start: start;
			 yourself).
	blank do: [ :each |
			each isBreak
				ifTrue: [ tokens add: each ]
				ifFalse: [
						| wasOpen |
						wasOpen := isLineOpen.
						self append: each text from: 1 to: each text size.
						isLineOpen := wasOpen ] ]
]

{ #category : 'private' }
HTML5InlineRun >> endLine [

	hasSpace := false.
	hasBreak := false.
	isLineOpen := false
]

{ #category : 'adding' }
HTML5InlineRun >> finishWith: aCollection [
	"No more comes. The argument has the spans that are still open, in the order of their starts."

	aCollection reverseDo: [ :each | self end: each ].
	self endLine.
	self dropBreaksAtEnd
]

{ #category : 'private' }
HTML5InlineRun >> flushFirstStart [

	| start |
	start := pendingStarts removeFirst.
	start span isWritten: true.
	tokens add: start.
	openStarts add: start
]

{ #category : 'private' }
HTML5InlineRun >> flushSpace [

	hasBreak ifTrue: [
			tokens add: HTML5InlineBreak new.
			hasBreak := false.
			hasSpace := false ].
	hasSpace ifTrue: [
			self append: ' ' from: 1 to: 1.
			hasSpace := false ]
]

{ #category : 'private' }
HTML5InlineRun >> flushStarts [

	[ pendingStarts isEmpty ] whileFalse: [ self flushFirstStart ]
]

{ #category : 'private' }
HTML5InlineRun >> flushStartsForSpace [
	"Leave those waiting that must not start with a space."

	| count |
	count := pendingStarts size.
	[ count > 0 and: [ (pendingStarts at: count) span isDelimited ] ] whileTrue: [ count := count - 1 ].
	count timesRepeat: [ self flushFirstStart ]
]

{ #category : 'testing' }
HTML5InlineRun >> hasBreaks [

	^ tokens anySatisfy: [ :each | each isBreak ]
]

{ #category : 'initialization' }
HTML5InlineRun >> initialize [

	super initialize.
	tokens := OrderedCollection new.
	pendingStarts := OrderedCollection new.
	openStarts := OrderedCollection new.
	self endLine
]

{ #category : 'testing' }
HTML5InlineRun >> isEmpty [

	^ tokens isEmpty
]

{ #category : 'testing' }
HTML5InlineRun >> isInvisible [
	"Answer whether I have nothing but spaces and breaks."

	^ tokens allSatisfy: [ :each | each isInvisible ]
]

{ #category : 'private' }
HTML5InlineRun >> isSingleSpaceAt: anInteger in: aString [
	"Answer whether this is a space with something else on both sides, so that it can stay where it is."

	^ (aString at: anInteger) == Space and: [ anInteger < aString size and: [ (self isSpace: (aString at: anInteger + 1)) not ] ]
]

{ #category : 'private' }
HTML5InlineRun >> isSpace: aCharacter [

	^ aCharacter == Space or: [
		  aCharacter == LineFeed or: [ aCharacter == Tab or: [ aCharacter == CarriageReturn or: [ aCharacter == FormFeed ] ] ] ]
]

{ #category : 'adding' }
HTML5InlineRun >> requestBreak [
	"Two blocks meet here. The line ends, if there is one and if another one comes."

	(tokens isEmpty or: [ tokens last isBreak ]) ifTrue: [ ^ hasSpace := false ].
	self endLine.
	hasBreak := true
]

{ #category : 'adding' }
HTML5InlineRun >> requestSpace [

	isLineOpen ifTrue: [ hasSpace := true ]
]

{ #category : 'adding' }
HTML5InlineRun >> start: aSpan [

	pendingStarts add: (HTML5SpanStart new
			 span: aSpan;
			 yourself)
]

{ #category : 'private' }
HTML5InlineRun >> takeBlankEnd [
	"Take the spaces and breaks at the end away, and answer them as tokens in their order."

	| taken |
	taken := OrderedCollection new.
	[
		| blank |
		tokens last isBreak
			ifTrue: [ taken addFirst: tokens removeLast ]
			ifFalse: [
					tokens last isText ifFalse: [ ^ taken ].
					blank := tokens last takeBlankEnd.
					blank ifEmpty: [ ^ taken ].
					taken addFirst: (HTML5InlineText new
							 append: blank from: 1 to: blank size;
							 yourself).
					tokens last text ifNotEmpty: [ ^ taken ].
					tokens removeLast ] ] repeat
]

{ #category : 'accessing' }
HTML5InlineRun >> tokens [

	^ tokens
]
