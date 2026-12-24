"
I am `:nth-child()` or one of its family: `:nth-last-child()`, `:nth-of-type()` and `:nth-last-of-type()`. My argument is a step and an offset, and can have a selector after the word `of`.

```smalltalk
| page |
page := HTML5Parser parse: '<ol><li>1<li class=a>2<li class=a>3<li>4</ol>'.
(page querySelectorAll: 'li:nth-child(odd)') collect: [ :each | each text ]. ""#('1' '3')""
(page querySelectorAll: 'li:nth-child(2 of .a)') collect: [ :each | each text ]. ""#('3')""
```

`HTML5SiblingPositions` counts the siblings.
"
Class {
	#name : 'HTML5NthSelector',
	#superclass : 'HTML5PseudoClassSelector',
	#instVars : [
		'step',
		'offset',
		'selector',
		'isFromEnd',
		'isOfType'
	],
	#category : 'HTML5-Selectors-Pseudo-classes',
	#package : 'HTML5-Selectors',
	#tag : 'Pseudo-classes'
}

{ #category : 'private' }
HTML5NthSelector >> cut: anInteger [

	^ (anInteger max: -16r80000000) min: 16r7FFFFFFF
]

{ #category : 'testing' }
HTML5NthSelector >> isOfType [

	^ isOfType
]

{ #category : 'private - matching' }
HTML5NthSelector >> matches: anElement in: aSearch [

	| distance |
	(selector isNotNil and: [ (selector matches: anElement in: aSearch) not ]) ifTrue: [ ^ false ].
	distance := ((self positionsIn: aSearch) positionOf: anElement) - offset.
	step = 0 ifTrue: [ ^ distance = 0 ].
	^ distance \\ step = 0 and: [ distance * step >= 0 ]
]

{ #category : 'initialization' }
HTML5NthSelector >> name: aString [
	"A symbol is found faster in the memory of the search."

	super name: aString asSymbol.
	isFromEnd := aString includesSubstring: 'last'.
	isOfType := aString endsWith: 'type'
]

{ #category : 'private' }
HTML5NthSelector >> positionsIn: aSearch [

	selector ifNil: [ ^ aSearch positionsAt: name ].
	^ aSearch memoAt: self ifAbsentPut: [ HTML5SiblingPositions named: name selector: selector in: aSearch ]
]

{ #category : 'printing' }
HTML5NthSelector >> printArgumentOn: aStream [

	self printStepOn: aStream.
	(step = 0 or: [ offset ~= 0 ]) ifTrue: [
			(step ~= 0 and: [ offset > 0 ]) ifTrue: [ aStream nextPut: $+ ].
			aStream print: offset ].
	selector ifNotNil: [
			aStream
				nextPutAll: ' of ';
				print: selector ]
]

{ #category : 'printing' }
HTML5NthSelector >> printStepOn: aStream [

	step = 0 ifTrue: [ ^ self ].
	step = -1 ifTrue: [ aStream nextPut: $- ].
	step abs = 1 ifFalse: [ aStream print: step ].
	aStream nextPut: $n
]

{ #category : 'initialization' }
HTML5NthSelector >> selector: anHTML5Selector [
	"The nil means that all siblings count."

	selector := anHTML5Selector
]

{ #category : 'initialization' }
HTML5NthSelector >> step: anInteger offset: anotherInteger [
	"As in the browsers, a greater number is cut to one of 32 bits."

	step := self cut: anInteger.
	offset := self cut: anotherInteger
]

{ #category : 'private' }
HTML5NthSelector >> weight [

	^ self classWeight + (selector ifNil: [ 0 ] ifNotNil: [ selector weight ])
]
