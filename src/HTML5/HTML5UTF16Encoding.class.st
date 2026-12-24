"
I am UTF-16BE or UTF-16LE. A half of a pair without the other half becomes U+FFFD.

```smalltalk
(HTML5Encoding named: 'utf-16') decode: #[ 72 0 105 0 ] from: 1. ""'Hi'""
```
"
Class {
	#name : 'HTML5UTF16Encoding',
	#superclass : 'HTML5Encoding',
	#instVars : [
		'isBigEndian'
	],
	#category : 'HTML5-Encodings',
	#package : 'HTML5',
	#tag : 'Encodings'
}

{ #category : 'accessing' }
HTML5UTF16Encoding >> declared [

	^ HTML5Encoding named: 'utf-8'
]

{ #category : 'decoding' }
HTML5UTF16Encoding >> decode: aByteArray from: start [
	"Encoding Standard, 14.2.1 shared UTF-16 decoder. An odd byte at the end is wrong too, and gives one U+FFFD together with the first half of a pair before it."

	| result count index last |
	result := WideString new: aByteArray size - start + 2 // 2.
	count := 0.
	index := start.
	last := aByteArray size.
	[ index <= last ] whileTrue: [
			| unit next |
			unit := self unitIn: aByteArray at: index.
			index := index + 2.
			(unit between: 16rD800 and: 16rDFFF) ifTrue: [
					next := self unitIn: aByteArray at: index.
					(unit < 16rDC00 and: [ index = last ]) ifTrue: [ index := index + 1 ].
					unit := (unit < 16rDC00 and: [ next between: 16rDC00 and: 16rDFFF ])
						        ifTrue: [
								        index := index + 2.
								        (unit - 16rD800 bitShift: 10) + (next - 16rDC00) + 16r10000 ]
						        ifFalse: [ 16rFFFD ] ].
			result at: (count := count + 1) put: unit asCharacter ].
	^ result copyFrom: 1 to: count
]

{ #category : 'initialization' }
HTML5UTF16Encoding >> isBigEndian: aBoolean [

	isBigEndian := aBoolean
]

{ #category : 'testing' }
HTML5UTF16Encoding >> isUTF16 [

	^ true
]

{ #category : 'private' }
HTML5UTF16Encoding >> unitIn: aByteArray at: index [
	"Answer U+FFFD when there are not two bytes."

	index < aByteArray size ifFalse: [ ^ 16rFFFD ].
	^ isBigEndian
		  ifTrue: [ ((aByteArray at: index) bitShift: 8) + (aByteArray at: index + 1) ]
		  ifFalse: [ ((aByteArray at: index + 1) bitShift: 8) + (aByteArray at: index) ]
]
