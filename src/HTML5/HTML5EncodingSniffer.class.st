"
I find the encoding of a page from its bytes, by 13.2.3.2 Determining the character encoding. The first of these decides:

1. A byte order mark.
2. What the server said.
3. A `meta` element or an XML declaration in the first 1024 bytes, see `HTML5EncodingPrescan`.
4. The default, which is windows-1252.

```smalltalk
| sniffer |
sniffer := HTML5EncodingSniffer on: '<meta charset=greek>' asByteArray.
sniffer encoding name. ""'ISO-8859-7'""
sniffer isCertain. ""false""
```

The first two are certain. After one of the others, a `meta` element that the parser finds later can still change the encoding.
"
Class {
	#name : 'HTML5EncodingSniffer',
	#superclass : 'Object',
	#instVars : [
		'bytes',
		'mark',
		'encoding',
		'isCertain'
	],
	#category : 'HTML5-Encodings',
	#package : 'HTML5',
	#tag : 'Encodings'
}

{ #category : 'instance creation' }
HTML5EncodingSniffer class >> on: aByteArray [

	^ self on: aByteArray charset: nil default: 'windows-1252'
]

{ #category : 'instance creation' }
HTML5EncodingSniffer class >> on: aByteArray charset: aLabelOrNil default: aLabel [
	"The first label is what the server said. It does not count when no encoding has it."

	^ self new
		  bytes: aByteArray charset: aLabelOrNil default: aLabel;
		  yourself
]

{ #category : 'initialization' }
HTML5EncodingSniffer >> bytes: aByteArray charset: aLabelOrNil default: aLabel [

	bytes := aByteArray.
	mark := self findMark.
	isCertain := true.
	mark ifNotNil: [ ^ encoding := HTML5Encoding named: mark value ].
	encoding := aLabelOrNil ifNotNil: [ HTML5Encoding named: aLabelOrNil ].
	encoding ifNotNil: [ ^ self ].
	isCertain := false.
	encoding := (HTML5EncodingPrescan on: bytes) encoding ifNil: [ HTML5Encoding named: aLabel ]
]

{ #category : 'accessing' }
HTML5EncodingSniffer >> encoding [

	^ encoding
]

{ #category : 'private' }
HTML5EncodingSniffer >> findMark [
	"Encoding Standard, BOM sniff. Answer the byte order mark with the label of its encoding, or nil."

	^ {
		  (#[ 16rEF 16rBB 16rBF ] -> 'utf-8').
		  (#[ 16rFE 16rFF ] -> 'utf-16be').
		  (#[ 16rFF 16rFE ] -> 'utf-16le') } detect: [ :each | bytes beginsWith: each key ] ifNone: [ nil ]
]

{ #category : 'testing' }
HTML5EncodingSniffer >> isCertain [
	"Answer whether a meta element that comes later does not count."

	^ isCertain or: [ encoding isUTF16 ]
]

{ #category : 'decoding' }
HTML5EncodingSniffer >> textIn: anHTML5Encoding [
	"Answer the text without its byte order mark."

	^ anHTML5Encoding decode: bytes from: (mark ifNil: [ 1 ] ifNotNil: [ mark key size + 1 ])
]
