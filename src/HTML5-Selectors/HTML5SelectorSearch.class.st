"
I am one search in one tree. I know where it started, for `:scope`, and whether the page is in quirks mode. I keep what the parts of the selector found out, so that they do not do it again for the next element: the places among siblings, the languages, the forms, the anchors of `:has()`.

I live only as long as the search. The tree must not change meanwhile, and it can change after it.

I also count the work that is done without this memory. For most searches it is little, and to remember would cost more. After `visit` or `remembersWalks` says so, the parts use the memory.
"
Class {
	#name : 'HTML5SelectorSearch',
	#superclass : 'Object',
	#instVars : [
		'scope',
		'root',
		'foldsCase',
		'memos',
		'visited',
		'states',
		'node',
		'steps'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Selectors-Matching',
	#package : 'HTML5-Selectors',
	#tag : 'Matching'
}

{ #category : 'instance creation' }
HTML5SelectorSearch class >> on: aNode [
	"The search is for elements in the node, or for the node."

	^ self new
		  node: aNode;
		  yourself
]

{ #category : 'nodes' }
HTML5SelectorSearch >> allElementsDo: aBlock [
	"The tree can also be that of an element without a parent."

	self root isElement ifTrue: [ aBlock value: self root ].
	self root elementsDo: aBlock
]

{ #category : 'accessing' }
HTML5SelectorSearch >> controls [

	^ self memoAt: #controls ifAbsentPut: [ HTML5FormControls on: self ]
]

{ #category : 'accessing' }
HTML5SelectorSearch >> directionality [

	^ self memoAt: #directionality ifAbsentPut: [ HTML5Directionality on: self ]
]

{ #category : 'nodes' }
HTML5SelectorSearch >> elementAfter: anElement [

	| sibling |
	sibling := anElement nextSibling.
	[ sibling isNil or: [ sibling isElement ] ] whileFalse: [ sibling := sibling nextSibling ].
	^ sibling
]

{ #category : 'nodes' }
HTML5SelectorSearch >> elementBefore: anElement [

	| sibling |
	sibling := anElement previousSibling.
	[ sibling isNil or: [ sibling isElement ] ] whileFalse: [ sibling := sibling previousSibling ].
	^ sibling
]

{ #category : 'accessing' }
HTML5SelectorSearch >> foldsCase [
	"In quirks mode, the names of classes and ids have no difference between capital and small letters."

	^ foldsCase
]

{ #category : 'memory' }
HTML5SelectorSearch >> hasMemoAt: anObject [

	^ memos includesKey: anObject
]

{ #category : 'nodes' }
HTML5SelectorSearch >> hostOf: anElement [
	"Answer the element whose shadow tree starts with the element, or nil."

	^ anElement parent ifNotNil: [ :parent | parent shadowHost ]
]

{ #category : 'memory' }
HTML5SelectorSearch >> inheritedAt: aSymbol of: anElement default: anObject do: aBlock [
	"Answer what the block answers for the element, or for its nearest ancestor where that is not nil, or the default."

	| memo element value path |
	memo := self memoAt: aSymbol ifAbsentPut: [ IdentityDictionary new ].
	path := OrderedCollection new.
	element := anElement.
	[
		element ifNil: [ value := anObject ] ifNotNil: [ value := memo at: element ifAbsent: [ aBlock value: element ] ].
		value isNil ] whileTrue: [
			path addLast: element.
			element := self parentElementOf: element ].
	path do: [ :each | memo at: each put: value ].
	^ value
]

{ #category : 'initialization' }
HTML5SelectorSearch >> initialize [

	super initialize.
	memos := IdentityDictionary new.
	visited := 0.
	steps := 0.
	foldsCase := false
]

{ #category : 'private' }
HTML5SelectorSearch >> isQuirky [
	"Without a document there is no quirks mode. A shadow tree has that of its host."

	| top |
	top := self root.
	[ top shadowHost isNil ] whileFalse: [ top := top shadowHost root ].
	^ top isDocument and: [ top quirksMode == #quirks ]
]

{ #category : 'memory' }
HTML5SelectorSearch >> memoAt: anObject ifAbsentPut: aBlock [
	"What is found out once stays until the search ends. The tree does not change meanwhile."

	^ memos at: anObject ifAbsentPut: aBlock
]

{ #category : 'initialization' }
HTML5SelectorSearch >> node: aNode [
	"In a document, :scope is its first element. A search in a fragment has none: so say the tests of the browsers."

	node := aNode.
	scope := aNode isDocument
		         ifTrue: [ aNode rootElement ]
		         ifFalse: [ aNode isElement ifTrue: [ aNode ] ].
	foldsCase := self isQuirky
]

{ #category : 'nodes' }
HTML5SelectorSearch >> parentElementOf: anElement [

	| parent |
	parent := anElement parent.
	^ (parent isNotNil and: [ parent isElement ]) ifTrue: [ parent ]
]

{ #category : 'nodes' }
HTML5SelectorSearch >> parentElementOrHostOf: anElement [

	^ (self parentElementOf: anElement) ifNil: [ self hostOf: anElement ]
]

{ #category : 'memory' }
HTML5SelectorSearch >> positionsAt: aName [
	"Answer the places among siblings for a pseudo-class such as nth-of-type."

	^ self memoAt: aName ifAbsentPut: [ HTML5SiblingPositions named: aName selector: nil in: self ]
]

{ #category : 'accessing' }
HTML5SelectorSearch >> remembersWalks [
	"To remember costs more than a short walk. But walks inside of walks, as for :is(a b) c, soon cost more."

	^ steps > 1000000
]

{ #category : 'accessing' }
HTML5SelectorSearch >> root [
	"Answer the top of the tree."

	^ root ifNil: [ root := node root ]
]

{ #category : 'accessing' }
HTML5SelectorSearch >> scope [

	^ scope
]

{ #category : 'accessing' }
HTML5SelectorSearch >> states [

	^ states ifNil: [ states := HTML5ElementState on: self ]
]

{ #category : 'accessing' }
HTML5SelectorSearch >> validation [

	^ self memoAt: #validation ifAbsentPut: [ HTML5ConstraintValidation on: self controls ]
]

{ #category : 'memory' }
HTML5SelectorSearch >> visit [
	"Count a node that a direct search for :has() goes over. Answer whether it may go on. After that many nodes, one walk through the whole tree is better."

	visited := visited + 1.
	^ visited <= 1000
]

{ #category : 'accessing' }
HTML5SelectorSearch >> walked: anInteger [

	steps := steps + anInteger
]
