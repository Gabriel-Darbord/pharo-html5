"
I am an encoding of the standard whose decoder is not loaded: one of Chinese, Japanese and Korean pages, with several bytes for a character. The group `EastAsian` of the baseline brings these decoders, and then HTML5Encoding class>>#named: answers another object.

To decode with me signals `HTML5UnsupportedEncoding`, which says what to load:

```smalltalk
| encoding |
encoding := HTML5MissingEncoding new name: 'Shift_JIS'; yourself.
[ encoding decode: #[ 65 ] from: 1 ]
	on: HTML5UnsupportedEncoding
	do: [ :error | error encoding name ]. ""'Shift_JIS'""
```
"
Class {
	#name : 'HTML5MissingEncoding',
	#superclass : 'HTML5Encoding',
	#category : 'HTML5-Encodings',
	#package : 'HTML5',
	#tag : 'Encodings'
}

{ #category : 'decoding' }
HTML5MissingEncoding >> decode: aByteArray from: start [

	^ HTML5UnsupportedEncoding new
		  encoding: self;
		  signal
]
