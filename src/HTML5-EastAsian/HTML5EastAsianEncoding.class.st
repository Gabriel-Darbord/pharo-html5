"
I am an encoding of Chinese, Japanese or Korean pages, with several bytes for a character. The project pharo-encoding (https://github.com/Gabriel-Darbord/pharo-encoding) decodes for me.

```smalltalk
| encoding |
encoding := HTML5Encoding named: 'sjis'.
encoding name. ""'Shift_JIS'""
encoding decode: #[ 147 250 150 123 ] from: 1. ""'日本'""
(HTML5Parser parseBytes: #[ 60 112 62 176 161 ] charset: 'euc-kr') body text. ""'가'""
```

When my package is loaded, HTML5Encoding class>>#named: answers me and not an HTML5MissingEncoding. Nothing else changes for the parser.

The tables of an encoding are made for the first page that needs them, and stay in memory. `TextEncoding releaseTables` lets them go.
"
Class {
	#name : 'HTML5EastAsianEncoding',
	#superclass : 'HTML5Encoding',
	#category : 'HTML5-EastAsian',
	#package : 'HTML5-EastAsian'
}

{ #category : 'testing' }
HTML5EastAsianEncoding class >> canDecode: aName [

	^ #( 'GBK' 'gb18030' 'Big5' 'EUC-JP' 'ISO-2022-JP' 'Shift_JIS' 'EUC-KR' ) includes: aName
]

{ #category : 'decoding' }
HTML5EastAsianEncoding >> decode: aByteArray from: start [
	"The sniffer has read the byte order mark, so the decoder must not look for one."

	| bytes |
	bytes := start = 1
		         ifTrue: [ aByteArray ]
		         ifFalse: [ aByteArray allButFirst: start - 1 ].
	^ (TextEncoding named: name) newDecoder
		  keepByteOrderMark;
		  decodeAll: bytes
]
