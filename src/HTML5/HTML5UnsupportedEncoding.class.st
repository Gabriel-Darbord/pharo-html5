"
I am signalled for a page in an encoding whose decoder is not loaded. My `encoding` has the name, and my text says what to load. A program that decodes the page itself gives the string to `HTML5Parser>>parse:`.
"
Class {
	#name : 'HTML5UnsupportedEncoding',
	#superclass : 'Error',
	#instVars : [
		'encoding'
	],
	#category : 'HTML5-Encodings',
	#package : 'HTML5',
	#tag : 'Encodings'
}

{ #category : 'accessing' }
HTML5UnsupportedEncoding >> encoding [

	^ encoding
]

{ #category : 'accessing' }
HTML5UnsupportedEncoding >> encoding: anHTML5Encoding [

	encoding := anHTML5Encoding
]

{ #category : 'accessing' }
HTML5UnsupportedEncoding >> messageText [

	^ 'The page is in ' , encoding name
	  , '. To read it, load the group EastAsian of BaselineOfHTML5: it has the decoders for Chinese, Japanese and Korean pages'
]
