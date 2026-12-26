"
I read a text in JSON, for the facts that a page has in this form. An object is a `Dictionary`, a list is an `Array`, and `null` is nil. A number with a fraction or an exponent stays a text, because no fact needs one. I never make an instance of another class, whatever is in the page.

```smalltalk
(HTML5ArticleJSON read: '{""name"": ""A cat"", ""legs"": [4]}' ifInvalid: [ nil ]) at: 'legs'. ""#(4)""
HTML5ArticleJSON read: '{""name"": }' ifInvalid: [ 'not JSON' ]. ""'not JSON'""
```

I am as strict as a browser: a comma too much or a line end in a string makes the whole text invalid. I also give up when lists and objects are deeper in each other than 200.
"
Class {
	#name : 'HTML5ArticleJSON',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'onError',
		'depth'
	],
	#category : 'HTML5-Article-Facts',
	#package : 'HTML5-Article',
	#tag : 'Facts'
}

{ #category : 'reading' }
HTML5ArticleJSON class >> read: aString ifInvalid: aBlock [

	^ self new read: aString ifInvalid: aBlock
]

{ #category : 'private' }
HTML5ArticleJSON >> controls [

	^ {
		  ($b -> 8).
		  ($f -> 12).
		  ($n -> 10).
		  ($r -> 13).
		  ($t -> 9) } asDictionary
]

{ #category : 'private' }
HTML5ArticleJSON >> fail [

	onError value
]

{ #category : 'private' }
HTML5ArticleJSON >> inside: aBlock [

	| value |
	depth := depth + 1.
	depth > 200 ifTrue: [ self fail ].
	stream next.
	self skipSpace.
	value := aBlock value.
	depth := depth - 1.
	^ value
]

{ #category : 'private' }
HTML5ArticleJSON >> numberFrom: aString [
	"No fact is a number with a fraction or with more than 15 digits, so such a number stays the text that it is."

	| digits |
	(aString isNotEmpty and: [ aString last isDigit and: [ aString first isDigit or: [ aString first == $- ] ] ]) ifFalse: [
		^ self fail ].
	(aString allSatisfy: [ :each | '0123456789+-.eE' includes: each ]) ifFalse: [ ^ self fail ].
	digits := aString first == $-
		          ifTrue: [ aString allButFirst ]
		          ifFalse: [ aString ].
	(digits size > 1 and: [ digits first == $0 and: [ digits second isDigit ] ]) ifTrue: [ ^ self fail ].
	^ (digits size < 16 and: [ digits allSatisfy: [ :each | each isDigit ] ])
		  ifTrue: [ aString asInteger ]
		  ifFalse: [ aString ]
]

{ #category : 'reading' }
HTML5ArticleJSON >> read: aString ifInvalid: aBlock [

	| value |
	stream := aString readStream.
	depth := 0.
	onError := [ ^ aBlock value ].
	value := self readValue.
	stream atEnd ifFalse: [ self fail ].
	^ value
]

{ #category : 'private' }
HTML5ArticleJSON >> readCode [
	"A character after the first 65536 is written as two numbers. Half of one is no character."

	| high low position |
	high := self readFourDigits.
	(high between: 16rD800 and: 16rDFFF) ifFalse: [ ^ high asCharacter ].
	position := stream position.
	(high < 16rDC00 and: [ (stream peekFor: $\) and: [ stream peekFor: $u ] ]) ifTrue: [
			low := self readFourDigits.
			(low between: 16rDC00 and: 16rDFFF) ifTrue: [ ^ ((high - 16rD800) * 1024 + (low - 16rDC00) + 65536) asCharacter ] ].
	stream position: position.
	^ 16rFFFD asCharacter
]

{ #category : 'private' }
HTML5ArticleJSON >> readEscape [

	| next |
	next := stream next ifNil: [ ^ self fail ].
	next == $u ifTrue: [ ^ self readCode ].
	^ (#( $" $\ $/ ) includes: next)
		  ifTrue: [ next ]
		  ifFalse: [ (self controls at: next ifAbsent: [ ^ self fail ]) asCharacter ]
]

{ #category : 'private' }
HTML5ArticleJSON >> readFourDigits [

	^ (1 to: 4) inject: 0 into: [ :sum :index |
			  | digit |
			  digit := (stream next ifNil: [ self fail ]) asUppercase digitValue.
			  (digit between: 0 and: 15) ifFalse: [ self fail ].
			  sum * 16 + digit ]
]

{ #category : 'private' }
HTML5ArticleJSON >> readList [

	| list |
	(stream peekFor: $]) ifTrue: [ ^ #(  ) ].
	list := OrderedCollection new.
	[
		list addLast: self readValue.
		stream peekFor: $, ] whileTrue.
	(stream peekFor: $]) ifFalse: [ self fail ].
	^ list asArray
]

{ #category : 'private' }
HTML5ArticleJSON >> readObject [

	| object key |
	object := Dictionary new.
	(stream peekFor: $}) ifTrue: [ ^ object ].
	[
		self skipSpace.
		stream peek == $" ifFalse: [ self fail ].
		key := self readString.
		self skipSpace.
		(stream peekFor: $:) ifFalse: [ self fail ].
		object at: key put: self readValue.
		stream peekFor: $, ] whileTrue.
	(stream peekFor: $}) ifFalse: [ self fail ].
	^ object
]

{ #category : 'private' }
HTML5ArticleJSON >> readString [

	stream next.
	^ String streamContents: [ :out |
			  | next |
			  [ (next := stream next) == $" ] whileFalse: [
					  (next isNil or: [ next asInteger < 32 ]) ifTrue: [ self fail ].
					  out nextPut: (next == $\
							   ifTrue: [ self readEscape ]
							   ifFalse: [ next ]) ] ]
]

{ #category : 'private' }
HTML5ArticleJSON >> readValue [
	"Read also the white space around the value."

	| first value |
	self skipSpace.
	first := stream peek ifNil: [ ^ self fail ].
	value := first == ${
		         ifTrue: [ self inside: [ self readObject ] ]
		         ifFalse: [
				         first == $[
					         ifTrue: [ self inside: [ self readList ] ]
					         ifFalse: [
							         first == $"
								         ifTrue: [ self readString ]
								         ifFalse: [ self readWordOrNumber ] ] ].
	self skipSpace.
	^ value
]

{ #category : 'private' }
HTML5ArticleJSON >> readWordOrNumber [

	| word |
	word := String streamContents: [ :out |
			        [ stream atEnd or: [ stream peek isAlphaNumeric not and: [ ('+-.' includes: stream peek) not ] ] ] whileFalse: [
				        out nextPut: stream next ] ].
	word = 'true' ifTrue: [ ^ true ].
	word = 'false' ifTrue: [ ^ false ].
	word = 'null' ifTrue: [ ^ nil ].
	^ self numberFrom: word
]

{ #category : 'private' }
HTML5ArticleJSON >> skipSpace [

	[ stream atEnd not and: [ #( 9 10 13 32 ) includes: stream peek asInteger ] ] whileTrue: [ stream next ]
]
