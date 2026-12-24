"
I am a node that can have children: a document, a fragment or an element.

I visit my descendants in the order of the document, which is that of the start tags in the page, and I find elements among them. A search never answers me, and it does not enter the content of a `template` element, which is a tree of its own.

```smalltalk
| document |
document := HTML5Parser parse: '<p id=intro class=""big red"">Hi <b>you</b></p><p>Bye</p>'.
(document elementById: 'intro') text. ""'Hi you'""
(document elementsNamed: 'p') size. ""2""
(document firstElementWithClass: 'red') name. ""#p""
(document elementsSelect: [ :each | each text size = 3 ]) size. ""2""
```

To change the tree, see the messages in the protocol `changing`.
"
Class {
	#name : 'HTML5ParentNode',
	#superclass : 'HTML5Node',
	#instVars : [
		'firstChild',
		'lastChild'
	],
	#category : 'HTML5-Nodes',
	#package : 'HTML5',
	#tag : 'Nodes'
}

{ #category : 'changing' }
HTML5ParentNode >> addChild: aNode [
	"Make the node my last child. It leaves the place it had. Of a fragment, it is the children that come."

	self insert: aNode before: nil
]

{ #category : 'accessing' }
HTML5ParentNode >> childElements [
	"Answer a new array of those of my children that are elements."

	^ Array streamContents: [ :stream | self childrenDo: [ :each | each isElement ifTrue: [ stream nextPut: each ] ] ]
]

{ #category : 'accessing' }
HTML5ParentNode >> children [
	"Answer a new array of my children."

	^ Array streamContents: [ :stream | self childrenDo: [ :each | stream nextPut: each ] ]
]

{ #category : 'enumerating' }
HTML5ParentNode >> childrenDo: aBlock [
	"The block may remove the child it gets."

	| node next |
	node := firstChild.
	[ node isNil ] whileFalse: [
			next := node nextSibling.
			aBlock value: node.
			node := next ]
]

{ #category : 'private - copying' }
HTML5ParentNode >> copyPartsTo: aNode waiting: anOrderedCollection [

	| child copy |
	child := firstChild.
	[ child isNil ] whileFalse: [
			copy := child copyAlone.
			aNode link: copy before: nil.
			anOrderedCollection addLast: child -> copy.
			child := child nextSibling ]
]

{ #category : 'enumerating' }
HTML5ParentNode >> descendantsDo: aBlock [
	"Evaluate the block with all the nodes in me, in the order of the document. To change the tree meanwhile, collect the nodes first."

	| node |
	node := firstChild.
	[ node isNil ] whileFalse: [
			aBlock value: node.
			node := node nextNodeInside: self ]
]

{ #category : 'finding' }
HTML5ParentNode >> elementById: aString [
	"Answer the first element with this id, or nil. A page can break the rule and have more."

	^ self firstElementSelect: [ :each | (each attributeAt: 'id') = aString ]
]

{ #category : 'enumerating' }
HTML5ParentNode >> elementsDo: aBlock [
	"Evaluate the block with all the elements in me, in the order of the document."

	self descendantsDo: [ :each | each isElement ifTrue: [ aBlock value: each ] ]
]

{ #category : 'finding' }
HTML5ParentNode >> elementsNamed: aString [

	^ self elementsSelect: [ :each | each isNamed: aString ]
]

{ #category : 'finding' }
HTML5ParentNode >> elementsSelect: aBlock [
	"Answer the elements in me for which the block answers true, in the order of the document."

	^ Array streamContents: [ :stream | self elementsDo: [ :each | (aBlock value: each) ifTrue: [ stream nextPut: each ] ] ]
]

{ #category : 'finding' }
HTML5ParentNode >> elementsWithAttribute: aString [

	^ self elementsSelect: [ :each | each includesAttribute: aString ]
]

{ #category : 'finding' }
HTML5ParentNode >> elementsWithAttribute: aString value: aValue [

	^ self elementsSelect: [ :each | (each attributeAt: aString) = aValue ]
]

{ #category : 'finding' }
HTML5ParentNode >> elementsWithClass: aString [

	^ self elementsSelect: [ :each | each hasClass: aString ]
]

{ #category : 'accessing' }
HTML5ParentNode >> firstChild [

	^ firstChild
]

{ #category : 'finding' }
HTML5ParentNode >> firstElementNamed: aString [

	^ self firstElementSelect: [ :each | each isNamed: aString ]
]

{ #category : 'finding' }
HTML5ParentNode >> firstElementSelect: aBlock [
	"Answer the first element in me for which the block answers true, or nil."

	self elementsDo: [ :each | (aBlock value: each) ifTrue: [ ^ each ] ].
	^ nil
]

{ #category : 'finding' }
HTML5ParentNode >> firstElementWithClass: aString [

	^ self firstElementSelect: [ :each | each hasClass: aString ]
]

{ #category : 'testing' }
HTML5ParentNode >> hasChildren [

	^ firstChild isNotNil
]

{ #category : 'changing' }
HTML5ParentNode >> insert: aNode before: aChild [
	"Put the node before my child, or at the end when that is nil. It leaves the place it had. Of a fragment, it is the children that come."

	(aChild isNotNil and: [ aChild parent ~~ self ]) ifTrue: [ ^ self error: 'The node to insert before is not my child' ].
	(aNode == self or: [ self isInside: aNode ]) ifTrue: [ ^ self error: 'A node cannot go into itself' ].
	aNode == aChild ifTrue: [ ^ self ].
	aNode isFragment ifTrue: [ ^ aNode childrenDo: [ :each | self moveNode: each before: aChild ] ].
	self moveNode: aNode before: aChild
]

{ #category : 'accessing' }
HTML5ParentNode >> lastChild [

	^ lastChild
]

{ #category : 'private - copying' }
HTML5ParentNode >> leaveTree [

	super leaveTree.
	firstChild := lastChild := nil
]

{ #category : 'private' }
HTML5ParentNode >> link: aNode before: aChild [
	"The node is in no tree. The child is mine, or nil for the end."

	| previous |
	previous := aChild ifNil: [ lastChild ] ifNotNil: [ aChild previousSibling ].
	aNode
		parent: self;
		previousSibling: previous;
		nextSibling: aChild.
	previous ifNil: [ firstChild := aNode ] ifNotNil: [ previous nextSibling: aNode ].
	aChild ifNil: [ lastChild := aNode ] ifNotNil: [ aChild previousSibling: aNode ]
]

{ #category : 'private' }
HTML5ParentNode >> moveChildrenTo: aNode [
	"Put my children after those of the node."

	self childrenDo: [ :each | aNode moveNode: each before: nil ]
]

{ #category : 'private' }
HTML5ParentNode >> moveNode: aNode before: aChild [

	aNode remove.
	self link: aNode before: aChild
]

{ #category : 'changing' }
HTML5ParentNode >> removeChildren [

	self childrenDo: [ :each | each remove ]
]

{ #category : 'accessing' }
HTML5ParentNode >> text [

	^ String streamContents: [ :stream | self descendantsDo: [ :each | each isText ifTrue: [ stream nextPutAll: each data ] ] ]
]

{ #category : 'private' }
HTML5ParentNode >> unlink: aChild [

	| previous next |
	previous := aChild previousSibling.
	next := aChild nextSibling.
	previous ifNil: [ firstChild := next ] ifNotNil: [ previous nextSibling: next ].
	next ifNil: [ lastChild := previous ] ifNotNil: [ next previousSibling: previous ].
	aChild
		parent: nil;
		previousSibling: nil;
		nextSibling: nil
]

{ #category : 'private - writing' }
HTML5ParentNode >> writeContentWith: aWriter [

	aWriter writeChildrenOf: self
]

{ #category : 'private - writing' }
HTML5ParentNode >> writeWith: aWriter [

	self writeContentWith: aWriter
]
