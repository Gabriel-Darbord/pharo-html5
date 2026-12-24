"
I am an encoding of the standard that this package has no decoder for: those of Chinese, Japanese and Korean pages with several bytes for a character. To decode with me signals `HTML5UnsupportedEncoding`.

```smalltalk
[ HTML5Parser parseBytes: '<p>1' asByteArray charset: 'Shift_JIS' ]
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
