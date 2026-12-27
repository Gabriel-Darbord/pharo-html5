"
I am the selector of a rule that stands in another rule. I write it without the ampersands, so that it can stand alone.

```smalltalk
(HTML5StyleNesting outer: 'p' parts: #( 'b' '&.x' )) text. ""':is(p) b, :is(p).x'""
```

An ampersand stands for the selector around. Without one, or with a sign such as `>` at the start, the selector around is in front: https://www.w3.org/TR/css-nesting-1/

Each rule in a rule can write the selector around many times, so a short sheet could make a text that nobody can read. When too much comes from outside, I answer another text. It finds all elements that the right one finds, and perhaps some more. For this, only the last ampersand of a selector stands for the selector around, and the others for any element. Then `isExact` is false.

- `parts` has for each selector of the list the texts between its ampersands.
- `isReversed` says whether an ampersand is in a `:not()` or in a function that counts. There, more elements for the ampersand can mean fewer for the whole selector.
- `isOuterExact` is false when the selector around can already find too many elements.
"
Class {
	#name : 'HTML5StyleNesting',
	#superclass : 'Object',
	#instVars : [
		'outer',
		'parts',
		'isReversed',
		'isOuterExact'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'accessing' }
HTML5StyleNesting class >> longest [
	"Answer how many signs of the selector around can come into my text."

	^ 10000
]

{ #category : 'instance creation' }
HTML5StyleNesting class >> outer: aString parts: someStrings [
	"The first is the selector around. The others are the selectors of the rule, one for each part between the commas."

	^ self new
		  outer: aString parts: someStrings;
		  yourself
]

{ #category : 'private' }
HTML5StyleNesting >> anyElement [

	^ ':is(*, :host)'
]

{ #category : 'initialization' }
HTML5StyleNesting >> beOuterUncertain [
	"The selector around can already find more elements than the right one."

	isOuterExact := false
]

{ #category : 'testing' }
HTML5StyleNesting >> isExact [
	"Is my text the right one, and not one that can find more elements?"

	^ isOuterExact and: [ self isShort ]
]

{ #category : 'testing' }
HTML5StyleNesting >> isShort [

	^ outer size * (parts sum: [ :each | each size - 1 ]) <= self class longest
]

{ #category : 'initialization' }
HTML5StyleNesting >> outer: aString parts: someStrings [

	outer := ':is({1})' format: { aString }.
	isOuterExact := true.
	isReversed := false.
	parts := someStrings collect: [ :each | self piecesOf: each ]
]

{ #category : 'private' }
HTML5StyleNesting >> piecesOf: aString [
	"Answer the texts between the ampersands, or nothing for a selector that is missing. An ampersand in a string is no such sign."

	| pieces opened reversed start tokens |
	tokens := (HTML5SelectorTokenizer on: aString) tokens.
	tokens size = 1 ifTrue: [ ^ #(  ) ].
	pieces := OrderedCollection new.
	opened := OrderedCollection new.
	reversed := 0.
	start := 1.
	tokens do: [ :each |
			each closingCharacter ifNotNil: [
					opened addLast: each.
					(self reverses: each) ifTrue: [ reversed := reversed + 1 ] ].
			(opened isNotEmpty and: [ each isDelimiter: opened last closingCharacter ]) ifTrue: [
				(self reverses: opened removeLast) ifTrue: [ reversed := reversed - 1 ] ].
			(each isDelimiter: $&) ifTrue: [
					reversed > 0 ifTrue: [ isReversed := true ].
					pieces add: (aString copyFrom: start to: each start - 1).
					start := each stop + 1 ] ].
	pieces add: (aString allButFirst: start - 1).
	(pieces size = 1 or: [ '>+~' anySatisfy: [ :each | tokens first isDelimiter: each ] ]) ifTrue: [
			pieces at: 1 put: ' ' , pieces first.
			pieces addFirst: '' ].
	^ pieces asArray
]

{ #category : 'testing' }
HTML5StyleNesting >> reverses: aToken [
	"Can more elements in the brackets mean fewer outside?"

	^ aToken type == #function and: [ #( 'not' 'nth-child' 'nth-last-child' ) includes: (HTML5Characters lowercase: aToken value) ]
]

{ #category : 'accessing' }
HTML5StyleNesting >> text [
	"Answer an empty text when a selector of the list is missing: nobody reads such a rule."

	(parts anySatisfy: [ :each | each isEmpty ]) ifTrue: [ ^ '' ].
	(self isExact not and: [ isReversed ]) ifTrue: [ ^ '*, :host, *::before, *::after' ].
	self isShort ifTrue: [ ^ self textWith: outer last: outer ].
	^ self textWith: self anyElement last: (outer size * parts size > self class longest
			   ifTrue: [ self anyElement ]
			   ifFalse: [ outer ])
]

{ #category : 'private' }
HTML5StyleNesting >> textWith: aString last: anotherString [

	^ String streamContents: [ :stream |
			  parts
				  do: [ :pieces |
						  pieces allButLast do: [ :each | stream nextPutAll: each ] separatedBy: [ stream nextPutAll: aString ].
						  stream
							  nextPutAll: anotherString;
							  nextPutAll: pieces last ]
				  separatedBy: [ stream nextPutAll: ', ' ] ]
]
