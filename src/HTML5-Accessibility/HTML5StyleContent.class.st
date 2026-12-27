"
I am a value of the property `content`, which adds a text before or after an element.

```smalltalk
| link content |
link := (HTML5Parser parse: '<a title=Home>') firstElementNamed: 'a'.
content := HTML5StyleReader new readContent: '""Go to "" attr(title)'.
content isRight. ""true""
content textFor: link. ""'Go to Home'""
(HTML5StyleReader new readContent: 'url(a.png) / ""House""') textFor: link. ""'House'""
(HTML5StyleReader new readContent: '""Go"" 5px') isRight. ""false""
```

The rules for the value are in https://www.w3.org/TR/css-content-3/#content-property and those for `attr()` in https://www.w3.org/TR/css-values-5/#attr-notation. The text after a slash is for screen readers, and it stands in the place of all before it.

I have the tokens, and for each one that opens a bracket the place of the token that closes it. For an element, I make parts of them. A part is an association of its kind and its text:

- `#text` has the text of a string or of an attribute.
- `#number` is a counter with ordinary numbers. Only a browser knows the number.
- `#counter` is any other counter, and `#quote` a quotation mark. Only a browser knows the text.
- `#unknown` is a value that only a browser knows, such as an `env()`. It can also be a wrong one.
- `#picture` adds no text, and `#slash` is the slash.
- `#wrong` makes the whole value wrong.
"
Class {
	#name : 'HTML5StyleContent',
	#superclass : 'Object',
	#instVars : [
		'tokens',
		'closers'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'testing' }
HTML5StyleContent >> areRight: someParts [
	"Before a slash there can be texts and pictures, and after it only texts. Something must be on both sides."

	| kinds slash |
	kinds := someParts collect: [ :each | each key ].
	(kinds isEmpty or: [ kinds includes: #wrong ]) ifTrue: [ ^ false ].
	slash := kinds indexOf: #slash.
	slash = 0 ifTrue: [ ^ true ].
	^ slash > 1 and: [
		  slash < kinds size and: [ (kinds allButFirst: slash) allSatisfy: [ :each | #( #text #number #counter ) includes: each ] ] ]
]

{ #category : 'private' }
HTML5StyleContent >> argumentsAt: anInteger [
	"Answer for each argument of the function the places of its tokens."

	^ (self placesFrom: anInteger + 1 to: (closers at: anInteger) - 1) splitOn: [ :each | (tokens at: each) isDelimiter: $, ]
]

{ #category : 'private' }
HTML5StyleContent >> attributeAt: anInteger for: anElement [
	"At this place is an attr(). When the attribute is missing or has another type, the text after the comma counts. Without a comma, it is empty, and with a type it is wrong."

	| head name type found comma |
	head := self headAt: anInteger.
	name := self nameIn: head.
	name size > 1 ifTrue: [ ^ { (#unknown -> nil) } ].
	type := self typeIn: head.
	found := anElement attributeAt: (anElement isHTML
			          ifTrue: [ HTML5Characters lowercase: name first value ]
			          ifFalse: [ name first value ]).
	found ifNotNil: [ found := type ifNil: [ #text -> found ] ifNotNil: [ type read: found ] ].
	found ifNotNil: [ ^ { found } ].
	comma := self commaAfter: anInteger.
	comma < (closers at: anInteger) ifTrue: [ ^ self partsFrom: comma + 1 to: (closers at: anInteger) - 1 for: anElement ].
	^ { (type ifNil: [ #text -> '' ] ifNotNil: [ #wrong -> nil ]) }
]

{ #category : 'private' }
HTML5StyleContent >> commaAfter: anInteger [
	"Answer the place of the first comma in the brackets that open here, or that of the end of the brackets."

	| close |
	close := closers at: anInteger.
	^ (self placesFrom: anInteger + 1 to: close - 1) detect: [ :each | (tokens at: each) isDelimiter: $, ] ifNone: [ close ]
]

{ #category : 'accessing' }
HTML5StyleContent >> components [
	"Answer the tokens of each part that is in no brackets, without the spaces between them. A function has all tokens up to its closing bracket."

	^ (self placesFrom: 1 to: tokens size - 1) collect: [ :each | tokens copyFrom: each to: ((closers at: each) ifNil: [ each ]) ]
]

{ #category : 'private' }
HTML5StyleContent >> counterAt: anInteger [
	"In the brackets there is the name of the counter, for counters() a string to put between the numbers, and perhaps the way to write the numbers. With the word none, a browser writes nothing."

	| arguments size style |
	arguments := self argumentsAt: anInteger.
	size := (self functionAt: anInteger) = 'counter'
		        ifTrue: [ 1 ]
		        ifFalse: [ 2 ].
	((arguments size between: size and: size + 1) and: [ arguments allSatisfy: [ :each | each size = 1 ] ]) ifFalse: [
		^ #wrong -> nil ].
	(self isName: arguments first first) ifFalse: [ ^ #wrong -> nil ].
	(size = 2 and: [ (tokens at: arguments second first) type ~~ #string ]) ifTrue: [ ^ #wrong -> nil ].
	arguments size = size ifTrue: [ ^ (self kindOfCounter: arguments) -> nil ].
	style := arguments last first.
	(self wordAt: style) = 'none' ifTrue: [ ^ #text -> '' ].
	(self wordAt: style) = 'decimal' ifTrue: [ ^ (self kindOfCounter: arguments) -> nil ].
	^ ((self isName: style) or: [ (self functionAt: style) = 'symbols' ])
		  ifTrue: [ #counter -> nil ]
		  ifFalse: [ #wrong -> nil ]
]

{ #category : 'private' }
HTML5StyleContent >> functionAt: anInteger [
	"Answer its name in lowercase, or nil when there is another token."

	| token |
	token := tokens at: anInteger.
	^ token type == #function ifTrue: [ HTML5Characters lowercase: token value ]
]

{ #category : 'testing' }
HTML5StyleContent >> hasReferenceAt: anInteger [
	"Is the function here, or one in its brackets, an attr() or an env()?"

	^ (anInteger to: (closers at: anInteger)) anySatisfy: [ :each | self isReference: each ]
]

{ #category : 'private' }
HTML5StyleContent >> headAt: anInteger [
	"Answer the tokens before the first comma in the brackets that open here, without the spaces around them."

	| start stop |
	start := anInteger + 1.
	stop := (self commaAfter: anInteger) - 1.
	[ start <= stop and: [ (tokens at: start) type == #whitespace ] ] whileTrue: [ start := start + 1 ].
	[ start <= stop and: [ (tokens at: stop) type == #whitespace ] ] whileTrue: [ stop := stop - 1 ].
	^ tokens copyFrom: start to: stop
]

{ #category : 'testing' }
HTML5StyleContent >> isName: anInteger [
	"Can an author give this name to a counter?"

	| word |
	word := self wordAt: anInteger.
	^ word isNotNil and: [ (HTML5StyleDeclaration wordsForAll , #( 'none' 'default' ) includes: word) not ]
]

{ #category : 'testing' }
HTML5StyleContent >> isNothing [

	| places |
	places := self placesFrom: 1 to: tokens size - 1.
	^ places size = 1 and: [ #( 'none' 'normal' ) includes: (self wordAt: places first) ]
]

{ #category : 'testing' }
HTML5StyleContent >> isReference: anInteger [
	"Is it a function whose value a browser puts in before it reads the property?"

	^ #( 'attr' 'env' ) includes: (self functionAt: anInteger)
]

{ #category : 'testing' }
HTML5StyleContent >> isRight [
	"Can a browser read me? With an attr() or an env() it reads me only later, and until then it takes me for right."

	| references |
	references := (1 to: tokens size) select: [ :each | self isReference: each ].
	references ifNotEmpty: [ ^ references allSatisfy: [ :each | self isRightReference: each ] ].
	^ self isNothing or: [ self areRight: (self partsFrom: 1 to: tokens size - 1 for: nil) ]
]

{ #category : 'testing' }
HTML5StyleContent >> isRightReference: anInteger [

	| head name |
	head := self headAt: anInteger.
	name := self nameIn: head.
	(name isNotEmpty and: [ name last isIdentifier ]) ifFalse: [ ^ false ].
	(self functionAt: anInteger) = 'env' ifTrue: [ ^ name size = 1 ].
	^ (self typeIn: head) ifNil: [ true ] ifNotNil: [ :type | type isRight ]
]

{ #category : 'private' }
HTML5StyleContent >> kindOfCounter: someArguments [
	"The counter has ordinary numbers. A string between them can have words."

	| hasWords |
	hasWords := someArguments anySatisfy: [ :each |
			            | token |
			            token := tokens at: each first.
			            token type == #string and: [ token value anySatisfy: [ :character | character isLetter ] ] ].
	^ hasWords
		  ifTrue: [ #counter ]
		  ifFalse: [ #number ]
]

{ #category : 'private' }
HTML5StyleContent >> kindOfWord: aString [
	"The word for no quotation mark adds as much text as a picture."

	(#( 'open-quote' 'close-quote' ) includes: aString) ifTrue: [ ^ #quote ].
	(#( 'no-open-quote' 'no-close-quote' ) includes: aString) ifTrue: [ ^ #picture ].
	^ #wrong
]

{ #category : 'private' }
HTML5StyleContent >> nameIn: someTokens [
	"Answer the tokens of the name of the attribute. A name can have a namespace before it, as in svg|width."

	| size |
	size := 1.
	(someTokens size > 1 and: [ someTokens first isDelimiter: $| ]) ifTrue: [ size := 2 ].
	(someTokens size > 2 and: [ someTokens second isDelimiter: $| ]) ifTrue: [ size := 3 ].
	^ someTokens first: (size min: someTokens size)
]

{ #category : 'private' }
HTML5StyleContent >> partsAt: anInteger for: anElement [
	"Mostly there is one part. The text after the comma of an attr() can have more."

	| token name |
	token := tokens at: anInteger.
	token type == #string ifTrue: [ ^ { (#text -> token value) } ].
	token type == #url ifTrue: [ ^ { (#picture -> nil) } ].
	(token isDelimiter: $/) ifTrue: [ ^ { (#slash -> nil) } ].
	token isIdentifier ifTrue: [ ^ { ((self kindOfWord: (self wordAt: anInteger)) -> nil) } ].
	name := (self functionAt: anInteger) ifNil: [ ^ { (#wrong -> nil) } ].
	name = 'attr' ifTrue: [ ^ self attributeAt: anInteger for: anElement ].
	(self hasReferenceAt: anInteger) ifTrue: [ ^ { (#unknown -> nil) } ].
	(#( 'counter' 'counters' ) includes: name) ifTrue: [ ^ { (self counterAt: anInteger) } ].
	^ { (((self pictures includes: name) and: [ (self headAt: anInteger) isNotEmpty ])
		   ifTrue: [ #picture -> nil ]
		   ifFalse: [ #wrong -> nil ]) }
]

{ #category : 'private' }
HTML5StyleContent >> partsFrom: anInteger to: anotherInteger for: anElement [

	^ (self placesFrom: anInteger to: anotherInteger) flatCollect: [ :each | self partsAt: each for: anElement ]
]

{ #category : 'accessing' }
HTML5StyleContent >> pictures [
	"Answer the functions for a picture that a browser knows. I do not look at what is in their brackets."

	^ #( 'url' 'image-set' '-webkit-image-set' 'cross-fade' '-webkit-cross-fade' 'paint' '-moz-element' 'linear-gradient'
	     'radial-gradient' 'conic-gradient' 'repeating-linear-gradient' 'repeating-radial-gradient' 'repeating-conic-gradient'
	     '-webkit-gradient' '-webkit-linear-gradient' '-webkit-radial-gradient' '-webkit-repeating-linear-gradient'
	     '-webkit-repeating-radial-gradient' '-moz-linear-gradient' '-moz-radial-gradient' '-moz-repeating-linear-gradient'
	     '-moz-repeating-radial-gradient' )
]

{ #category : 'private' }
HTML5StyleContent >> placesFrom: anInteger to: anotherInteger [
	"Answer the places of the tokens that are in no brackets, without the spaces."

	| found place |
	found := OrderedCollection new.
	place := anInteger.
	[ place <= anotherInteger ] whileTrue: [
			(tokens at: place) type == #whitespace ifFalse: [ found add: place ].
			place := ((closers at: place) ifNil: [ place ]) + 1 ].
	^ found asArray
]

{ #category : 'accessing' }
HTML5StyleContent >> textFor: anElement [
	"Answer nil when I add no text that I know."

	^ self textFor: anElement ifUnknown: [ nil ]
]

{ #category : 'accessing' }
HTML5StyleContent >> textFor: anElement ifUnknown: aBlock [
	"Answer nil when I add no text. The block gets the kind of a text that only a browser knows: #number or #text. It answers what stands for this text, or nil."

	| parts slash texts |
	parts := self partsFrom: 1 to: tokens size - 1 for: anElement.
	(parts anySatisfy: [ :each | each key == #unknown ]) ifTrue: [ ^ aBlock cull: #text ].
	(self areRight: parts) ifFalse: [ ^ nil ].
	slash := parts findFirst: [ :each | each key == #slash ].
	texts := (parts allButFirst: slash) collect: [ :each | self textOf: each ifUnknown: aBlock ] thenReject: [ :each | each isNil ].
	^ (slash > 0 or: [ texts isNotEmpty ]) ifTrue: [ '' join: texts ]
]

{ #category : 'private' }
HTML5StyleContent >> textOf: aPart ifUnknown: aBlock [

	aPart key == #number ifTrue: [ ^ aBlock cull: #number ].
	(#( #counter #quote ) includes: aPart key) ifTrue: [ ^ aBlock cull: #text ].
	^ aPart value
]

{ #category : 'initialization' }
HTML5StyleContent >> tokens: someTokens closers: someIntegers [

	tokens := someTokens.
	closers := someIntegers
]

{ #category : 'private' }
HTML5StyleContent >> typeIn: someTokens [
	"Answer nil when there is only a name."

	| rest |
	rest := someTokens allButFirst: (self nameIn: someTokens) size.
	rest ifEmpty: [ ^ nil ].
	^ HTML5StyleAttributeType onTokens: (rest first type == #whitespace
			   ifTrue: [ rest allButFirst ]
			   ifFalse: [ rest ])
]

{ #category : 'private' }
HTML5StyleContent >> wordAt: anInteger [
	"Answer the identifier in lowercase, or nil when there is another token."

	| token |
	token := tokens at: anInteger.
	^ token isIdentifier ifTrue: [ HTML5Characters lowercase: token value ]
]
