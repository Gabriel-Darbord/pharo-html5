"
I am the regular expression of a `pattern` attribute. It is one of JavaScript with the flag `v`, and it must match a whole value: https://html.spec.whatwg.org/multipage/input.html#the-pattern-attribute

```smalltalk
(HTML5InputPattern on: '\d{2}:\d{2}') matches: '12:30'. ""true""
(HTML5InputPattern on: '\d{2}:\d{2}') matches: '12:3'. ""false""
HTML5InputPattern on: '(a'. ""nil""
```

The regular expressions of Pharo have another syntax. There, `:name:` sends a message to a character, and a page must not be able to do that.

Each part of the pattern becomes a block. It takes the places where the part can start, as a set of numbers from 0 to the size of the text, and answers the places where it can end. A place is in a set only once, so the time does not double with each character, as it can elsewhere for `(a+)+b`. A count such as `{100000}` ends when no new place comes.

I do not read a reference to a group (`\1`), a name of a group, `(?<=`, `(?<!`, `(?i:`, `\p`, `\q`, a surrogate, and the operators `--` and `&&` in a set. For these, as for an error, I answer nil.
"
Class {
	#name : 'HTML5InputPattern',
	#superclass : 'Object',
	#instVars : [
		'source',
		'position',
		'step',
		'refusal'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Selectors-Matching',
	#package : 'HTML5-Selectors',
	#tag : 'Matching'
}

{ #category : 'instance creation' }
HTML5InputPattern class >> on: aString [
	"Answer nil for a text that I cannot read."

	^ self new read: aString
]

{ #category : 'private' }
HTML5InputPattern >> atEnd [

	^ position > source size
]

{ #category : 'private' }
HTML5InputPattern >> characterWithCode: anInteger [

	(anInteger > 16r10FFFF or: [ anInteger between: 16rD800 and: 16rDFFF ]) ifTrue: [ self refuse ].
	^ Character value: anInteger
]

{ #category : 'testing' }
HTML5InputPattern >> isDigit: aCharacter [

	^ aCharacter between: $0 and: $9
]

{ #category : 'testing' }
HTML5InputPattern >> isSpace: aCharacter [
	"White space and line ends of JavaScript"

	| code |
	code := aCharacter asInteger.
	^ (code between: 9 and: 13) or: [
			  (code between: 16r2000 and: 16r200A) or: [
				  #( 16r20 16rA0 16r1680 16r2028 16r2029 16r202F 16r205F 16r3000 16rFEFF ) includes: code ] ]
]

{ #category : 'testing' }
HTML5InputPattern >> isWordCharacter: aCharacter [

	^ aCharacter = $_ or: [ aCharacter asInteger < 128 and: [ aCharacter isAlphaNumeric ] ]
]

{ #category : 'testing' }
HTML5InputPattern >> isWordEdge: anInteger in: aString [

	^ (anInteger > 0 and: [ self isWordCharacter: (aString at: anInteger) ])
	  ~= (anInteger < aString size and: [ self isWordCharacter: (aString at: anInteger + 1) ])
]

{ #category : 'testing' }
HTML5InputPattern >> matches: aString [

	^ (step value: (Set with: 0) value: aString) includes: aString size
]

{ #category : 'private' }
HTML5InputPattern >> next [

	| char |
	self atEnd ifTrue: [ self refuse ].
	char := source at: position.
	position := position + 1.
	^ char
]

{ #category : 'private' }
HTML5InputPattern >> nextExcept: aString [

	| char |
	char := self next.
	(aString includes: char) ifTrue: [ self refuse ].
	^ char
]

{ #category : 'initialization' }
HTML5InputPattern >> read: aString [

	source := aString.
	position := 1.
	refusal := [ ^ nil ].
	step := self readAlternatives.
	self atEnd ifFalse: [ self refuse ]
]

{ #category : 'reading' }
HTML5InputPattern >> readAlternatives [

	| steps |
	steps := OrderedCollection with: self readSequence.
	[ self skip: '|' ] whileTrue: [ steps add: self readSequence ].
	steps size = 1 ifTrue: [ ^ steps first ].
	^ [ :places :text |
		  | ends |
		  ends := Set new.
		  steps do: [ :each | ends addAll: (each value: places value: text) ].
		  ends ]
]

{ #category : 'reading - assertions' }
HTML5InputPattern >> readAssertion [
	"Answer nil when none is next."

	(self skip: '^') ifTrue: [ ^ self stepWhere: [ :place :text | place = 0 ] ].
	(self skip: '$') ifTrue: [ ^ self stepWhere: [ :place :text | place = text size ] ].
	(self skip: '\b') ifTrue: [ ^ self stepWhere: [ :place :text | self isWordEdge: place in: text ] ].
	(self skip: '\B') ifTrue: [ ^ self stepWhere: [ :place :text | (self isWordEdge: place in: text) not ] ].
	(self skip: '(?=') ifTrue: [ ^ self readLookahead: true ].
	(self skip: '(?!') ifTrue: [ ^ self readLookahead: false ].
	^ nil
]

{ #category : 'reading' }
HTML5InputPattern >> readAtom [

	| test |
	(self skip: '(?:') ifTrue: [ ^ self readGroup ].
	(self skip: '(?') ifTrue: [ self refuse ].
	(self skip: '(') ifTrue: [ ^ self readGroup ].
	test := self readTest.
	^ [ :places :text |
	  places select: [ :place | place < text size and: [ test value: (text at: place + 1) ] ] thenCollect: [ :place | place + 1 ] ]
]

{ #category : 'reading - characters' }
HTML5InputPattern >> readControl [

	| char |
	char := self next.
	(char asInteger < 128 and: [ char isLetter ]) ifFalse: [ self refuse ].
	^ Character value: char asInteger \\ 32
]

{ #category : 'reading - repeats' }
HTML5InputPattern >> readCount [

	| start |
	start := position.
	[ self atEnd not and: [ self isDigit: (source at: position) ] ] whileTrue: [ position := position + 1 ].
	start = position ifTrue: [ self refuse ].
	^ (source copyFrom: start to: position - 1) asInteger
]

{ #category : 'reading - characters' }
HTML5InputPattern >> readEscapeAllowing: aString [
	"I am after the backslash. Answer the character. The argument has more signs that can stand for themselves."

	| char control |
	char := self next.
	('^$\.*+?()[]{}|/' , aString includes: char) ifTrue: [ ^ char ].
	control := 'tnvfr' indexOf: char.
	control > 0 ifTrue: [ ^ Character value: control + 8 ].
	char = $0 ifTrue: [
			(self atEnd not and: [ self isDigit: (source at: position) ]) ifTrue: [ self refuse ].
			^ NullCharacter ].
	char = $c ifTrue: [ ^ self readControl ].
	char = $x ifTrue: [ ^ self characterWithCode: (self readHexadecimal: 2) ].
	char = $u ifTrue: [
			^ self characterWithCode: ((self skip: '{')
					   ifTrue: [ self readHexadecimalToBrace ]
					   ifFalse: [ self readHexadecimal: 4 ]) ].
	self refuse
]

{ #category : 'reading' }
HTML5InputPattern >> readGroup [
	"I am after the start of the group."

	| group |
	group := self readAlternatives.
	(self skip: ')') ifFalse: [ self refuse ].
	^ group
]

{ #category : 'reading - characters' }
HTML5InputPattern >> readHexadecimal: anInteger [
	"The argument is the number of digits."

	^ (1 to: anInteger) inject: 0 into: [ :code :index | code * 16 + self readHexadecimalDigit ]
]

{ #category : 'reading - characters' }
HTML5InputPattern >> readHexadecimalDigit [

	| digit |
	digit := '0123456789abcdef' indexOf: (HTML5Characters lowercase: self next asString) first.
	digit = 0 ifTrue: [ self refuse ].
	^ digit - 1
]

{ #category : 'reading - characters' }
HTML5InputPattern >> readHexadecimalToBrace [

	| code |
	code := self readHexadecimalDigit.
	[ self skip: '}' ] whileFalse: [ code := code * 16 + self readHexadecimalDigit min: 16r110000 ].
	^ code
]

{ #category : 'reading - characters' }
HTML5InputPattern >> readKind [
	"Answer nil when no escape for many characters is next, such as that for the digits."

	(self skip: '\d') ifTrue: [ ^ [ :char | self isDigit: char ] ].
	(self skip: '\D') ifTrue: [ ^ [ :char | (self isDigit: char) not ] ].
	(self skip: '\w') ifTrue: [ ^ [ :char | self isWordCharacter: char ] ].
	(self skip: '\W') ifTrue: [ ^ [ :char | (self isWordCharacter: char) not ] ].
	(self skip: '\s') ifTrue: [ ^ [ :char | self isSpace: char ] ].
	(self skip: '\S') ifTrue: [ ^ [ :char | (self isSpace: char) not ] ].
	^ nil
]

{ #category : 'reading - repeats' }
HTML5InputPattern >> readLimits [
	"Answer how often the part before can come, at least and at most. The second is nil for no limit. Answer nil when there is no repeat."

	| min max |
	(self skip: '*') ifTrue: [ ^ #( 0 nil ) ].
	(self skip: '+') ifTrue: [ ^ #( 1 nil ) ].
	(self skip: '?') ifTrue: [ ^ #( 0 1 ) ].
	(self skip: '{') ifFalse: [ ^ nil ].
	min := max := self readCount.
	(self skip: ',') ifTrue: [ max := (self atEnd not and: [ (source at: position) = $} ]) ifFalse: [ self readCount ] ].
	(self skip: '}') ifFalse: [ self refuse ].
	(max isNotNil and: [ max < min ]) ifTrue: [ self refuse ].
	^ {
		  min.
		  max }
]

{ #category : 'reading - assertions' }
HTML5InputPattern >> readLookahead: aBoolean [

	| ahead |
	ahead := self readGroup.
	^ self stepWhere: [ :place :text | (ahead value: (Set with: place) value: text) isEmpty ~= aBoolean ]
]

{ #category : 'reading' }
HTML5InputPattern >> readPiece [
	"Nothing can repeat an assertion."

	^ self readAssertion ifNil: [ self readRepeatOf: self readAtom ]
]

{ #category : 'reading - repeats' }
HTML5InputPattern >> readRepeatOf: aBlock [
	"A question mark after the repeat asks for the shortest text. For a whole value, this changes nothing."

	| limits |
	limits := self readLimits ifNil: [ ^ aBlock ].
	self skip: '?'.
	^ [ :places :text |
		  self
			  repeat: [ :starts | aBlock value: starts value: text ]
			  from: places
			  min: limits first
			  max: limits second ]
]

{ #category : 'reading' }
HTML5InputPattern >> readSequence [

	| steps |
	steps := OrderedCollection new.
	[ self atEnd or: [ '|)' includes: (source at: position) ] ] whileFalse: [ steps add: self readPiece ].
	^ [ :places :text | steps inject: places into: [ :starts :each | each value: starts value: text ] ]
]

{ #category : 'reading - sets' }
HTML5InputPattern >> readSet [
	"I am after the opening bracket."

	| isNegated tests |
	isNegated := self skip: '^'.
	tests := OrderedCollection new.
	[ self skip: ']' ] whileFalse: [ tests add: self readSetPart ].
	^ [ :char | (tests anySatisfy: [ :each | each value: char ]) ~= isNegated ]
]

{ #category : 'reading - sets' }
HTML5InputPattern >> readSetCharacter [
	"In a set, some signs have no meaning yet when they stand twice."

	| char |
	(self skip: '\b') ifTrue: [ ^ Character backspace ].
	(self skip: '\') ifTrue: [ ^ self readEscapeAllowing: '&-!#%,:;<=>@`~' ].
	char := self nextExcept: '()[]{}/-|'.
	(('&!#$%*+,.:;<=>?@^`~' includes: char) and: [ self skip: char asString ]) ifTrue: [ self refuse ].
	^ char
]

{ #category : 'reading - sets' }
HTML5InputPattern >> readSetPart [

	| first last |
	(self skip: '[') ifTrue: [ ^ self readSet ].
	self readKind ifNotNil: [ :kind | ^ kind ].
	first := last := self readSetCharacter.
	(self skip: '-') ifTrue: [ last := self readSetCharacter ].
	first > last ifTrue: [ self refuse ].
	^ [ :char | char between: first and: last ]
]

{ #category : 'reading - characters' }
HTML5InputPattern >> readTest [
	"Answer a block that says whether a character is right."

	| wanted |
	(self skip: '.') ifTrue: [ ^ [ :char | (#( 10 13 16r2028 16r2029 ) includes: char asInteger) not ] ].
	(self skip: '[') ifTrue: [ ^ self readSet ].
	self readKind ifNotNil: [ :kind | ^ kind ].
	wanted := (self skip: '\')
		          ifTrue: [ self readEscapeAllowing: '' ]
		          ifFalse: [ self nextExcept: '*+?{}[]()|' ].
	^ [ :char | char = wanted ]
]

{ #category : 'private' }
HTML5InputPattern >> refuse [
	"Leave the method read:, which then answers nil."

	refusal value
]

{ #category : 'private' }
HTML5InputPattern >> repeat: aBlock from: aSet min: min max: max [
	"A step that changes nothing will never change anything. After the minimum, only new places can lead to new ones."

	| places before all count |
	places := aSet.
	count := 0.
	[ count < min and: [ places ~= before ] ] whileTrue: [
			before := places.
			places := aBlock value: places.
			count := count + 1 ].
	all := places copy.
	count := min.
	[ places isEmpty or: [ count = max ] ] whileFalse: [
			places := (aBlock value: places) reject: [ :each | all includes: each ].
			all addAll: places.
			count := count + 1 ].
	^ all
]

{ #category : 'private' }
HTML5InputPattern >> skip: aString [
	"Go over the text when it is next. Answer whether it was."

	(source size - position + 1 >= aString size and: [
		 (1 to: aString size) allSatisfy: [ :index | (source at: position + index - 1) = (aString at: index) ] ]) ifFalse: [ ^ false ].
	position := position + aString size.
	^ true
]

{ #category : 'private' }
HTML5InputPattern >> stepWhere: aBlock [

	^ [ :places :text | places select: [ :place | aBlock value: place value: text ] ]
]
