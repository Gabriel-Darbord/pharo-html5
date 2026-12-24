"
I am the encoding that the standard calls replacement. Its labels are those of old encodings that were used to attack pages, such as iso-2022-kr. I read no byte: any page is one character U+FFFD.
"
Class {
	#name : 'HTML5ReplacementEncoding',
	#superclass : 'HTML5Encoding',
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Encodings',
	#package : 'HTML5',
	#tag : 'Encodings'
}

{ #category : 'decoding' }
HTML5ReplacementEncoding >> decode: aByteArray from: start [
	"Encoding Standard, 14.1.1 replacement decoder"

	^ start > aByteArray size
		  ifTrue: [ '' ]
		  ifFalse: [ String with: ReplacementCharacter ]
]
