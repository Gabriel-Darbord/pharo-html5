"
I am signalled for a page in an encoding that this package cannot decode. My `encoding` has the name. A program that can decode the page itself gives the string to `HTML5Parser>>parse:`.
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

	^ 'The page is in ' , encoding name , ', and this package has no decoder for it'
]
