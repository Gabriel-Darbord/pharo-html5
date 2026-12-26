"
I write the name of a host with letters of any script in the letters of ASCII, as RFC 3492 says.

```smalltalk
HTML5ArticlePunycode encode: 'bücher'. ""'xn--bcher-kva'""
HTML5ArticlePunycode encode: 'books'. ""'books'""
```
"
Class {
	#name : 'HTML5ArticlePunycode',
	#superclass : 'Object',
	#instVars : [
		'bias',
		'isFirst',
		'stream'
	],
	#category : 'HTML5-Article-Addresses',
	#package : 'HTML5-Article',
	#tag : 'Addresses'
}

{ #category : 'converting' }
HTML5ArticlePunycode class >> encode: aString [
	"Answer the name of one part of a host."

	^ (aString allSatisfy: [ :each | each asInteger < 128 ])
		  ifTrue: [ aString ]
		  ifFalse: [ 'xn--' , (self new digitsFor: aString) ]
]

{ #category : 'private' }
HTML5ArticlePunycode >> adaptTo: aNumber count: aCount [

	| delta k |
	delta := aNumber // (isFirst
		          ifTrue: [ 700 ]
		          ifFalse: [ 2 ]).
	isFirst := false.
	delta := delta + (delta // aCount).
	k := 0.
	[ delta > 455 ] whileTrue: [
			delta := delta // 35.
			k := k + 36 ].
	bias := k + (36 * delta // (delta + 38))
]

{ #category : 'converting' }
HTML5ArticlePunycode >> digitsFor: aString [
	"The letters of ASCII come first. Then each other letter, from the lowest code to the highest, is a number that says how far it is from the one before it."

	| codes basic done last delta |
	codes := aString asArray collect: [ :each | each asInteger ].
	basic := aString select: [ :each | each asInteger < 128 ].
	stream := WriteStream on: String new.
	stream nextPutAll: basic.
	basic isEmpty ifFalse: [ stream nextPut: $- ].
	done := basic size.
	last := 128.
	delta := 0.
	bias := 72.
	isFirst := true.
	(codes select: [ :each | each >= 128 ]) asSet sorted do: [ :code |
			delta := delta + ((code - last) * (done + 1)).
			codes do: [ :each |
					each < code ifTrue: [ delta := delta + 1 ].
					each = code ifTrue: [
							self write: delta.
							done := done + 1.
							self adaptTo: delta count: done.
							delta := 0 ] ].
			delta := delta + 1.
			last := code + 1 ].
	^ stream contents
]

{ #category : 'private' }
HTML5ArticlePunycode >> write: aNumber [
	"The digits of a number are a to z and 0 to 9, the lowest one first."

	| number k threshold |
	number := aNumber.
	k := 36.
	[ number < (threshold := k - bias min: 26 max: 1) ] whileFalse: [
			self writeDigit: threshold + (number - threshold \\ (36 - threshold)).
			number := number - threshold // (36 - threshold).
			k := k + 36 ].
	self writeDigit: number
]

{ #category : 'private' }
HTML5ArticlePunycode >> writeDigit: aNumber [

	stream nextPut: ('abcdefghijklmnopqrstuvwxyz0123456789' at: aNumber + 1)
]
