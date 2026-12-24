"
I am a part of a CSS selector. My subclasses are the simple selectors, the compounds of simple selectors without a combinator between them, and the complex selectors.

I tell whether an element matches me (`matches:in:`), what I weigh (`specificity`), and how the standard writes me (`printOn:`).
"
Class {
	#name : 'HTML5SelectorPart',
	#superclass : 'Object',
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Selectors-Syntax',
	#package : 'HTML5-Selectors',
	#tag : 'Syntax'
}

{ #category : 'private' }
HTML5SelectorPart class >> is: aWord aWordOf: aString [
	"Is the word in the text, between white space? A word with a space in it is none."

	| start |
	aWord size = aString size ifTrue: [ ^ aWord = aString and: [ self isWord: aWord ] ].
	start := 0.
	[ (start := aString findString: aWord startingAt: start + 1) = 0 ] whileFalse: [
		(self isWordFrom: start to: start + aWord size - 1 of: aString) ifTrue: [ ^ self isWord: aWord ] ].
	^ false
]

{ #category : 'private - printing' }
HTML5SelectorPart class >> isControl: aCharacter [

	^ aCharacter asInteger < 32 or: [ aCharacter asInteger = 127 ]
]

{ #category : 'private - matching' }
HTML5SelectorPart class >> isSpace: aCharacter [

	^ aCharacter == Space or: [
		  aCharacter == LineFeed or: [ aCharacter == Tab or: [ aCharacter == CarriageReturn or: [ aCharacter == FormFeed ] ] ] ]
]

{ #category : 'private' }
HTML5SelectorPart class >> isWord: aString [

	^ aString isNotEmpty and: [ aString noneSatisfy: [ :each | self isSpace: each ] ]
]

{ #category : 'private - matching' }
HTML5SelectorPart class >> isWordFrom: anInteger to: anotherInteger of: aString [

	^ (anInteger = 1 or: [ self isSpace: (aString at: anInteger - 1) ]) and: [
		  anotherInteger = aString size or: [ self isSpace: (aString at: anotherInteger + 1) ] ]
]

{ #category : 'private - printing' }
HTML5SelectorPart class >> printCodeOf: aCharacter on: aStream [

	aStream
		nextPut: $\;
		nextPutAll: (aCharacter asInteger printStringBase: 16) asLowercase;
		space
]

{ #category : 'printing' }
HTML5SelectorPart class >> printIdentifier: aString on: aStream [
	"The standard form of a name, with an escape for each character that cannot stand in one."

	aString = '-' ifTrue: [ ^ aStream nextPutAll: '\-' ].
	aString withIndexDo: [ :char :index |
			((char between: $0 and: $9) and: [ index = 1 or: [ index = 2 and: [ aString first = $- ] ] ])
				ifTrue: [ self printCodeOf: char on: aStream ]
				ifFalse: [ self printNameCharacter: char on: aStream ] ]
]

{ #category : 'private - printing' }
HTML5SelectorPart class >> printNameCharacter: aCharacter on: aStream [

	(self isControl: aCharacter) ifTrue: [ ^ self printCodeOf: aCharacter on: aStream ].
	(aCharacter asInteger >= 128 or: [ aCharacter isAlphaNumeric or: [ '-_' includes: aCharacter ] ]) ifFalse: [ aStream nextPut: $\ ].
	aStream nextPut: aCharacter
]

{ #category : 'printing' }
HTML5SelectorPart class >> printString: aString on: aStream [
	"The standard form of a string, in double quotes."

	aStream nextPut: $".
	aString do: [ :char |
			(self isControl: char)
				ifTrue: [ self printCodeOf: char on: aStream ]
				ifFalse: [
						('"\' includes: char) ifTrue: [ aStream nextPut: $\ ].
						aStream nextPut: char ] ].
	aStream nextPut: $"
]

{ #category : 'private' }
HTML5SelectorPart >> classWeight [

	^ 1 bitShift: 20
]

{ #category : 'private' }
HTML5SelectorPart >> highestWeightOf: aCollection [

	^ aCollection inject: 0 into: [ :highest :each | highest max: each weight ]
]

{ #category : 'private' }
HTML5SelectorPart >> idWeight [

	^ 1 bitShift: 40
]

{ #category : 'testing' }
HTML5SelectorPart >> isPseudoElement [

	^ false
]

{ #category : 'testing' }
HTML5SelectorPart >> isSilent [
	"Does the text of a compound have the same meaning without me?"

	^ false
]

{ #category : 'testing' }
HTML5SelectorPart >> isType [

	^ false
]

{ #category : 'private - matching' }
HTML5SelectorPart >> matches: anElement in: aSearch [
	"The search knows the tree and what I found out before."

	^ self subclassResponsibility
]

{ #category : 'printing' }
HTML5SelectorPart >> print: aCollection on: aStream [

	aCollection do: [ :each | aStream print: each ] separatedBy: [ aStream nextPutAll: ', ' ]
]

{ #category : 'printing' }
HTML5SelectorPart >> printOn: aStream [
	"The standard form of the text I stand for."

	self subclassResponsibility
]

{ #category : 'accessing' }
HTML5SelectorPart >> specificity [
	"Answer an array of three numbers: the ids, then the classes, attributes and pseudo-classes, then the types and pseudo-elements. The first number that differs decides which selector is stronger."

	| weight |
	weight := self weight.
	^ {
		  (weight bitShift: -40).
		  ((weight bitShift: -20) bitAnd: 16rFFFFF).
		  (weight bitAnd: 16rFFFFF) }
]

{ #category : 'private' }
HTML5SelectorPart >> weight [
	"Answer my specificity in one number, which can be added and compared: twenty bits for each of its last two numbers."

	^ self subclassResponsibility
]
