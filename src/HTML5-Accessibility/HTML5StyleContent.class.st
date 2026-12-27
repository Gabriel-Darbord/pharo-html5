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

The rules for the value are in https://www.w3.org/TR/css-content-3/#content-property and those for `attr()` in https://www.w3.org/TR/css-values-5/#attr-notation. A picture and a counter have no text that I know. The text after a slash is for screen readers, and it stands in the place of all before it.

I have the tokens, and for each one that opens a bracket the place of the token that closes it.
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

{ #category : 'private' }
HTML5StyleContent >> attributeAt: anInteger for: anElement [
	"At this place is an attr(). An attribute that is missing has the text after the comma, or an empty one. I know no types, such as attr(size px)."

	| name comma |
	name := self wordAt: (self placeOfNameAt: anInteger).
	name ifNil: [ ^ nil ].
	(anElement attributeAt: name) ifNotNil: [ :text | ^ text ].
	comma := (self placesFrom: anInteger + 1 to: (closers at: anInteger) - 1)
		         detect: [ :each | (tokens at: each) isDelimiter: $, ]
		         ifNone: [ ^ '' ].
	^ self textFrom: comma + 1 to: (closers at: anInteger) - 1 for: anElement
]

{ #category : 'private' }
HTML5StyleContent >> functionAt: anInteger [
	"Answer its name in lowercase, or nil when there is another token."

	| token |
	token := tokens at: anInteger.
	^ token type == #function ifTrue: [ HTML5Characters lowercase: token value ]
]

{ #category : 'accessing' }
HTML5StyleContent >> functions [
	"Answer those for pictures, and for texts that only a browser knows. I do not look at what is in their brackets."

	^ #( 'url' 'src' 'image' 'image-set' '-webkit-image-set' 'cross-fade' '-webkit-cross-fade' 'element' 'paint' 'light-dark'
	     'env' 'content' 'string' 'leader' 'target-counter' 'target-counters' 'target-text' )
]

{ #category : 'testing' }
HTML5StyleContent >> isPart: anInteger [
	"Can it be before a slash?"

	| function |
	((self isText: anInteger) or: [ (tokens at: anInteger) type == #url ]) ifTrue: [ ^ true ].
	(#( 'open-quote' 'close-quote' 'no-open-quote' 'no-close-quote' 'contents' ) includes: (self wordAt: anInteger)) ifTrue: [
		^ true ].
	function := self functionAt: anInteger.
	^ function isNotNil and: [ (function endsWith: '-gradient') or: [ self functions includes: function ] ]
]

{ #category : 'testing' }
HTML5StyleContent >> isRight [
	"Can a browser read me? The words that each property can have are not my question."

	| places slash |
	places := self placesFrom: 1 to: tokens size - 1.
	(places size = 1 and: [ #( 'none' 'normal' ) includes: (self wordAt: places first) ]) ifTrue: [ ^ true ].
	slash := places detectIndex: [ :each | self isSlash: each ] ifNone: [ places size + 1 ].
	(slash = 1 or: [ slash = places size ]) ifTrue: [ ^ false ].
	^ ((places first: slash - 1) allSatisfy: [ :each | self isPart: each ]) and: [
		  (places allButFirst: (slash min: places size)) allSatisfy: [ :each | self isText: each ] ]
]

{ #category : 'testing' }
HTML5StyleContent >> isSlash: anInteger [

	^ (tokens at: anInteger) isDelimiter: $/
]

{ #category : 'testing' }
HTML5StyleContent >> isText: anInteger [
	"Can it be after a slash? A counter gives a text to the browser, but not to me."

	(tokens at: anInteger) type == #string ifTrue: [ ^ true ].
	^ (#( 'attr' 'counter' 'counters' ) includes: (self functionAt: anInteger)) and: [
		  (tokens at: (self placeOfNameAt: anInteger)) isIdentifier ]
]

{ #category : 'private' }
HTML5StyleContent >> placeOfNameAt: anInteger [
	"At this place is a function. The end is a token too, so there is always one more."

	^ anInteger + ((tokens at: anInteger + 1) type == #whitespace
		   ifTrue: [ 2 ]
		   ifFalse: [ 1 ])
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

{ #category : 'private' }
HTML5StyleContent >> textAt: anInteger for: anElement [
	"Answer nil for what is no text."

	(tokens at: anInteger) type == #string ifTrue: [ ^ (tokens at: anInteger) value ].
	^ (self functionAt: anInteger) = 'attr' ifTrue: [ self attributeAt: anInteger for: anElement ]
]

{ #category : 'accessing' }
HTML5StyleContent >> textFor: anElement [
	"Answer nil when I add no text that I know."

	^ self textFrom: 1 to: tokens size - 1 for: anElement
]

{ #category : 'private' }
HTML5StyleContent >> textFrom: anInteger to: anotherInteger for: anElement [

	| places slash texts |
	places := self placesFrom: anInteger to: anotherInteger.
	slash := places detectIndex: [ :each | self isSlash: each ] ifNone: [ 0 ].
	texts := (places allButFirst: slash) collect: [ :each | self textAt: each for: anElement ] thenReject: [ :each | each isNil ].
	^ (slash > 0 or: [ texts isNotEmpty ]) ifTrue: [ '' join: texts ]
]

{ #category : 'initialization' }
HTML5StyleContent >> tokens: someTokens closers: someIntegers [

	tokens := someTokens.
	closers := someIntegers
]

{ #category : 'private' }
HTML5StyleContent >> wordAt: anInteger [
	"Answer the identifier in lowercase, or nil when there is another token."

	| token |
	token := tokens at: anInteger.
	^ token isIdentifier ifTrue: [ HTML5Characters lowercase: token value ]
]
