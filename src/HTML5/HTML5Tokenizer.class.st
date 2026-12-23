"
I am the tokenizer of the HTML Standard, section 13.2.5: I read a string and send its tokens to a sink, which is the tree construction, an HTML5TreeBuilder. I am a state machine. Each state of the standard is a method with its name, and `state` is the selector of the current one.

I differ from the text of the standard in one way that nobody can see: where a state reads one character and stays, I read as many as I can, and send them as one piece of the input. The temporary buffer of the standard is always a part of the input, so I keep its start only.

`position` is the index of the next character. `next` goes one further at the end of the input too, and answers nil there, so that `reconsumeIn:` is always one step back.

My sink understands:

- `startTag: anHTML5Tag`, `endTag: anHTML5Tag`
- `doctype: anHTML5DoctypeToken`
- `comment: aString`, `processingInstruction: aTarget data: aString`
- `charactersIn: aString from: start to: stop`, with no U+0000 among them
- `nullCharacter`, `endOfFile`
- `isInForeignContent`, which says whether a CDATA section can start here

While it takes a tag, the sink can send me `switchTo:` with another state, such as `#rcdataState` after `<title>`.
"
Class {
	#name : 'HTML5Tokenizer',
	#superclass : 'Object',
	#instVars : [
		'input',
		'size',
		'position',
		'sink',
		'errors',
		'state',
		'returnState',
		'tokenStart',
		'nameStart',
		'tag',
		'isEndTag',
		'lastStartTagName',
		'attribute',
		'buffer',
		'doctype',
		'referenceStart',
		'referenceCode',
		'target'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Tokenizer',
	#package : 'HTML5',
	#tag : 'Tokenizer'
}

{ #category : 'instance creation' }
HTML5Tokenizer class >> on: aString sink: aSink [

	^ self new input: aString sink: aSink
]

{ #category : 'character reference states' }
HTML5Tokenizer >> addReferenceDigit: aDigit base: aBase [
	"All numbers above U+10FFFF are the same error, so they need not grow."

	referenceCode := referenceCode * aBase + aDigit min: 16r110000
]

{ #category : 'attribute states' }
HTML5Tokenizer >> afterAttributeNameState [
	"13.2.5.34 After attribute name state"

	| character |
	self skipWhitespace.
	character := self next.
	character == $> ifTrue: [ ^ self emitTag ].
	character == $/ ifTrue: [ ^ state := #selfClosingStartTagState ].
	character == $= ifTrue: [ ^ state := #beforeAttributeValueState ].
	character ifNil: [ ^ self emitEndOfFileAfter: #'eof-in-tag' ].
	nameStart := position - 1.
	self reconsumeIn: #attributeNameState
]

{ #category : 'attribute states' }
HTML5Tokenizer >> afterAttributeValueQuotedState [
	"13.2.5.39 After attribute value (quoted) state"

	| character |
	character := self next.
	character == $> ifTrue: [ ^ self emitTag ].
	character ifNil: [ ^ self emitEndOfFileAfter: #'eof-in-tag' ].
	character == $/ ifTrue: [ ^ state := #selfClosingStartTagState ].
	(self isWhitespace: character) ifTrue: [ ^ state := #beforeAttributeNameState ].
	self error: #'missing-whitespace-between-attributes'.
	self reconsumeIn: #beforeAttributeNameState
]

{ #category : 'doctype states' }
HTML5Tokenizer >> afterDoctypeNameState [
	"13.2.5.56 After DOCTYPE name state"

	| character |
	self skipWhitespace.
	character := self peek.
	(self looksAt: 'public') ifTrue: [
			position := position + 6.
			^ state := #afterDoctypePublicKeywordState ].
	(self looksAt: 'system') ifTrue: [
			position := position + 6.
			^ state := #afterDoctypeSystemKeywordState ].
	self next.
	character ifNil: [ ^ self emitDoctypeAtEndOfFile ].
	character == $> ifTrue: [ ^ self emitDoctype ].
	self startBogusDoctypeAfter: #'invalid-character-sequence-after-doctype-name'
]

{ #category : 'doctype states' }
HTML5Tokenizer >> afterDoctypePublicIdentifierState [
	"13.2.5.61 After DOCTYPE public identifier state"

	| character |
	character := self next.
	(character isNotNil and: [ self isWhitespace: character ]) ifTrue: [ ^ state := #betweenDoctypePublicAndSystemIdentifiersState ].
	character == $> ifTrue: [ ^ self emitDoctype ].
	(self isQuote: character) ifTrue: [ self error: #'missing-whitespace-between-doctype-public-and-system-identifiers' ].
	self startSystemIdentifierWith: character
]

{ #category : 'doctype states' }
HTML5Tokenizer >> afterDoctypePublicKeywordState [
	"13.2.5.57 After DOCTYPE public keyword state"

	| character |
	character := self next.
	character ifNil: [ ^ self emitDoctypeAtEndOfFile ].
	(self isWhitespace: character) ifTrue: [ ^ state := #beforeDoctypePublicIdentifierState ].
	(self isQuote: character) ifTrue: [ self error: #'missing-whitespace-after-doctype-public-keyword' ].
	self startPublicIdentifierWith: character
]

{ #category : 'doctype states' }
HTML5Tokenizer >> afterDoctypeSystemIdentifierState [
	"13.2.5.67 After DOCTYPE system identifier state"

	| character |
	self skipWhitespace.
	character := self next.
	character ifNil: [ ^ self emitDoctypeAtEndOfFile ].
	character == $> ifTrue: [ ^ self emitDoctype ].
	self error: #'unexpected-character-after-doctype-system-identifier'.
	self reconsumeIn: #bogusDoctypeState
]

{ #category : 'doctype states' }
HTML5Tokenizer >> afterDoctypeSystemKeywordState [
	"13.2.5.63 After DOCTYPE system keyword state"

	| character |
	character := self next.
	character ifNil: [ ^ self emitDoctypeAtEndOfFile ].
	(self isWhitespace: character) ifTrue: [ ^ state := #beforeDoctypeSystemIdentifierState ].
	(self isQuote: character) ifTrue: [ self error: #'missing-whitespace-after-doctype-system-keyword' ].
	self startSystemIdentifierWith: character
]

{ #category : 'processing instruction states' }
HTML5Tokenizer >> afterProcessingInstructionTargetState [
	"13.2.5.74 After processing instruction target state"

	self skipWhitespace.
	buffer reset.
	state := #processingInstructionDataState
]

{ #category : 'script states' }
HTML5Tokenizer >> afterScriptName: aState otherwise: anotherState [
	"The temporary buffer of the standard is the letters from nameStart on."

	| character |
	[ self isLetter: (character := self next) ] whileTrue.
	(character isNotNil and: [ character == $> or: [ character == $/ or: [ self isWhitespace: character ] ] ]) ifFalse: [
			self emitFrom: nameStart to: position - 2.
			^ self reconsumeIn: anotherState ].
	state := (self nameTo: position - 2) = #script
		         ifTrue: [ aState ]
		         ifFalse: [ anotherState ].
	self emitFrom: nameStart to: position - 1
]

{ #category : 'character reference states' }
HTML5Tokenizer >> ambiguousAmpersandState [
	"13.2.5.79 Ambiguous ampersand state"

	| character |
	referenceStart := position.
	[ self isAlphanumeric: (character := self next) ] whileTrue.
	self flushReferenceTo: position - 2.
	character == $; ifTrue: [ self error: #'unknown-named-character-reference' ].
	self reconsumeIn: returnState
]

{ #category : 'attribute states' }
HTML5Tokenizer >> attributeNameState [
	"13.2.5.33 Attribute name state"

	| character |
	[
		character := self next.
		character isNil or: [ character == $= or: [ character == $> or: [ character == $/ or: [ self isWhitespace: character ] ] ] ] ]
		whileFalse: [ self checkAttributeNameCharacter: character ].
	self finishAttributeName.
	character == $=
		ifTrue: [ state := #beforeAttributeValueState ]
		ifFalse: [ self reconsumeIn: #afterAttributeNameState ]
]

{ #category : 'attribute states' }
HTML5Tokenizer >> attributeValueDoubleQuotedState [
	"13.2.5.36 Attribute value (double-quoted) state"

	self attributeValueStateUntil: $" named: #attributeValueDoubleQuotedState
]

{ #category : 'attribute states' }
HTML5Tokenizer >> attributeValueSingleQuotedState [
	"13.2.5.37 Attribute value (single-quoted) state"

	self attributeValueStateUntil: $' named: #attributeValueSingleQuotedState
]

{ #category : 'attribute states' }
HTML5Tokenizer >> attributeValueStateUntil: aQuote named: aState [

	| character |
	character := self bufferUntil: aQuote or: $&.
	character == aQuote ifTrue: [
			attribute value: buffer takeContents.
			^ state := #afterAttributeValueQuotedState ].
	character == $& ifTrue: [ ^ self startCharacterReferenceIn: aState ].
	character ifNil: [ ^ self emitEndOfFileAfter: #'eof-in-tag' ].
	self bufferReplacementCharacter
]

{ #category : 'attribute states' }
HTML5Tokenizer >> attributeValueUnquotedState [
	"13.2.5.38 Attribute value (unquoted) state"

	| start character |
	start := position.
	[
		character := self next.
		character isNil or: [
			character == $> or: [ character == $& or: [ character == NullCharacter or: [ self isWhitespace: character ] ] ] ] ]
		whileFalse: [ self checkUnquotedValueCharacter: character ].
	buffer append: input from: start to: position - 2.
	character == $& ifTrue: [ ^ self startCharacterReferenceIn: #attributeValueUnquotedState ].
	character ifNil: [ ^ self emitEndOfFileAfter: #'eof-in-tag' ].
	character == NullCharacter ifTrue: [ ^ self bufferReplacementCharacter ].
	attribute value: buffer takeContents.
	character == $>
		ifTrue: [ self emitTag ]
		ifFalse: [ state := #beforeAttributeNameState ]
]

{ #category : 'attribute states' }
HTML5Tokenizer >> beforeAttributeNameState [
	"13.2.5.32 Before attribute name state"

	| character |
	self skipWhitespace.
	character := self next.
	(character isNil or: [ character == $> or: [ character == $/ ] ]) ifTrue: [ ^ self reconsumeIn: #afterAttributeNameState ].
	nameStart := position - 1.
	character == $= ifFalse: [ ^ self reconsumeIn: #attributeNameState ].
	self error: #'unexpected-equals-sign-before-attribute-name'.
	state := #attributeNameState
]

{ #category : 'attribute states' }
HTML5Tokenizer >> beforeAttributeValueState [
	"13.2.5.35 Before attribute value state"

	| character |
	self skipWhitespace.
	character := self next.
	buffer reset.
	character == $" ifTrue: [ ^ state := #attributeValueDoubleQuotedState ].
	character == $' ifTrue: [ ^ state := #attributeValueSingleQuotedState ].
	character == $> ifTrue: [
			self error: #'missing-attribute-value'.
			^ self emitTag ].
	self reconsumeIn: #attributeValueUnquotedState
]

{ #category : 'doctype states' }
HTML5Tokenizer >> beforeDoctypeNameState [
	"13.2.5.54 Before DOCTYPE name state"

	| character |
	self skipWhitespace.
	character := self next.
	character ifNil: [ ^ self emitDoctypeAtEndOfFile ].
	character == $> ifTrue: [ ^ self emitQuirksDoctypeAfter: #'missing-doctype-name' ].
	nameStart := position - 1.
	self reconsumeIn: #doctypeNameState
]

{ #category : 'doctype states' }
HTML5Tokenizer >> beforeDoctypePublicIdentifierState [
	"13.2.5.58 Before DOCTYPE public identifier state"

	self skipWhitespace.
	self startPublicIdentifierWith: self next
]

{ #category : 'doctype states' }
HTML5Tokenizer >> beforeDoctypeSystemIdentifierState [
	"13.2.5.64 Before DOCTYPE system identifier state"

	self skipWhitespace.
	self startSystemIdentifierWith: self next
]

{ #category : 'doctype states' }
HTML5Tokenizer >> betweenDoctypePublicAndSystemIdentifiersState [
	"13.2.5.62 Between DOCTYPE public and system identifiers state"

	| character |
	self skipWhitespace.
	character := self next.
	character == $> ifTrue: [ ^ self emitDoctype ].
	self startSystemIdentifierWith: character
]

{ #category : 'comment states' }
HTML5Tokenizer >> bogusCommentState [
	"13.2.5.41 Bogus comment state"

	| character |
	character := self bufferUntil: $> or: $>.
	character == $> ifTrue: [ ^ self emitComment ].
	character ifNotNil: [ ^ self bufferReplacementCharacter ].
	self emitComment.
	self emitEndOfFile
]

{ #category : 'doctype states' }
HTML5Tokenizer >> bogusDoctypeState [
	"13.2.5.68 Bogus DOCTYPE state"

	| character |
	self skipUntil: $> or: $>.
	character := self next.
	character == $> ifTrue: [ ^ self emitDoctype ].
	character == NullCharacter ifTrue: [ ^ self error: #'unexpected-null-character' ].
	self emitDoctype.
	self emitEndOfFile
]

{ #category : 'emitting' }
HTML5Tokenizer >> bufferReplacementCharacter [

	self error: #'unexpected-null-character'.
	buffer appendCharacter: ReplacementCharacter
]

{ #category : 'emitting' }
HTML5Tokenizer >> bufferUntil: aCharacter or: anotherCharacter [
	"The same, into the buffer: that of a comment, of an attribute value or of an identifier."

	| start |
	start := position.
	self skipUntil: aCharacter or: anotherCharacter.
	buffer append: input from: start to: position - 1.
	^ self next
]

{ #category : 'cdata section states' }
HTML5Tokenizer >> cdataSectionBracketState [
	"13.2.5.70 CDATA section bracket state"

	self next == $] ifTrue: [ ^ state := #cdataSectionEndState ].
	self emitString: ']'.
	self reconsumeIn: #cdataSectionState
]

{ #category : 'cdata section states' }
HTML5Tokenizer >> cdataSectionEndState [
	"13.2.5.71 CDATA section end state"

	| character |
	character := self next.
	character == $> ifTrue: [ ^ state := #dataState ].
	character == $] ifTrue: [ ^ self emitString: ']' ].
	self emitString: ']]'.
	self reconsumeIn: #cdataSectionState
]

{ #category : 'cdata section states' }
HTML5Tokenizer >> cdataSectionState [
	"13.2.5.69 CDATA section state"

	| character |
	character := self emitUntil: $] or: $].
	character == $] ifTrue: [ ^ state := #cdataSectionBracketState ].
	character ifNil: [ ^ self emitEndOfFileAfter: #'eof-in-cdata' ].
	tokenStart := position - 1.
	sink nullCharacter
]

{ #category : 'character reference states' }
HTML5Tokenizer >> characterForReferenceCode: code [
	"The codes from 128 to 159 are controls in Unicode. Pages mean the characters of windows-1252 by them, so the standard has a table, which leaves five controls alone."

	(code = 0 or: [ code > 16r10FFFF or: [ code between: 16rD800 and: 16rDFFF ] ]) ifTrue: [ ^ ReplacementCharacter ].
	(code between: 128 and: 159) ifFalse: [ ^ code asCharacter ].
	^ (#( 16r20AC nil 16r201A 16r0192 16r201E 16r2026 16r2020 16r2021 16r02C6 16r2030 16r0160 16r2039 16r0152 nil 16r017D nil nil 16r2018
	      16r2019 16r201C 16r201D 16r2022 16r2013 16r2014 16r02DC 16r2122 16r0161 16r203A 16r0153 nil 16r017E 16r0178 ) at:
		   code - 127) ifNil: [ code asCharacter ] ifNotNil: [ :other | other asCharacter ]
]

{ #category : 'character reference states' }
HTML5Tokenizer >> characterReferenceState [
	"13.2.5.77 Character reference state"

	| character |
	character := self next.
	(self isAlphanumeric: character) ifTrue: [ ^ self reconsumeIn: #namedCharacterReferenceState ].
	character == $# ifTrue: [ ^ state := #numericCharacterReferenceState ].
	self flushReferenceTo: position - 2.
	self reconsumeIn: returnState
]

{ #category : 'attribute states' }
HTML5Tokenizer >> checkAttributeNameCharacter: aCharacter [

	aCharacter == NullCharacter ifTrue: [ ^ self error: #'unexpected-null-character' ].
	(aCharacter == $" or: [ aCharacter == $' or: [ aCharacter == $< ] ]) ifTrue: [
		self error: #'unexpected-character-in-attribute-name' ]
]

{ #category : 'attribute states' }
HTML5Tokenizer >> checkUnquotedValueCharacter: aCharacter [

	(aCharacter == $" or: [ aCharacter == $' or: [ aCharacter == $< or: [ aCharacter == $= or: [ aCharacter == $` ] ] ] ]) ifTrue: [
		self error: #'unexpected-character-in-unquoted-attribute-value' ]
]

{ #category : 'comment states' }
HTML5Tokenizer >> commentEndBangState [
	"13.2.5.52 Comment end bang state"

	| character |
	character := self next.
	character == $> ifTrue: [
			self error: #'incorrectly-closed-comment'.
			^ self emitComment ].
	character ifNil: [ ^ self emitCommentAtEndOfFile ].
	buffer append: '--!'.
	character == $- ifTrue: [ ^ state := #commentEndDashState ].
	self reconsumeIn: #commentState
]

{ #category : 'comment states' }
HTML5Tokenizer >> commentEndDashState [
	"13.2.5.50 Comment end dash state"

	| character |
	character := self next.
	character == $- ifTrue: [ ^ state := #commentEndState ].
	character ifNil: [ ^ self emitCommentAtEndOfFile ].
	buffer append: '-'.
	self reconsumeIn: #commentState
]

{ #category : 'comment states' }
HTML5Tokenizer >> commentEndState [
	"13.2.5.51 Comment end state"

	| character |
	character := self next.
	character == $> ifTrue: [ ^ self emitComment ].
	character == $! ifTrue: [ ^ state := #commentEndBangState ].
	character == $- ifTrue: [ ^ buffer append: '-' ].
	character ifNil: [ ^ self emitCommentAtEndOfFile ].
	buffer append: '--'.
	self reconsumeIn: #commentState
]

{ #category : 'comment states' }
HTML5Tokenizer >> commentLessThanSignBangDashDashState [
	"13.2.5.49 Comment less-than sign bang dash dash state"

	| character |
	character := self next.
	(character isNil or: [ character == $> ]) ifFalse: [ self error: #'nested-comment' ].
	self reconsumeIn: #commentEndState
]

{ #category : 'comment states' }
HTML5Tokenizer >> commentLessThanSignBangDashState [
	"13.2.5.48 Comment less-than sign bang dash state"

	self next == $- ifTrue: [ ^ state := #commentLessThanSignBangDashDashState ].
	self reconsumeIn: #commentEndDashState
]

{ #category : 'comment states' }
HTML5Tokenizer >> commentLessThanSignBangState [
	"13.2.5.47 Comment less-than sign bang state"

	self next == $- ifTrue: [ ^ state := #commentLessThanSignBangDashState ].
	self reconsumeIn: #commentState
]

{ #category : 'comment states' }
HTML5Tokenizer >> commentLessThanSignState [
	"13.2.5.46 Comment less-than sign state"

	| character |
	character := self next.
	character == $! ifTrue: [
			buffer append: '!'.
			^ state := #commentLessThanSignBangState ].
	character == $< ifTrue: [ ^ buffer append: '<' ].
	self reconsumeIn: #commentState
]

{ #category : 'comment states' }
HTML5Tokenizer >> commentStartDashState [
	"13.2.5.44 Comment start dash state"

	| character |
	character := self next.
	character == $- ifTrue: [ ^ state := #commentEndState ].
	character == $> ifTrue: [
			self error: #'abrupt-closing-of-empty-comment'.
			^ self emitComment ].
	character ifNil: [ ^ self emitCommentAtEndOfFile ].
	buffer append: '-'.
	self reconsumeIn: #commentState
]

{ #category : 'comment states' }
HTML5Tokenizer >> commentStartState [
	"13.2.5.43 Comment start state"

	| character |
	character := self next.
	character == $- ifTrue: [ ^ state := #commentStartDashState ].
	character == $> ifTrue: [
			self error: #'abrupt-closing-of-empty-comment'.
			^ self emitComment ].
	self reconsumeIn: #commentState
]

{ #category : 'comment states' }
HTML5Tokenizer >> commentState [
	"13.2.5.45 Comment state"

	| character |
	character := self bufferUntil: $< or: $-.
	character == $- ifTrue: [ ^ state := #commentEndDashState ].
	character == $< ifTrue: [
			buffer append: '<'.
			^ state := #commentLessThanSignState ].
	character ifNil: [ ^ self emitCommentAtEndOfFile ].
	self bufferReplacementCharacter
]

{ #category : 'text states' }
HTML5Tokenizer >> dataState [
	"13.2.5.1 Data state"

	| character |
	character := self emitUntil: $< or: $&.
	character == $< ifTrue: [ ^ state := #tagOpenState ].
	character == $& ifTrue: [ ^ self startCharacterReferenceIn: #dataState ].
	character ifNil: [ ^ self emitEndOfFile ].
	self error: #'unexpected-null-character'.
	tokenStart := position - 1.
	sink nullCharacter
]

{ #category : 'character reference states' }
HTML5Tokenizer >> decimalCharacterReferenceState [
	"13.2.5.83 Decimal character reference state"

	| character |
	[ self isDigit: (character := self next) ] whileTrue: [ self addReferenceDigit: character asInteger - 48 base: 10 ].
	self endReferenceDigitsAt: character
]

{ #category : 'doctype states' }
HTML5Tokenizer >> doctypeNameState [
	"13.2.5.55 DOCTYPE name state"

	| character |
	[
		character := self next.
		character isNil or: [ character == $> or: [ self isWhitespace: character ] ] ] whileFalse: [
		character == NullCharacter ifTrue: [ self error: #'unexpected-null-character' ] ].
	doctype name: (self nameTo: position - 2).
	character ifNil: [ ^ self emitDoctypeAtEndOfFile ].
	character == $> ifTrue: [ ^ self emitDoctype ].
	state := #afterDoctypeNameState
]

{ #category : 'doctype states' }
HTML5Tokenizer >> doctypePublicIdentifierDoubleQuotedState [
	"13.2.5.59 DOCTYPE public identifier (double-quoted) state"

	self publicIdentifierStateUntil: $"
]

{ #category : 'doctype states' }
HTML5Tokenizer >> doctypePublicIdentifierSingleQuotedState [
	"13.2.5.60 DOCTYPE public identifier (single-quoted) state"

	self publicIdentifierStateUntil: $'
]

{ #category : 'doctype states' }
HTML5Tokenizer >> doctypeState [
	"13.2.5.53 DOCTYPE state"

	| character |
	doctype := HTML5DoctypeToken new.
	character := self next.
	character ifNil: [ ^ self emitDoctypeAtEndOfFile ].
	(self isWhitespace: character) ifTrue: [ ^ state := #beforeDoctypeNameState ].
	character == $> ifFalse: [ self error: #'missing-whitespace-before-doctype-name' ].
	self reconsumeIn: #beforeDoctypeNameState
]

{ #category : 'doctype states' }
HTML5Tokenizer >> doctypeSystemIdentifierDoubleQuotedState [
	"13.2.5.65 DOCTYPE system identifier (double-quoted) state"

	self systemIdentifierStateUntil: $"
]

{ #category : 'doctype states' }
HTML5Tokenizer >> doctypeSystemIdentifierSingleQuotedState [
	"13.2.5.66 DOCTYPE system identifier (single-quoted) state"

	self systemIdentifierStateUntil: $'
]

{ #category : 'emitting' }
HTML5Tokenizer >> emitComment [

	state := #dataState.
	sink comment: buffer takeContents
]

{ #category : 'emitting' }
HTML5Tokenizer >> emitCommentAtEndOfFile [

	self error: #'eof-in-comment'.
	self emitComment.
	self emitEndOfFile
]

{ #category : 'script states' }
HTML5Tokenizer >> emitDashThen: aState [

	self next == $- ifFalse: [ ^ self reconsumeIn: #scriptDataState ].
	self emitString: '-'.
	state := aState
]

{ #category : 'emitting' }
HTML5Tokenizer >> emitDoctype [

	state := #dataState.
	sink doctype: doctype
]

{ #category : 'emitting' }
HTML5Tokenizer >> emitDoctypeAtEndOfFile [

	self emitQuirksDoctypeAfter: #'eof-in-doctype'.
	self emitEndOfFile
]

{ #category : 'script states' }
HTML5Tokenizer >> emitEndOfEscapedText [

	self next.
	self emitString: '>'.
	state := #scriptDataState
]

{ #category : 'emitting' }
HTML5Tokenizer >> emitEndOfFile [

	state := nil.
	tokenStart := size + 1.
	sink endOfFile
]

{ #category : 'emitting' }
HTML5Tokenizer >> emitEndOfFileAfter: aCode [

	self error: aCode.
	self emitEndOfFile
]

{ #category : 'emitting' }
HTML5Tokenizer >> emitEndTag [
	"13.2.5: an end tag has neither attributes nor a trailing solidus."

	tag attributes ifNotNil: [ self error: #'end-tag-with-attributes' ].
	tag isSelfClosing ifTrue: [ self error: #'end-tag-with-trailing-solidus' ].
	sink endTag: tag
]

{ #category : 'emitting' }
HTML5Tokenizer >> emitFrom: start to: stop [
	"Emit a part of the input as characters. There is no U+0000 in it."

	start <= stop ifTrue: [ sink charactersIn: input from: start to: stop ]
]

{ #category : 'emitting' }
HTML5Tokenizer >> emitProcessingInstruction [

	state := #dataState.
	sink processingInstruction: target data: buffer takeContents
]

{ #category : 'emitting' }
HTML5Tokenizer >> emitQuirksDoctypeAfter: aCode [

	self error: aCode.
	doctype forceQuirks: true.
	self emitDoctype
]

{ #category : 'emitting' }
HTML5Tokenizer >> emitReplacementCharacter [

	self error: #'unexpected-null-character'.
	self emitString: (String with: ReplacementCharacter)
]

{ #category : 'emitting' }
HTML5Tokenizer >> emitString: aString [

	sink charactersIn: aString from: 1 to: aString size
]

{ #category : 'emitting' }
HTML5Tokenizer >> emitTag [

	state := #dataState.
	isEndTag ifTrue: [ ^ self emitEndTag ].
	lastStartTagName := tag name.
	sink startTag: tag
]

{ #category : 'emitting' }
HTML5Tokenizer >> emitUntil: aCharacter or: anotherCharacter [
	"Emit the characters before one of the two. Consume and answer the character that stopped me, or nil at the end."

	| start |
	start := position.
	self skipUntil: aCharacter or: anotherCharacter.
	position > start ifTrue: [
			tokenStart := start.
			sink charactersIn: input from: start to: position - 1 ].
	^ self next
]

{ #category : 'character reference states' }
HTML5Tokenizer >> endReferenceDigitsAt: aCharacter [

	aCharacter == $; ifTrue: [ ^ state := #numericCharacterReferenceEndState ].
	self error: #'missing-semicolon-after-character-reference'.
	self reconsumeIn: #numericCharacterReferenceEndState
]

{ #category : 'character reference states' }
HTML5Tokenizer >> endReferenceWithoutDigits [

	self error: #'absence-of-digits-in-numeric-character-reference'.
	self flushReferenceTo: position - 2.
	self reconsumeIn: returnState
]

{ #category : 'text end tag states' }
HTML5Tokenizer >> endTagNameStateFor: aTextState [
	"Only the end tag of the element that holds the text ends it. Anything else is text, from the < on."

	| character |
	[ self isLetter: (character := self next) ] whileTrue.
	(character isNotNil and: [
		 (character == $> or: [ character == $/ or: [ self isWhitespace: character ] ]) and: [ self isAppropriateEndTagTo: position - 2 ] ])
		ifFalse: [
				self emitFrom: tokenStart to: position - 2.
				^ self reconsumeIn: aTextState ].
	self finishTagName.
	character == $> ifTrue: [ ^ self emitTag ].
	state := character == $/
		         ifTrue: [ #selfClosingStartTagState ]
		         ifFalse: [ #beforeAttributeNameState ]
]

{ #category : 'tag states' }
HTML5Tokenizer >> endTagOpenState [
	"13.2.5.7 End tag open state"

	| character |
	character := self next.
	(self isLetter: character) ifTrue: [ ^ self startTagNameFor: true in: #tagNameState ].
	character == $> ifTrue: [
			self error: #'missing-end-tag-name'.
			^ state := #dataState ].
	character ifNil: [
			self error: #'eof-before-tag-name'.
			self emitFrom: tokenStart to: tokenStart + 1.
			^ self emitEndOfFile ].
	self error: #'invalid-first-character-of-tag-name'.
	self reconsumeIn: #bogusCommentState
]

{ #category : 'text end tag states' }
HTML5Tokenizer >> endTagOpenStateFor: aTextState endTagName: aNameState [

	(self isLetter: self next) ifTrue: [ ^ self startTagNameFor: true in: aNameState ].
	self emitFrom: tokenStart to: tokenStart + 1.
	self reconsumeIn: aTextState
]

{ #category : 'errors' }
HTML5Tokenizer >> error: aCode [
	"The error is at the current input character, the last one that was consumed."

	errors add: aCode at: position - 1
]

{ #category : 'errors' }
HTML5Tokenizer >> error: aCode at: anIndex [

	errors add: aCode at: anIndex
]

{ #category : 'input stream' }
HTML5Tokenizer >> errorForInputCode: code [

	(code = 0 or: [ self isWhitespaceCode: code ]) ifTrue: [ ^ nil ].
	(self isControlCode: code) ifTrue: [ ^ #'control-character-in-input-stream' ].
	code < 16rD800 ifTrue: [ ^ nil ].
	code <= 16rDFFF ifTrue: [ ^ #'surrogate-in-input-stream' ].
	^ (self isNoncharacterCode: code) ifTrue: [ #'noncharacter-in-input-stream' ]
]

{ #category : 'character reference states' }
HTML5Tokenizer >> errorForReferenceCode: code [

	code = 0 ifTrue: [ ^ #'null-character-reference' ].
	code > 16r10FFFF ifTrue: [ ^ #'character-reference-outside-unicode-range' ].
	(code between: 16rD800 and: 16rDFFF) ifTrue: [ ^ #'surrogate-character-reference' ].
	(self isNoncharacterCode: code) ifTrue: [ ^ #'noncharacter-character-reference' ].
	^ (code = 13 or: [ (self isControlCode: code) and: [ (self isWhitespaceCode: code) not ] ]) ifTrue: [
		  #'control-character-reference' ]
]

{ #category : 'accessing' }
HTML5Tokenizer >> errors [

	^ errors
]

{ #category : 'script states' }
HTML5Tokenizer >> escapedCharacter: aCharacter dash: aDashState lessThan: aLessThanState other: aState [
	"The escaped and the double escaped states differ in their next states, and in that the second ones emit the < at once."

	aCharacter ifNil: [ ^ self emitEndOfFileAfter: #'eof-in-script-html-comment-like-text' ].
	aCharacter == $- ifTrue: [
			self emitString: '-'.
			^ state := aDashState ].
	aCharacter == $< ifTrue: [
			aLessThanState == #scriptDataDoubleEscapedLessThanSignState ifTrue: [ self emitString: '<' ].
			^ state := aLessThanState ].
	state := aState.
	aCharacter == NullCharacter
		ifTrue: [ self emitReplacementCharacter ]
		ifFalse: [ self emitFrom: position - 1 to: position - 1 ]
]

{ #category : 'attribute states' }
HTML5Tokenizer >> finishAttributeName [
	"The character after the name was consumed. An attribute that the tag already has gets a value like another, and nobody sees it."

	attribute := HTML5Attribute new name: (self nameTo: position - 2) value: ''.
	(tag addAttribute: attribute) ifFalse: [ self error: #'duplicate-attribute' ]
]

{ #category : 'character reference states' }
HTML5Tokenizer >> finishNamedReferenceAs: aString [
	"In an attribute, a name without its semicolon can be the start of a parameter of an address, as in ?a=1&copy=2."

	| following |
	(input at: position - 1) == $; ifTrue: [ ^ self flushReferenceAs: aString ].
	following := self peek.
	(self isReferenceInAttribute and: [ following == $= or: [ self isAlphanumeric: following ] ]) ifTrue: [
			self flushReferenceTo: position - 1.
			^ state := returnState ].
	self error: #'missing-semicolon-after-character-reference' at: position.
	self flushReferenceAs: aString
]

{ #category : 'tag states' }
HTML5Tokenizer >> finishTagName [
	"The character after the name was consumed."

	tag := HTML5Tag new name: (self nameTo: position - 2)
]

{ #category : 'character reference states' }
HTML5Tokenizer >> flushReferenceAs: aString [

	self isReferenceInAttribute
		ifTrue: [ buffer append: aString ]
		ifFalse: [ self emitString: aString ].
	state := returnState
]

{ #category : 'character reference states' }
HTML5Tokenizer >> flushReferenceTo: stop [
	"13.2.5: flush code points consumed as a character reference, when they stay as they are."

	self isReferenceInAttribute
		ifTrue: [ buffer append: input from: referenceStart to: stop ]
		ifFalse: [ self emitFrom: referenceStart to: stop ]
]

{ #category : 'character reference states' }
HTML5Tokenizer >> hexadecimalCharacterReferenceStartState [
	"13.2.5.81 Hexadecimal character reference start state"

	(self hexadecimalValueOf: self next) ifNil: [ ^ self endReferenceWithoutDigits ].
	self reconsumeIn: #hexadecimalCharacterReferenceState
]

{ #category : 'character reference states' }
HTML5Tokenizer >> hexadecimalCharacterReferenceState [
	"13.2.5.82 Hexadecimal character reference state"

	| character digit |
	[
		character := self next.
		digit := self hexadecimalValueOf: character.
		digit isNil ] whileFalse: [ self addReferenceDigit: digit base: 16 ].
	self endReferenceDigitsAt: character
]

{ #category : 'character reference states' }
HTML5Tokenizer >> hexadecimalValueOf: aCharacter [
	"Answer nil for a character that is not a hexadecimal digit."

	aCharacter ifNil: [ ^ nil ].
	(aCharacter between: $0 and: $9) ifTrue: [ ^ aCharacter asInteger - 48 ].
	(aCharacter between: $a and: $f) ifTrue: [ ^ aCharacter asInteger - 87 ].
	^ (aCharacter between: $A and: $F) ifTrue: [ aCharacter asInteger - 55 ]
]

{ #category : 'initialization' }
HTML5Tokenizer >> initialize [

	super initialize.
	position := 1.
	tokenStart := 1.
	state := #dataState.
	buffer := HTML5TextBuffer new.
	errors := HTML5ParseErrorLog new
]

{ #category : 'initialization' }
HTML5Tokenizer >> input: aString sink: aSink [

	input := self normalizeNewlines: aString.
	size := input size.
	sink := aSink
]

{ #category : 'testing' }
HTML5Tokenizer >> isAlphanumeric: aCharacter [

	^ (self isLetter: aCharacter) or: [ self isDigit: aCharacter ]
]

{ #category : 'text end tag states' }
HTML5Tokenizer >> isAppropriateEndTagTo: stop [
	"13.2.5: the name is that of the last start tag."

	lastStartTagName ifNil: [ ^ false ].
	lastStartTagName size = (stop - nameStart + 1) ifFalse: [ ^ false ].
	^ (self nameTo: stop) = lastStartTagName
]

{ #category : 'testing' }
HTML5Tokenizer >> isControlCode: code [

	^ code < 32 or: [ code between: 127 and: 159 ]
]

{ #category : 'testing' }
HTML5Tokenizer >> isDigit: aCharacter [

	^ aCharacter isNotNil and: [ aCharacter >= $0 and: [ aCharacter <= $9 ] ]
]

{ #category : 'testing' }
HTML5Tokenizer >> isLetter: aCharacter [
	"An ASCII letter. The end of the input is nil."

	^ aCharacter isNotNil and: [ (aCharacter >= $a and: [ aCharacter <= $z ]) or: [ aCharacter >= $A and: [ aCharacter <= $Z ] ] ]
]

{ #category : 'testing' }
HTML5Tokenizer >> isNoncharacterCode: code [

	^ (code between: 16rFDD0 and: 16rFDEF) or: [ (code bitAnd: 16rFFFE) = 16rFFFE ]
]

{ #category : 'doctype states' }
HTML5Tokenizer >> isQuote: aCharacter [

	^ aCharacter == $" or: [ aCharacter == $' ]
]

{ #category : 'character reference states' }
HTML5Tokenizer >> isReferenceInAttribute [

	^ returnState ~~ #dataState and: [ returnState ~~ #rcdataState ]
]

{ #category : 'testing' }
HTML5Tokenizer >> isWhitespace: aCharacter [
	"There is no CR in the input any more."

	^ aCharacter == Space or: [ aCharacter == LineFeed or: [ aCharacter == Tab or: [ aCharacter == FormFeed ] ] ]
]

{ #category : 'testing' }
HTML5Tokenizer >> isWhitespaceCode: code [

	^ code = 32 or: [ code = 10 or: [ code = 9 or: [ code = 12 or: [ code = 13 ] ] ] ]
]

{ #category : 'accessing' }
HTML5Tokenizer >> lastStartTagName: aString [

	lastStartTagName := aString
]

{ #category : 'text end tag states' }
HTML5Tokenizer >> lessThanSignStateFor: aTextState endTagOpen: anEndTagState [
	"The less-than sign states of RCDATA, RAWTEXT and script data are the same but for the names of the states."

	tokenStart := position - 1.
	self next == $/ ifTrue: [ ^ state := anEndTagState ].
	self emitFrom: tokenStart to: tokenStart.
	self reconsumeIn: aTextState
]

{ #category : 'reading' }
HTML5Tokenizer >> looksAt: aLowercaseString [
	"Answer whether the next characters are these ones, in any case."

	position + aLowercaseString size - 1 <= size ifFalse: [ ^ false ].
	aLowercaseString withIndexDo: [ :character :index |
			| other |
			other := input at: position + index - 1.
			(other == character or: [ (self isLetter: other) and: [ other asLowercase == character ] ]) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'comment states' }
HTML5Tokenizer >> markupDeclarationOpenState [
	"13.2.5.42 Markup declaration open state"

	buffer reset.
	(self looksAt: '--') ifTrue: [
			position := position + 2.
			^ state := #commentStartState ].
	(self looksAt: 'doctype') ifTrue: [
			position := position + 7.
			^ state := #doctypeState ].
	(self looksAt: '[cdata[') ifTrue: [ (input copyFrom: position to: position + 6) = '[CDATA[' ifTrue: [ ^ self startCDATASection ] ].
	self error: #'incorrectly-opened-comment' at: position.
	state := #bogusCommentState
]

{ #category : 'reading' }
HTML5Tokenizer >> nameCharacter: aCharacter [

	aCharacter == NullCharacter ifTrue: [ ^ ReplacementCharacter ].
	^ (aCharacter >= $A and: [ aCharacter <= $Z ])
		  ifTrue: [ (aCharacter asInteger + 32) asCharacter ]
		  ifFalse: [ aCharacter ]
]

{ #category : 'reading' }
HTML5Tokenizer >> nameTo: stop [
	"Answer the name between nameStart and the index, with small letters, and U+FFFD for U+0000."

	| character name |
	nameStart to: stop do: [ :index |
			character := input at: index.
			((character >= $A and: [ character <= $Z ]) or: [ character == NullCharacter ]) ifTrue: [
					name := String streamContents: [ :stream |
						        nameStart to: stop do: [ :each | stream nextPut: (self nameCharacter: (input at: each)) ] ].
					^ HTML5NameTable default nameFor: name ] ].
	^ HTML5NameTable default nameIn: input from: nameStart to: stop
]

{ #category : 'character reference states' }
HTML5Tokenizer >> namedCharacterReferenceState [
	"13.2.5.78 Named character reference state"

	| found |
	found := HTML5NamedReferences default
		         match: input
		         from: position
		         to: size
		         do: [ :length :characters |
				         position := position + length.
				         self finishNamedReferenceAs: characters ].
	found ifTrue: [ ^ self ].
	self flushReferenceTo: referenceStart.
	state := #ambiguousAmpersandState
]

{ #category : 'reading' }
HTML5Tokenizer >> next [
	"Consume the next input character. Answer nil at the end."

	| index |
	index := position.
	position := index + 1.
	^ index <= size ifTrue: [ input at: index ]
]

{ #category : 'input stream' }
HTML5Tokenizer >> normalizeNewlines: aString [
	"13.2.3.5 Preprocessing the input stream: a CR LF pair and a lone CR become LF."

	| result start stop |
	stop := aString indexOf: CarriageReturn.
	stop = 0 ifTrue: [ ^ aString ].
	result := HTML5TextBuffer new.
	start := 1.
	[ stop = 0 ] whileFalse: [
			result append: aString from: start to: stop - 1.
			result appendCharacter: LineFeed.
			start := stop + 1.
			(start <= aString size and: [ (aString at: start) == LineFeed ]) ifTrue: [ start := start + 1 ].
			stop := aString indexOf: CarriageReturn startingAt: start ].
	result append: aString from: start to: aString size.
	^ result contents
]

{ #category : 'character reference states' }
HTML5Tokenizer >> numericCharacterReferenceEndState [
	"13.2.5.84 Numeric character reference end state. It consumes nothing, so its error is at the next input character."

	(self errorForReferenceCode: referenceCode) ifNotNil: [ :code | self error: code at: position ].
	self flushReferenceAs: (String with: (self characterForReferenceCode: referenceCode))
]

{ #category : 'character reference states' }
HTML5Tokenizer >> numericCharacterReferenceState [
	"13.2.5.80 Numeric character reference state"

	| character |
	referenceCode := 0.
	character := self next.
	(character == $x or: [ character == $X ]) ifTrue: [ ^ state := #hexadecimalCharacterReferenceStartState ].
	(self isDigit: character) ifTrue: [ ^ self reconsumeIn: #decimalCharacterReferenceState ].
	self endReferenceWithoutDigits
]

{ #category : 'reading' }
HTML5Tokenizer >> peek [

	^ position <= size ifTrue: [ input at: position ]
]

{ #category : 'text states' }
HTML5Tokenizer >> plaintextState [
	"13.2.5.5 PLAINTEXT state"

	(self emitUntil: NullCharacter or: NullCharacter) ifNil: [ ^ self emitEndOfFile ].
	self emitReplacementCharacter
]

{ #category : 'processing instruction states' }
HTML5Tokenizer >> processingInstructionDataState [
	"13.2.5.75 Processing instruction data state. The standard has no rule for U+0000 here: it stays."

	| character |
	character := self bufferUntil: $? or: $>.
	character ifNil: [ ^ self emitEndOfFileAfter: #'eof-in-processing-instruction' ].
	character == $? ifTrue: [ ^ state := #processingInstructionQuestionableState ].
	character == $> ifTrue: [ ^ self emitProcessingInstruction ].
	buffer appendCharacter: character
]

{ #category : 'processing instruction states' }
HTML5Tokenizer >> processingInstructionOpenState [
	"13.2.5.72 Processing instruction open state"

	| character |
	nameStart := position.
	character := self next.
	character ifNil: [ ^ self emitEndOfFileAfter: #'eof-in-processing-instruction' ].
	((self isLetter: character) or: [ character == $_ ]) ifTrue: [ ^ self reconsumeIn: #processingInstructionTargetState ].
	self startCommentAfter: #'invalid-first-character-of-processing-instruction-target'
]

{ #category : 'processing instruction states' }
HTML5Tokenizer >> processingInstructionQuestionableState [
	"13.2.5.76 Processing instruction questionable state"

	| character |
	character := self next.
	character == $> ifTrue: [ ^ self emitProcessingInstruction ].
	character ifNil: [ ^ self emitEndOfFileAfter: #'eof-in-processing-instruction' ].
	buffer append: '?'.
	self reconsumeIn: #processingInstructionDataState
]

{ #category : 'processing instruction states' }
HTML5Tokenizer >> processingInstructionTargetState [
	"13.2.5.73 Processing instruction target state"

	| character |
	[
		character := self next.
		(self isAlphanumeric: character) or: [ character == $- or: [ character == $_ ] ] ] whileTrue.
	character ifNil: [ ^ self emitEndOfFileAfter: #'eof-in-processing-instruction' ].
	(character == $? or: [ character == $> or: [ self isWhitespace: character ] ]) ifFalse: [
		^ self startCommentAfter: #'invalid-processing-instruction-target' ].
	target := HTML5TextBuffer copyOf: input from: nameStart to: position - 2.
	(#( 'xml' 'xml-stylesheet' ) includes: target asLowercase) ifTrue: [
		^ self startCommentAfter: #'disallowed-processing-instruction-target' ].
	self reconsumeIn: #afterProcessingInstructionTargetState
]

{ #category : 'doctype states' }
HTML5Tokenizer >> publicIdentifierStateUntil: aQuote [

	| character |
	character := self bufferUntil: aQuote or: $>.
	character == NullCharacter ifTrue: [ ^ self bufferReplacementCharacter ].
	doctype publicIdentifier: buffer takeContents.
	character ifNil: [ ^ self emitDoctypeAtEndOfFile ].
	character == $> ifTrue: [ ^ self emitQuirksDoctypeAfter: #'abrupt-doctype-public-identifier' ].
	state := #afterDoctypePublicIdentifierState
]

{ #category : 'text end tag states' }
HTML5Tokenizer >> rawtextEndTagNameState [
	"13.2.5.14 RAWTEXT end tag name state"

	self endTagNameStateFor: #rawtextState
]

{ #category : 'text end tag states' }
HTML5Tokenizer >> rawtextEndTagOpenState [
	"13.2.5.13 RAWTEXT end tag open state"

	self endTagOpenStateFor: #rawtextState endTagName: #rawtextEndTagNameState
]

{ #category : 'text end tag states' }
HTML5Tokenizer >> rawtextLessThanSignState [
	"13.2.5.12 RAWTEXT less-than sign state"

	self lessThanSignStateFor: #rawtextState endTagOpen: #rawtextEndTagOpenState
]

{ #category : 'text states' }
HTML5Tokenizer >> rawtextState [
	"13.2.5.3 RAWTEXT state"

	| character |
	character := self emitUntil: $< or: $<.
	character == $< ifTrue: [ ^ state := #rawtextLessThanSignState ].
	character ifNil: [ ^ self emitEndOfFile ].
	self emitReplacementCharacter
]

{ #category : 'text end tag states' }
HTML5Tokenizer >> rcdataEndTagNameState [
	"13.2.5.11 RCDATA end tag name state"

	self endTagNameStateFor: #rcdataState
]

{ #category : 'text end tag states' }
HTML5Tokenizer >> rcdataEndTagOpenState [
	"13.2.5.10 RCDATA end tag open state"

	self endTagOpenStateFor: #rcdataState endTagName: #rcdataEndTagNameState
]

{ #category : 'text end tag states' }
HTML5Tokenizer >> rcdataLessThanSignState [
	"13.2.5.9 RCDATA less-than sign state"

	self lessThanSignStateFor: #rcdataState endTagOpen: #rcdataEndTagOpenState
]

{ #category : 'text states' }
HTML5Tokenizer >> rcdataState [
	"13.2.5.2 RCDATA state"

	| character |
	character := self emitUntil: $< or: $&.
	character == $< ifTrue: [ ^ state := #rcdataLessThanSignState ].
	character == $& ifTrue: [ ^ self startCharacterReferenceIn: #rcdataState ].
	character ifNil: [ ^ self emitEndOfFile ].
	self emitReplacementCharacter
]

{ #category : 'reading' }
HTML5Tokenizer >> reconsumeIn: aState [

	position := position - 1.
	state := aState
]

{ #category : 'input stream' }
HTML5Tokenizer >> reportInputErrors [
	"13.2.3.5 Preprocessing the input stream: the characters that are errors wherever they are."

	| code |
	1 to: size do: [ :index |
			code := (input at: index) asInteger.
			(code >= 32 and: [ code < 127 ]) ifFalse: [ (self errorForInputCode: code) ifNotNil: [ :error | errors add: error at: index ] ] ]
]

{ #category : 'running' }
HTML5Tokenizer >> run [

	self reportInputErrors.
	[ state isNil ] whileFalse: [ self perform: state ].
	errors locateIn: input
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataDoubleEscapeEndState [
	"13.2.5.31 Script data double escape end state"

	self afterScriptName: #scriptDataEscapedState otherwise: #scriptDataDoubleEscapedState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataDoubleEscapeStartState [
	"13.2.5.26 Script data double escape start state"

	self afterScriptName: #scriptDataDoubleEscapedState otherwise: #scriptDataEscapedState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataDoubleEscapedDashDashState [
	"13.2.5.29 Script data double escaped dash dash state"

	self peek == $> ifTrue: [ ^ self emitEndOfEscapedText ].
	self
		escapedCharacter: self next
		dash: #scriptDataDoubleEscapedDashDashState
		lessThan: #scriptDataDoubleEscapedLessThanSignState
		other: #scriptDataDoubleEscapedState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataDoubleEscapedDashState [
	"13.2.5.28 Script data double escaped dash state"

	self
		escapedCharacter: self next
		dash: #scriptDataDoubleEscapedDashDashState
		lessThan: #scriptDataDoubleEscapedLessThanSignState
		other: #scriptDataDoubleEscapedState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataDoubleEscapedLessThanSignState [
	"13.2.5.30 Script data double escaped less-than sign state"

	self next == $/ ifFalse: [ ^ self reconsumeIn: #scriptDataDoubleEscapedState ].
	self emitString: '/'.
	nameStart := position.
	state := #scriptDataDoubleEscapeEndState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataDoubleEscapedState [
	"13.2.5.27 Script data double escaped state"

	self
		escapedCharacter: (self emitUntil: $- or: $<)
		dash: #scriptDataDoubleEscapedDashState
		lessThan: #scriptDataDoubleEscapedLessThanSignState
		other: #scriptDataDoubleEscapedState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataEndTagNameState [
	"13.2.5.17 Script data end tag name state"

	self endTagNameStateFor: #scriptDataState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataEndTagOpenState [
	"13.2.5.16 Script data end tag open state"

	self endTagOpenStateFor: #scriptDataState endTagName: #scriptDataEndTagNameState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataEscapeStartDashState [
	"13.2.5.19 Script data escape start dash state"

	self emitDashThen: #scriptDataEscapedDashDashState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataEscapeStartState [
	"13.2.5.18 Script data escape start state"

	self emitDashThen: #scriptDataEscapeStartDashState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataEscapedDashDashState [
	"13.2.5.22 Script data escaped dash dash state"

	self peek == $> ifTrue: [ ^ self emitEndOfEscapedText ].
	self
		escapedCharacter: self next
		dash: #scriptDataEscapedDashDashState
		lessThan: #scriptDataEscapedLessThanSignState
		other: #scriptDataEscapedState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataEscapedDashState [
	"13.2.5.21 Script data escaped dash state"

	self
		escapedCharacter: self next
		dash: #scriptDataEscapedDashDashState
		lessThan: #scriptDataEscapedLessThanSignState
		other: #scriptDataEscapedState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataEscapedEndTagNameState [
	"13.2.5.25 Script data escaped end tag name state"

	self endTagNameStateFor: #scriptDataEscapedState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataEscapedEndTagOpenState [
	"13.2.5.24 Script data escaped end tag open state"

	self endTagOpenStateFor: #scriptDataEscapedState endTagName: #scriptDataEscapedEndTagNameState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataEscapedLessThanSignState [
	"13.2.5.23 Script data escaped less-than sign state"

	(self isLetter: self peek) ifFalse: [
		^ self lessThanSignStateFor: #scriptDataEscapedState endTagOpen: #scriptDataEscapedEndTagOpenState ].
	self emitString: '<'.
	nameStart := position.
	state := #scriptDataDoubleEscapeStartState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataEscapedState [
	"13.2.5.20 Script data escaped state"

	self
		escapedCharacter: (self emitUntil: $- or: $<)
		dash: #scriptDataEscapedDashState
		lessThan: #scriptDataEscapedLessThanSignState
		other: #scriptDataEscapedState
]

{ #category : 'script states' }
HTML5Tokenizer >> scriptDataLessThanSignState [
	"13.2.5.15 Script data less-than sign state"

	self peek == $! ifFalse: [ ^ self lessThanSignStateFor: #scriptDataState endTagOpen: #scriptDataEndTagOpenState ].
	self next.
	self emitString: '<!'.
	state := #scriptDataEscapeStartState
]

{ #category : 'text states' }
HTML5Tokenizer >> scriptDataState [
	"13.2.5.4 Script data state"

	| character |
	character := self emitUntil: $< or: $<.
	character == $< ifTrue: [ ^ state := #scriptDataLessThanSignState ].
	character ifNil: [ ^ self emitEndOfFile ].
	self emitReplacementCharacter
]

{ #category : 'tag states' }
HTML5Tokenizer >> selfClosingStartTagState [
	"13.2.5.40 Self-closing start tag state"

	| character |
	character := self next.
	character == $> ifTrue: [
			tag beSelfClosing.
			^ self emitTag ].
	character ifNil: [ ^ self emitEndOfFileAfter: #'eof-in-tag' ].
	self error: #'unexpected-solidus-in-tag'.
	self reconsumeIn: #beforeAttributeNameState
]

{ #category : 'reading' }
HTML5Tokenizer >> skipUntil: aCharacter or: anotherCharacter [
	"Stop before one of the two characters, before U+0000 or at the end."

	| character |
	[
		position <= size and: [
				character := input at: position.
				character ~~ aCharacter and: [ character ~~ anotherCharacter and: [ character ~~ NullCharacter ] ] ] ] whileTrue: [
		position := position + 1 ]
]

{ #category : 'reading' }
HTML5Tokenizer >> skipWhitespace [

	[ position <= size and: [ self isWhitespace: (input at: position) ] ] whileTrue: [ position := position + 1 ]
]

{ #category : 'doctype states' }
HTML5Tokenizer >> startBogusDoctypeAfter: aCode [

	self error: aCode.
	doctype forceQuirks: true.
	self reconsumeIn: #bogusDoctypeState
]

{ #category : 'comment states' }
HTML5Tokenizer >> startCDATASection [

	position := position + 7.
	sink isInForeignContent ifTrue: [ ^ state := #cdataSectionState ].
	self error: #'cdata-in-html-content'.
	buffer append: '[CDATA['.
	state := #bogusCommentState
]

{ #category : 'character reference states' }
HTML5Tokenizer >> startCharacterReferenceIn: aReturnState [
	"The & was consumed. The temporary buffer of the standard is the input from it on."

	referenceStart := position - 1.
	returnState := aReturnState.
	state := #characterReferenceState
]

{ #category : 'processing instruction states' }
HTML5Tokenizer >> startCommentAfter: aCode [
	"13.2.5: convert the temporary buffer to a comment. The buffer is the target, from nameStart on."

	self error: aCode.
	buffer
		reset;
		append: '?';
		append: input from: nameStart to: position - 2.
	self reconsumeIn: #bogusCommentState
]

{ #category : 'doctype states' }
HTML5Tokenizer >> startPublicIdentifierWith: aCharacter [

	buffer reset.
	aCharacter ifNil: [ ^ self emitDoctypeAtEndOfFile ].
	aCharacter == $" ifTrue: [ ^ state := #doctypePublicIdentifierDoubleQuotedState ].
	aCharacter == $' ifTrue: [ ^ state := #doctypePublicIdentifierSingleQuotedState ].
	aCharacter == $> ifTrue: [ ^ self emitQuirksDoctypeAfter: #'missing-doctype-public-identifier' ].
	self startBogusDoctypeAfter: #'missing-quote-before-doctype-public-identifier'
]

{ #category : 'doctype states' }
HTML5Tokenizer >> startSystemIdentifierWith: aCharacter [

	buffer reset.
	aCharacter ifNil: [ ^ self emitDoctypeAtEndOfFile ].
	aCharacter == $" ifTrue: [ ^ state := #doctypeSystemIdentifierDoubleQuotedState ].
	aCharacter == $' ifTrue: [ ^ state := #doctypeSystemIdentifierSingleQuotedState ].
	aCharacter == $> ifTrue: [ ^ self emitQuirksDoctypeAfter: #'missing-doctype-system-identifier' ].
	self startBogusDoctypeAfter: #'missing-quote-before-doctype-system-identifier'
]

{ #category : 'tag states' }
HTML5Tokenizer >> startTagNameFor: aBoolean in: aState [
	"The first letter of the name was consumed, and is to be consumed again."

	isEndTag := aBoolean.
	nameStart := position - 1.
	self reconsumeIn: aState
]

{ #category : 'running' }
HTML5Tokenizer >> switchTo: aState [

	state := aState
]

{ #category : 'doctype states' }
HTML5Tokenizer >> systemIdentifierStateUntil: aQuote [

	| character |
	character := self bufferUntil: aQuote or: $>.
	character == NullCharacter ifTrue: [ ^ self bufferReplacementCharacter ].
	doctype systemIdentifier: buffer takeContents.
	character ifNil: [ ^ self emitDoctypeAtEndOfFile ].
	character == $> ifTrue: [ ^ self emitQuirksDoctypeAfter: #'abrupt-doctype-system-identifier' ].
	state := #afterDoctypeSystemIdentifierState
]

{ #category : 'tag states' }
HTML5Tokenizer >> tagNameState [
	"13.2.5.8 Tag name state"

	| character |
	[
		character := self next.
		character isNil or: [ character == $> or: [ character == $/ or: [ self isWhitespace: character ] ] ] ] whileFalse: [
		character == NullCharacter ifTrue: [ self error: #'unexpected-null-character' ] ].
	character ifNil: [ ^ self emitEndOfFileAfter: #'eof-in-tag' ].
	self finishTagName.
	character == $> ifTrue: [ ^ self emitTag ].
	state := character == $/
		         ifTrue: [ #selfClosingStartTagState ]
		         ifFalse: [ #beforeAttributeNameState ]
]

{ #category : 'tag states' }
HTML5Tokenizer >> tagOpenState [
	"13.2.5.6 Tag open state"

	| character |
	tokenStart := position - 1.
	character := self next.
	(self isLetter: character) ifTrue: [ ^ self startTagNameFor: false in: #tagNameState ].
	character == $/ ifTrue: [ ^ state := #endTagOpenState ].
	character == $! ifTrue: [ ^ state := #markupDeclarationOpenState ].
	character == $? ifTrue: [ ^ state := #processingInstructionOpenState ].
	character ifNil: [
			self error: #'eof-before-tag-name'.
			self emitFrom: tokenStart to: tokenStart.
			^ self emitEndOfFile ].
	self error: #'invalid-first-character-of-tag-name'.
	self emitFrom: tokenStart to: tokenStart.
	self reconsumeIn: #dataState
]

{ #category : 'accessing' }
HTML5Tokenizer >> tokenStart [
	"The index where the current token starts. The errors of the tree construction are there."

	^ tokenStart
]
