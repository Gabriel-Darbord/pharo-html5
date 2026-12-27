"
I sort characters as CommonMark does to decide where emphasis starts and ends: `#space`, `#punctuation` or `#letter` for all others.

```smalltalk
HTML5CharacterKind of: $a. ""#letter""
HTML5CharacterKind of: $*. ""#punctuation""
HTML5CharacterKind of: (Character value: 16rA0). ""#space""
HTML5CharacterKind of: (Character value: 16r20AC). ""#doubtful""
```

Of some characters the programs that read Markdown think differently. CommonMark 0.31 counts symbols such as the euro sign as punctuation, and older versions, such as the one of GitHub, do not. These are `#doubtful`: what we write must be right for both.
"
Class {
	#name : 'HTML5CharacterKind',
	#superclass : 'Object',
	#category : 'HTML5-Markdown-Inlines',
	#package : 'HTML5-Markdown',
	#tag : 'Inlines'
}

{ #category : 'testing' }
HTML5CharacterKind class >> isBlankCode: anInteger [
	"The spaces of Unicode, and some characters that programs in JavaScript take for one."

	anInteger < 16rA0 ifTrue: [ ^ false ].
	^ anInteger = 16rA0 or: [
			  anInteger = 16r1680 or: [
				  (anInteger between: 16r2000 and: 16r200A) or: [ #( 16r2028 16r2029 16r202F 16r205F 16r3000 16rFEFF ) includes: anInteger ] ] ]
]

{ #category : 'testing' }
HTML5CharacterKind class >> isPunctuation: aCharacter [
	"The general categories of Unicode that start with P."

	^ aCharacter isOtherPunctuation or: [
			  aCharacter isDashPunctuation or: [
					  aCharacter isOpenPunctuation or: [
							  aCharacter isClosePunctuation or: [
								  aCharacter isInitialQuote or: [ aCharacter isFinalQuote or: [ aCharacter isConnectorPunctuation ] ] ] ] ] ]
]

{ #category : 'testing' }
HTML5CharacterKind class >> isSign: aCharacter [
	"Answer whether this is ASCII punctuation, the characters that a backslash can stand before."

	| code |
	code := aCharacter asInteger.
	^ (code between: 33 and: 47) or: [
		  (code between: 58 and: 64) or: [ (code between: 91 and: 96) or: [ code between: 123 and: 126 ] ] ]
]

{ #category : 'accessing' }
HTML5CharacterKind class >> of: aCharacter [
	"Characters that this Pharo does not know may be known to the reader, so they are doubtful too."

	| code |
	code := aCharacter asInteger.
	code < 128 ifTrue: [ ^ self ofASCII: aCharacter ].
	(self isBlankCode: code) ifTrue: [ ^ #space ].
	(aCharacter isLetter or: [
		 aCharacter isDecimalDigit or: [ aCharacter isNonspacingMark or: [ aCharacter isSpacingCombiningMark ] ] ]) ifTrue: [ ^ #letter ].
	^ (code < 65536 and: [ self isPunctuation: aCharacter ])
		  ifTrue: [ #punctuation ]
		  ifFalse: [ #doubtful ]
]

{ #category : 'private' }
HTML5CharacterKind class >> ofASCII: aCharacter [

	aCharacter isAlphaNumeric ifTrue: [ ^ #letter ].
	(aCharacter asInteger = 32 or: [ aCharacter asInteger between: 9 and: 13 ]) ifTrue: [ ^ #space ].
	^ (self isSign: aCharacter)
		  ifTrue: [ #punctuation ]
		  ifFalse: [ #doubtful ]
]
