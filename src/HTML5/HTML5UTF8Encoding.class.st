"
I am UTF-8. What is wrong in the bytes becomes U+FFFD, once for each longest start of a character, as the standard says.

```smalltalk
((HTML5Encoding named: 'utf-8') decode: #[ 226 130 172 226 130 33 ] from: 1) asArray collect: [ :each | each asInteger ]. ""#(8364 65533 33)""
```
"
Class {
	#name : 'HTML5UTF8Encoding',
	#superclass : 'HTML5Encoding',
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Encodings',
	#package : 'HTML5',
	#tag : 'Encodings'
}

{ #category : 'private' }
HTML5UTF8Encoding >> codeIn: aByteArray at: index length: anInteger [
	"The first byte has fewer bits of the code when there are more bytes."

	| code |
	code := (aByteArray at: index) bitAnd: (16r7F bitShift: anInteger negated).
	1 to: anInteger - 1 do: [ :offset | code := (code bitShift: 6) + ((aByteArray at: index + offset) bitAnd: 16r3F) ].
	^ code
]

{ #category : 'decoding' }
HTML5UTF8Encoding >> decode: aByteArray from: start [

	| first result count index length |
	first := self placeOfNonASCIIIn: aByteArray from: start.
	first > aByteArray size ifTrue: [ ^ (aByteArray copyFrom: start to: aByteArray size) asString ].
	result := WideString new: aByteArray size - start + 1.
	count := first - start.
	1 to: count do: [ :each | result at: each put: (aByteArray at: start + each - 1) asCharacter ].
	index := first.
	[ index <= aByteArray size ] whileTrue: [
			| byte |
			byte := aByteArray at: index.
			count := count + 1.
			byte < 128
				ifTrue: [
						result at: count put: byte asCharacter.
						index := index + 1 ]
				ifFalse: [
						length := self lengthOfSequenceIn: aByteArray at: index.
						result at: count put: (length > 0
								 ifTrue: [ (self codeIn: aByteArray at: index length: length) asCharacter ]
								 ifFalse: [ ReplacementCharacter ]).
						index := index + length abs ] ].
	^ result copyFrom: 1 to: count
]

{ #category : 'private' }
HTML5UTF8Encoding >> lengthOfSequenceIn: aByteArray at: index [
	"Encoding Standard, 8.1.1 UTF-8 decoder: the bytes of one character that is not ASCII. When it is wrong, answer the number of bytes before the wrong one as a negative number: that one is read again."

	| byte lower upper |
	byte := aByteArray at: index.
	(byte < 16rC2 or: [ byte > 16rF4 ]) ifTrue: [ ^ -1 ].
	lower := 16r80.
	upper := 16rBF.
	byte = 16rE0 ifTrue: [ lower := 16rA0 ].
	byte = 16rED ifTrue: [ upper := 16r9F ].
	byte = 16rF0 ifTrue: [ lower := 16r90 ].
	byte = 16rF4 ifTrue: [ upper := 16r8F ].
	1 to: (self numberOfBytesAfter: byte) do: [ :offset |
			(index + offset <= aByteArray size and: [ (aByteArray at: index + offset) between: lower and: upper ]) ifFalse: [
				^ offset negated ].
			lower := 16r80.
			upper := 16rBF ].
	^ (self numberOfBytesAfter: byte) + 1
]

{ #category : 'private' }
HTML5UTF8Encoding >> numberOfBytesAfter: aByte [

	aByte < 16rE0 ifTrue: [ ^ 1 ].
	^ aByte < 16rF0
		  ifTrue: [ 2 ]
		  ifFalse: [ 3 ]
]
