"
I cut the text of a selector into tokens, with the rules of https://drafts.csswg.org/css-syntax-3/#tokenization. I read escapes, and leave out comments.

```smalltalk
(HTML5SelectorTokenizer on: 'a > .b') tokens size. ""7""
```

I do not change the text before I read it, so a position is always a position in the text that the user wrote.
"
Class {
	#name : 'HTML5SelectorTokenizer',
	#superclass : 'Object',
	#instVars : [
		'source',
		'position',
		'start',
		'tokens'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Selectors-Parsing',
	#package : 'HTML5-Selectors',
	#tag : 'Parsing'
}

{ #category : 'testing' }
HTML5SelectorTokenizer class >> isName: aString [
	"Is the text an identifier as it is, without an escape?"

	| tokens |
	tokens := (self on: aString) tokens.
	^ tokens size = 2 and: [ tokens first isIdentifier and: [ tokens first value = aString ] ]
]

{ #category : 'testing' }
HTML5SelectorTokenizer class >> isNameCode: anInteger [
	"Can a name have this character without an escape? As in the browsers, it can have all that are not ASCII. The present draft leaves some of them out, such as the wide spaces."

	^ anInteger >= 16r80
]

{ #category : 'instance creation' }
HTML5SelectorTokenizer class >> on: aString [

	^ self new source: aString
]

{ #category : 'private' }
HTML5SelectorTokenizer >> add: aSymbol value: anObject [

	self add: aSymbol value: anObject marked: false
]

{ #category : 'private' }
HTML5SelectorTokenizer >> add: aSymbol value: anObject marked: aBoolean [

	tokens add: (HTML5SelectorToken new
			 type: aSymbol
			 value: anObject
			 from: start
			 to: position - 1
			 marked: aBoolean)
]

{ #category : 'private' }
HTML5SelectorTokenizer >> at: anInteger [
	"Answer nil after the end."

	^ source at: anInteger ifAbsent: [ nil ]
]

{ #category : 'testing' }
HTML5SelectorTokenizer >> isDigit: aCharacter [

	^ aCharacter isNotNil and: [ aCharacter between: $0 and: $9 ]
]

{ #category : 'testing' }
HTML5SelectorTokenizer >> isEscapeAt: anInteger [

	^ (self at: anInteger) = $\ and: [ (self isNewline: (self at: anInteger + 1)) not ]
]

{ #category : 'testing' }
HTML5SelectorTokenizer >> isExponentAhead [

	| sign |
	((self at: position) = $e or: [ (self at: position) = $E ]) ifFalse: [ ^ false ].
	sign := self at: position + 1.
	^ (self isDigit: sign) or: [ (sign = $+ or: [ sign = $- ]) and: [ self isDigit: (self at: position + 2) ] ]
]

{ #category : 'testing' }
HTML5SelectorTokenizer >> isHexadecimal: aCharacter [

	^ (self isDigit: aCharacter) or: [
		  aCharacter isNotNil and: [ (aCharacter between: $a and: $f) or: [ aCharacter between: $A and: $F ] ] ]
]

{ #category : 'testing' }
HTML5SelectorTokenizer >> isInNameAt: anInteger [

	| char |
	char := self at: anInteger.
	^ (self startsName: char) or: [ char = $- or: [ self isDigit: char ] ]
]

{ #category : 'testing' }
HTML5SelectorTokenizer >> isNameAt: anInteger [
	"Does a name start here?"

	^ (self at: anInteger) = $-
		  ifTrue: [
		  (self at: anInteger + 1) = $- or: [ (self startsName: (self at: anInteger + 1)) or: [ self isEscapeAt: anInteger + 1 ] ] ]
		  ifFalse: [ (self startsName: (self at: anInteger)) or: [ self isEscapeAt: anInteger ] ]
]

{ #category : 'testing' }
HTML5SelectorTokenizer >> isNewline: aCharacter [

	^ aCharacter = LineFeed or: [ aCharacter = CarriageReturn or: [ aCharacter = FormFeed ] ]
]

{ #category : 'testing' }
HTML5SelectorTokenizer >> isNumberAt: anInteger [

	| char |
	char := self at: anInteger.
	(char = $+ or: [ char = $- ]) ifTrue: [ ^ self isUnsignedNumberAt: anInteger + 1 ].
	^ self isUnsignedNumberAt: anInteger
]

{ #category : 'testing' }
HTML5SelectorTokenizer >> isQuoteAhead [

	| place |
	place := position.
	[ self isSpace: (self at: place) ] whileTrue: [ place := place + 1 ].
	^ (self at: place) = $" or: [ (self at: place) = $' ]
]

{ #category : 'testing' }
HTML5SelectorTokenizer >> isSpace: aCharacter [

	^ aCharacter = Space or: [ aCharacter = Tab or: [ self isNewline: aCharacter ] ]
]

{ #category : 'testing' }
HTML5SelectorTokenizer >> isUnsignedNumberAt: anInteger [

	^ (self isDigit: (self at: anInteger)) or: [ (self at: anInteger) = $. and: [ self isDigit: (self at: anInteger + 1) ] ]
]

{ #category : 'reading' }
HTML5SelectorTokenizer >> readEscape [
	"I am before a backslash."

	| code digits char |
	position := position + 1.
	char := self at: position.
	char ifNil: [ ^ ReplacementCharacter ].
	code := digits := 0.
	[ digits < 6 and: [ self isHexadecimal: (self at: position) ] ] whileTrue: [
			code := code * 16 + (source at: position) asUppercase digitValue.
			digits := digits + 1.
			position := position + 1 ].
	digits = 0 ifTrue: [
			position := position + 1.
			^ char = NullCharacter
				  ifTrue: [ ReplacementCharacter ]
				  ifFalse: [ char ] ].
	self skipSpaceAfterEscape.
	(code = 0 or: [ code > 16r10FFFF or: [ code between: 16rD800 and: 16rDFFF ] ]) ifTrue: [ ^ ReplacementCharacter ].
	^ Character value: code
]

{ #category : 'reading' }
HTML5SelectorTokenizer >> readHash [

	| isId |
	position := position + 1.
	isId := self isNameAt: position.
	self add: #hash value: self readName marked: isId
]

{ #category : 'reading' }
HTML5SelectorTokenizer >> readInStringOn: aStream [

	| char |
	char := source at: position.
	char = $\ ifFalse: [
			position := position + 1.
			^ aStream nextPut: (char = NullCharacter
					   ifTrue: [ ReplacementCharacter ]
					   ifFalse: [ char ]) ].
	position = source size ifTrue: [ ^ position := position + 1 ].
	(self isEscapeAt: position) ifTrue: [ ^ aStream nextPut: self readEscape ].
	"A line end after a backslash is not in the string."
	position := position + 1.
	self skipSpaceAfterEscape
]

{ #category : 'reading' }
HTML5SelectorTokenizer >> readName [

	^ String streamContents: [ :stream |
			  [
				  (self isInNameAt: position)
					  ifTrue: [
							  | char |
							  char := source at: position.
							  stream nextPut: (char = NullCharacter
									   ifTrue: [ ReplacementCharacter ]
									   ifFalse: [ char ]).
							  position := position + 1.
							  true ]
					  ifFalse: [
							  | isEscape |
							  isEscape := self isEscapeAt: position.
							  isEscape ifTrue: [ stream nextPut: self readEscape ].
							  isEscape ] ] whileTrue ]
]

{ #category : 'reading' }
HTML5SelectorTokenizer >> readNamed [

	| name |
	name := self readName.
	(self at: position) = $( ifFalse: [ ^ self add: #identifier value: name ].
	position := position + 1.
	((HTML5Characters lowercase: name) = 'url' and: [ self isQuoteAhead not ]) ifTrue: [ ^ self readURL ].
	self add: #function value: name
]

{ #category : 'reading' }
HTML5SelectorTokenizer >> readNumber [

	| isSigned isWhole text number |
	isSigned := '+-' includes: (source at: position).
	isSigned ifTrue: [ position := position + 1 ].
	self skipDigits.
	isWhole := true.
	((self at: position) = $. and: [ self isDigit: (self at: position + 1) ]) ifTrue: [
			isWhole := false.
			position := position + 1.
			self skipDigits ].
	self isExponentAhead ifTrue: [
			isWhole := false.
			position := position + 2.
			self skipDigits ].
	text := source copyFrom: start to: position - 1.
	number := isWhole ifTrue: [ (text copyWithout: $+) asInteger ].
	(self isNameAt: position) ifTrue: [ ^ self add: #dimension value: number -> self readName marked: isSigned ].
	(self at: position) = $% ifTrue: [
			position := position + 1.
			^ self add: #percentage value: nil ].
	self add: #number value: number marked: isSigned
]

{ #category : 'reading' }
HTML5SelectorTokenizer >> readString [
	"The end of the text also ends a string. A line end in it makes it bad."

	| quote isBad text |
	quote := source at: position.
	position := position + 1.
	isBad := false.
	text := String streamContents: [ :stream |
			        [ position > source size or: [ isBad or: [ (source at: position) = quote ] ] ] whileFalse: [
					        (self isNewline: (source at: position))
						        ifTrue: [ isBad := true ]
						        ifFalse: [ self readInStringOn: stream ] ] ].
	isBad ifTrue: [ ^ self add: #badString value: nil ].
	position := position + 1 min: source size + 1.
	self add: #string value: text
]

{ #category : 'reading' }
HTML5SelectorTokenizer >> readToken [

	| char |
	char := source at: position.
	(char = $/ and: [ (self at: position + 1) = $* ]) ifTrue: [ ^ self skipComment ].
	(self isSpace: char) ifTrue: [
			self skipSpaces.
			^ self add: #whitespace value: nil ].
	(char = $" or: [ char = $' ]) ifTrue: [ ^ self readString ].
	(char = $# and: [ (self isInNameAt: position + 1) or: [ self isEscapeAt: position + 1 ] ]) ifTrue: [ ^ self readHash ].
	(self isNumberAt: position) ifTrue: [ ^ self readNumber ].
	"A sign of its own, which ends a comment of HTML. No selector has it."
	(char = $- and: [ (self at: position + 1) = $- and: [ (self at: position + 2) = $> ] ]) ifTrue: [
			position := position + 3.
			^ self add: #commentEnd value: nil ].
	(self isNameAt: position) ifTrue: [ ^ self readNamed ].
	position := position + 1.
	self add: #delimiter value: char
]

{ #category : 'reading' }
HTML5SelectorTokenizer >> readURL [
	"No selector takes a url(), so its text is not kept. Only its end matters."

	| isBad |
	isBad := false.
	self skipSpaces.
	[ position > source size or: [ (source at: position) = $) ] ] whileFalse: [
			| char |
			char := source at: position.
			char = $\
				ifTrue: [
						(self isEscapeAt: position)
							ifTrue: [ self readEscape ]
							ifFalse: [
									isBad := true.
									position := position + 1 ] ]
				ifFalse: [
						(self isSpace: char)
							ifTrue: [
									self skipSpaces.
									(position > source size or: [ (source at: position) = $) ]) ifFalse: [ isBad := true ] ]
							ifFalse: [
									('"''(' includes: char) ifTrue: [ isBad := true ].
									position := position + 1 ] ] ].
	position := position + 1 min: source size + 1.
	self
		add: (isBad
				 ifTrue: [ #badURL ]
				 ifFalse: [ #url ])
		value: nil
]

{ #category : 'reading' }
HTML5SelectorTokenizer >> skipComment [
	"A comment without an end goes to the end of the text."

	| end |
	end := source findString: '*/' startingAt: position + 2.
	position := end = 0
		            ifTrue: [ source size + 1 ]
		            ifFalse: [ end + 2 ]
]

{ #category : 'reading' }
HTML5SelectorTokenizer >> skipDigits [

	[ self isDigit: (self at: position) ] whileTrue: [ position := position + 1 ]
]

{ #category : 'reading' }
HTML5SelectorTokenizer >> skipSpaceAfterEscape [
	"One white space ends the number of an escape. A carriage return with a line feed counts as one."

	((self at: position) = CarriageReturn and: [ (self at: position + 1) = LineFeed ]) ifTrue: [ ^ position := position + 2 ].
	(self isSpace: (self at: position)) ifTrue: [ position := position + 1 ]
]

{ #category : 'reading' }
HTML5SelectorTokenizer >> skipSpaces [

	[ self isSpace: (self at: position) ] whileTrue: [ position := position + 1 ]
]

{ #category : 'initialization' }
HTML5SelectorTokenizer >> source: aString [

	source := aString
]

{ #category : 'testing' }
HTML5SelectorTokenizer >> startsName: aCharacter [

	aCharacter ifNil: [ ^ false ].
	^ (aCharacter between: $a and: $z) or: [
			  (aCharacter between: $A and: $Z) or: [
				  aCharacter = $_ or: [ aCharacter = NullCharacter or: [ self class isNameCode: aCharacter asInteger ] ] ] ]
]

{ #category : 'accessing' }
HTML5SelectorTokenizer >> tokens [
	"Answer all tokens. The last one is always the end."

	tokens := OrderedCollection new.
	position := 1.
	[ position <= source size ] whileTrue: [
			start := position.
			self readToken ].
	start := position.
	self add: #end value: nil.
	^ tokens asArray
]
