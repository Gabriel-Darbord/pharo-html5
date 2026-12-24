"
I am x-user-defined: the bytes above ASCII become the characters from U+F780 on, so that a program can get the bytes back. A page that names me in a `meta` element gets windows-1252.
"
Class {
	#name : 'HTML5UserDefinedEncoding',
	#superclass : 'HTML5Encoding',
	#category : 'HTML5-Encodings',
	#package : 'HTML5',
	#tag : 'Encodings'
}

{ #category : 'accessing' }
HTML5UserDefinedEncoding >> declared [

	^ HTML5Encoding named: 'windows-1252'
]

{ #category : 'decoding' }
HTML5UserDefinedEncoding >> decode: aByteArray from: start [
	"Encoding Standard, 14.5.1 x-user-defined decoder"

	^ (aByteArray copyFrom: start to: aByteArray size)
		  collect: [ :byte |
				  (byte < 128
					   ifTrue: [ byte ]
					   ifFalse: [ 16rF780 + byte - 128 ]) asCharacter ]
		  as: WideString
]
