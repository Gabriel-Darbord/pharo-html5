"
I write a short CSS selector for an element, so that a person or a test can find it again. The selector finds this element and no other one in its tree.

I use the id when there is one that no other element has. Then I use the name of the element, and at last the way to it.

```smalltalk
| page writer |
page := HTML5Parser parse: '<ul id=menu><li>One<li>Two</ul><h1>Menu</h1>'.
writer := HTML5SelectorWriter new.
writer selectorOf: (page firstElementNamed: 'ul'). ""'#menu'""
writer selectorOf: (page firstElementNamed: 'h1'). ""'h1'""
writer selectorOf: (page elementsNamed: 'li') last ""'#menu > li:nth-child(2)'""
```

For an element of a shadow tree, the selector counts in that tree only. The page must not change while somebody uses me.
"
Class {
	#name : 'HTML5SelectorWriter',
	#superclass : 'Object',
	#instVars : [
		'counts'
	],
	#category : 'HTML5-Accessibility-Checking',
	#package : 'HTML5-Accessibility',
	#tag : 'Checking'
}

{ #category : 'private' }
HTML5SelectorWriter >> count: anElement in: aBag [

	aBag add: anElement name asLowercase.
	anElement id ifNotNil: [ :id | aBag add: '#' , id asLowercase ]
]

{ #category : 'private' }
HTML5SelectorWriter >> countsIn: aRoot [
	"Answer how often each id and each name is there. An id has # before it."

	^ counts at: aRoot ifAbsentPut: [
			  | bag |
			  bag := Bag new.
			  aRoot isElement ifTrue: [ self count: aRoot in: bag ].
			  aRoot elementsDo: [ :each | self count: each in: bag ].
			  bag ]
]

{ #category : 'initialization' }
HTML5SelectorWriter >> initialize [

	super initialize.
	counts := IdentityDictionary new
]

{ #category : 'private' }
HTML5SelectorWriter >> isLetter: aCharacter [

	^ (aCharacter between: $a and: $z) or: [ aCharacter between: $A and: $Z ]
]

{ #category : 'private' }
HTML5SelectorWriter >> isWord: aString [
	"May I write the text in a selector as it is?"

	^ aString isNotEmpty and: [
			  (self isLetter: aString first) and: [
				  aString allSatisfy: [ :each | (self isLetter: each) or: [ (each between: $0 and: $9) or: [ each = $- or: [ each = $_ ] ] ] ] ] ]
]

{ #category : 'private' }
HTML5SelectorWriter >> rootOf: anElement [

	| root |
	root := anElement.
	[ root parent isNil ] whileFalse: [ root := root parent ].
	^ root
]

{ #category : 'private' }
HTML5SelectorWriter >> selectorFrom: aRoot with: someParts [
	"In a part of a page, the same steps can lead to an element deeper in the tree. An element at the top is one that is in no other."

	| selector |
	selector := ' > ' join: someParts.
	(aRoot isElement or: [ (aRoot querySelectorAll: selector) size <= 1 ]) ifTrue: [ ^ selector ].
	^ ' > ' join: { (someParts first , ':not(* *)') } , someParts allButFirst
]

{ #category : 'writing' }
HTML5SelectorWriter >> selectorOf: anElement [

	| parts node root |
	root := self rootOf: anElement.
	parts := OrderedCollection new.
	node := anElement.
	[ node isNotNil and: [ node isElement ] ] whileTrue: [
			(self shortSelectorOf: node in: (self countsIn: root)) ifNotNil: [ :short |
					parts addFirst: short.
					^ ' > ' join: parts ].
			parts addFirst: (self stepTo: node).
			node := node parent ].
	^ self selectorFrom: root with: parts
]

{ #category : 'private' }
HTML5SelectorWriter >> shortSelectorOf: anElement in: aBag [
	"Answer nil when neither the id nor the name is enough. A page in quirks mode finds an id in capitals too, so I count without them."

	| name |
	anElement id ifNotNil: [ :id |
		((self isWord: id) and: [ (aBag occurrencesOf: '#' , id asLowercase) = 1 ]) ifTrue: [ ^ '#' , id ] ].
	name := anElement name.
	^ ((self isWord: name) and: [ (aBag occurrencesOf: name asLowercase) = 1 ]) ifTrue: [ name ]
]

{ #category : 'private' }
HTML5SelectorWriter >> stepTo: anElement [
	"Answer how to come from the parent to the element. A name with a sign in it, such as o:p, would need another way to write it."

	| siblings name |
	anElement parent ifNil: [ ^ '*' ].
	siblings := anElement parent childElements.
	name := (self isWord: anElement name)
		        ifTrue: [ anElement name ]
		        ifFalse: [ '*' ].
	^ (siblings count: [ :each | name = '*' or: [ each name asLowercase = name asLowercase ] ]) = 1
		  ifTrue: [ name ]
		  ifFalse: [
				  '{1}:nth-child({2})' format: {
						  name.
						  (siblings identityIndexOf: anElement) } ]
]
