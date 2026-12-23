"
I am an encoding with one byte for each character. The first 128 are those of ASCII, and I have the characters of the others.

```smalltalk
(HTML5Encoding named: 'koi8-r') decode: #[ 240 210 201 215 197 212 ] from: 1. ""'Привет'""
```
"
Class {
	#name : 'HTML5SingleByteEncoding',
	#superclass : 'HTML5Encoding',
	#instVars : [
		'characters'
	],
	#category : 'HTML5-Encodings',
	#package : 'HTML5',
	#tag : 'Encodings'
}

{ #category : 'initialization' }
HTML5SingleByteEncoding >> characters: anArray [
	"Those of the bytes from 128 to 255."

	characters := anArray
]

{ #category : 'private' }
HTML5SingleByteEncoding >> decode: aByteArray [

	| result isWide |
	isWide := aByteArray anySatisfy: [ :byte | byte > 127 and: [ (characters at: byte - 127) asInteger > 255 ] ].
	result := (isWide
		           ifTrue: [ WideString ]
		           ifFalse: [ ByteString ]) new: aByteArray size.
	1 to: aByteArray size do: [ :index |
			| byte |
			byte := aByteArray at: index.
			result at: index put: (byte > 127
					 ifTrue: [ characters at: byte - 127 ]
					 ifFalse: [ byte asCharacter ]) ].
	^ result
]

{ #category : 'decoding' }
HTML5SingleByteEncoding >> decode: aByteArray from: start [

	| result |
	result := aByteArray copyFrom: start to: aByteArray size.
	^ (self placeOfNonASCIIIn: aByteArray from: start) > aByteArray size
		  ifTrue: [ result asString ]
		  ifFalse: [ self decode: result ]
]
