"
I am one alternative of `:has()`: a selector that starts with a combinator, or with a space that is not written. I match an element, my anchor, when the elements that I name are around it.

```smalltalk
((HTML5Parser parse: '<p><b>1</b></p><p>2</p>') querySelectorAll: 'p:has(> b)') size. ""1""
```

I first look around the anchor. A page can have so many anchors that these looks are quadratic. After a number of nodes, I therefore go once through the whole tree, from my last compound to my first, and find all anchors together.
"
Class {
	#name : 'HTML5RelativeSelector',
	#superclass : 'HTML5SelectorPart',
	#instVars : [
		'lead',
		'complex'
	],
	#category : 'HTML5-Selectors-Syntax',
	#package : 'HTML5-Selectors',
	#tag : 'Syntax'
}

{ #category : 'private' }
HTML5RelativeSelector class >> lead: aCombinator complex: aComplexSelector [

	^ self new
		  lead: aCombinator complex: aComplexSelector;
		  yourself
]

{ #category : 'private - matching' }
HTML5RelativeSelector >> anchorsIn: aSearch [
	"Answer all elements of the tree that I match. Start with those for the last compound, and go to the left. Each step goes once over the tree at most."

	| last elements |
	last := complex compounds size.
	elements := OrderedCollection new.
	aSearch allElementsDo: [ :each | (self matches: each at: last in: aSearch) ifTrue: [ elements addLast: each ] ].
	last to: 2 by: -1 do: [ :index |
			elements := ((self combinatorBefore: index) originsOf: elements in: aSearch) select: [ :each |
				            self matches: each at: index - 1 in: aSearch ] ].
	^ lead originsOf: elements in: aSearch
]

{ #category : 'private' }
HTML5RelativeSelector >> combinatorBefore: anInteger [

	^ anInteger = 1
		  ifTrue: [ lead ]
		  ifFalse: [ complex combinators at: anInteger - 1 ]
]

{ #category : 'private - matching' }
HTML5RelativeSelector >> findFrom: anElement at: anInteger in: aSearch ifTooLong: aBlock [
	"Answer whether elements for the compounds from this number on are around the element."

	(self combinatorBefore: anInteger) nodesFrom: anElement do: [ :each |
			aSearch visit ifFalse: [ ^ aBlock value ].
			(self matches: each at: anInteger in: aSearch) ifTrue: [
					anInteger = complex compounds size ifTrue: [ ^ true ].
					(self
						 findFrom: each
						 at: anInteger + 1
						 in: aSearch
						 ifTooLong: [ ^ aBlock value ]) ifTrue: [ ^ true ] ] ].
	^ false
]

{ #category : 'private - matching' }
HTML5RelativeSelector >> isAnchor: anElement in: aSearch [

	^ (aSearch memoAt: self ifAbsentPut: [ self anchorsIn: aSearch ]) includes: anElement
]

{ #category : 'initialization' }
HTML5RelativeSelector >> lead: aCombinator complex: aComplexSelector [

	lead := aCombinator.
	complex := aComplexSelector
]

{ #category : 'private - matching' }
HTML5RelativeSelector >> matches: aNode at: anInteger in: aSearch [

	^ aNode isElement and: [ (complex compounds at: anInteger) matches: aNode in: aSearch ]
]

{ #category : 'private - matching' }
HTML5RelativeSelector >> matches: anElement in: aSearch [
	"Look at what is around the element. When these looks get long, find in one walk all the elements that I match."

	(aSearch hasMemoAt: self) ifFalse: [
			^ self
				  findFrom: anElement
				  at: 1
				  in: aSearch
				  ifTooLong: [ self isAnchor: anElement in: aSearch ] ].
	^ self isAnchor: anElement in: aSearch
]

{ #category : 'printing' }
HTML5RelativeSelector >> printOn: aStream [

	lead printFirstOn: aStream.
	aStream print: complex
]

{ #category : 'private' }
HTML5RelativeSelector >> weight [

	^ complex weight
]
