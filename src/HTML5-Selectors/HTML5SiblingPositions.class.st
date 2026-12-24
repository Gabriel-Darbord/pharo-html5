"
I know which place an element has among its siblings, for `:nth-child()` and its family. I count from the start or from the end, all siblings, those of the same type or those that a selector matches.

A walk to the first sibling is the fastest way for a short list. In a long one it would make a search quadratic, so I then number all the siblings once, and keep the numbers until the search ends.
"
Class {
	#name : 'HTML5SiblingPositions',
	#superclass : 'Object',
	#instVars : [
		'search',
		'selector',
		'isFromEnd',
		'isOfType',
		'positions'
	],
	#category : 'HTML5-Selectors-Matching',
	#package : 'HTML5-Selectors',
	#tag : 'Matching'
}

{ #category : 'instance creation' }
HTML5SiblingPositions class >> named: aString selector: anHTML5Selector in: aSearch [
	"The name is that of a pseudo-class, such as nth-last-child."

	^ self new
		  name: aString selector: anHTML5Selector search: aSearch;
		  yourself
]

{ #category : 'private' }
HTML5SiblingPositions >> counts: anElement with: anotherElement [

	isOfType ifTrue: [ ^ anElement namespace == anotherElement namespace and: [ anElement isNamed: anotherElement name ] ].
	^ selector isNil or: [ selector matches: anElement in: search ]
]

{ #category : 'initialization' }
HTML5SiblingPositions >> initialize [

	super initialize.
	positions := IdentityDictionary new
]

{ #category : 'initialization' }
HTML5SiblingPositions >> name: aString selector: anHTML5Selector search: aSearch [
	"The selector is nil when all siblings count."

	isFromEnd := aString includesSubstring: 'last'.
	isOfType := aString endsWith: 'type'.
	selector := anHTML5Selector.
	search := aSearch
]

{ #category : 'private' }
HTML5SiblingPositions >> numberSiblingsOf: anElement [
	"Answer the place of the element. It counts itself."

	| numbers |
	numbers := Dictionary new.
	self siblingsOf: anElement do: [ :each |
			(isOfType or: [ self counts: each with: anElement ]) ifTrue: [
					| type |
					type := isOfType ifTrue: [ each namespace -> each name ].
					positions at: each put: (numbers at: type put: (numbers at: type ifAbsent: [ 0 ]) + 1) ] ].
	^ positions at: anElement
]

{ #category : 'accessing' }
HTML5SiblingPositions >> positionOf: anElement [
	"The first one has the place 1."

	| position sibling |
	positions at: anElement ifPresent: [ :known | ^ known ].
	selector ifNotNil: [ ^ self numberSiblingsOf: anElement ].
	position := 1.
	sibling := anElement.
	1 to: 16 do: [ :step |
			sibling := self siblingBefore: sibling.
			sibling ifNil: [ ^ position ].
			(self counts: sibling with: anElement) ifTrue: [ position := position + 1 ] ].
	^ self numberSiblingsOf: anElement
]

{ #category : 'private' }
HTML5SiblingPositions >> siblingBefore: anElement [

	^ isFromEnd
		  ifTrue: [ search elementAfter: anElement ]
		  ifFalse: [ search elementBefore: anElement ]
]

{ #category : 'private' }
HTML5SiblingPositions >> siblingsOf: anElement do: aBlock [

	| node |
	anElement parent ifNil: [ ^ aBlock value: anElement ].
	node := isFromEnd
		        ifTrue: [ anElement parent lastChild ]
		        ifFalse: [ anElement parent firstChild ].
	[ node isNil ] whileFalse: [
			node isElement ifTrue: [ aBlock value: node ].
			node := isFromEnd
				        ifTrue: [ node previousSibling ]
				        ifFalse: [ node nextSibling ] ]
]
