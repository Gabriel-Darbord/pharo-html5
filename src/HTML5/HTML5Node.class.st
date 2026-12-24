"
I am a node of the tree that a parser builds. I know my parent and the nodes before and after me, so a program can walk from any node to any other.

```smalltalk
| item |
item := (HTML5Parser parse: '<ul><li>one<li>two</ul>') firstElementNamed: 'li'.
item text. ""'one'""
item nextSibling text. ""'two'""
item parent name. ""#ul""
```

My subclasses are those of the Document Object Model. `HTML5ParentNode` has the children and the messages that find elements in them.

No message of mine that visits a tree calls itself for a child, so a tree can be deeper than the stack of Pharo.
"
Class {
	#name : 'HTML5Node',
	#superclass : 'Object',
	#instVars : [
		'parent',
		'previousSibling',
		'nextSibling'
	],
	#category : 'HTML5-Nodes',
	#package : 'HTML5',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
HTML5Node >> ancestors [
	"Answer my parent, its parent, and so on."

	| node |
	^ Array streamContents: [ :stream |
			  node := parent.
			  [ node isNil ] whileFalse: [
					  stream nextPut: node.
					  node := node parent ] ]
]

{ #category : 'accessing' }
HTML5Node >> children [

	^ #(  )
]

{ #category : 'private - converting' }
HTML5Node >> coerceWith: aCoercion [
	"See HTML5XmlCoercion. Most nodes stay as they are."

]

{ #category : 'testing' }
HTML5Node >> comesBefore: aNode [
	"Answer whether I am before the node in the order of the document. An ancestor is before what is in it. Nodes of two trees have no order."

	| mine others index |
	mine := self ancestors reversed copyWith: self.
	others := aNode ancestors reversed copyWith: aNode.
	index := 1.
	[ index <= mine size and: [ index <= others size and: [ (mine at: index) == (others at: index) ] ] ] whileTrue: [
		index := index + 1 ].
	index > mine size ifTrue: [ ^ others size > mine size ].
	^ index <= others size and: [ (mine at: index) isSiblingBefore: (others at: index) ]
]

{ #category : 'private - copying' }
HTML5Node >> copyAlone [

	^ self copy leaveTree
]

{ #category : 'private - copying' }
HTML5Node >> copyPartsTo: aNode waiting: anOrderedCollection [
	"Copy the nodes in me, without those in them: these pairs go to the collection."

	
]

{ #category : 'copying' }
HTML5Node >> copyTree [
	"Answer a copy of me and of all that is in me. It is in no tree. A shadow root is copied when it says that it can be."

	| copy waiting |
	copy := self copyAlone.
	waiting := OrderedCollection with: self -> copy.
	[ waiting isEmpty ] whileFalse: [ waiting removeLast in: [ :pair | pair key copyPartsTo: pair value waiting: waiting ] ].
	^ copy
]

{ #category : 'accessing' }
HTML5Node >> document [
	"Answer the document I am in, or nil."

	| root |
	root := self root.
	^ root isDocument
		  ifTrue: [ root ]
		  ifFalse: [ nil ]
]

{ #category : 'accessing' }
HTML5Node >> firstChild [
	"Most nodes have no children. HTML5ParentNode has."

	^ nil
]

{ #category : 'writing' }
HTML5Node >> html [
	"Answer the text of me and of what is in me, as HTML: the outerHTML of a browser."

	^ String streamContents: [ :stream | self writeHTMLOn: stream ]
]

{ #category : 'writing' }
HTML5Node >> innerHTML [
	"Answer the text of what is in me, as HTML."

	^ String streamContents: [ :stream |
			  (HTML5Writer on: stream)
				  isScripting: self root isScripting;
				  writeContentOf: self ]
]

{ #category : 'enumerating' }
HTML5Node >> innerTreesDo: aBlock [
	"Evaluate the block with the roots of the trees that hang on me without being my children."

]

{ #category : 'testing' }
HTML5Node >> isComment [

	^ false
]

{ #category : 'testing' }
HTML5Node >> isDocument [

	^ false
]

{ #category : 'testing' }
HTML5Node >> isDocumentType [

	^ false
]

{ #category : 'testing' }
HTML5Node >> isElement [

	^ false
]

{ #category : 'testing' }
HTML5Node >> isFragment [

	^ false
]

{ #category : 'testing' }
HTML5Node >> isInside: aNode [
	"Answer whether the node is one of my ancestors."

	| node |
	node := parent.
	[ node isNil ] whileFalse: [
			node == aNode ifTrue: [ ^ true ].
			node := node parent ].
	^ false
]

{ #category : 'testing' }
HTML5Node >> isProcessingInstruction [

	^ false
]

{ #category : 'testing' }
HTML5Node >> isScripting [
	"Answer whether my tree is one for a browser that runs scripts. A tree that was not parsed is."

	^ true
]

{ #category : 'private' }
HTML5Node >> isSiblingBefore: aNode [
	"The search goes on from both nodes at once, so it is short for two that are close."

	| next other |
	next := nextSibling.
	other := aNode nextSibling.
	[ next isNil or: [ next == aNode or: [ other == self ] ] ] whileFalse: [
			other ifNil: [ ^ true ].
			next := next nextSibling.
			other := other nextSibling ].
	^ next isNotNil and: [ next == aNode ]
]

{ #category : 'accessing' }
HTML5Node >> lastChild [

	^ nil
]

{ #category : 'private - copying' }
HTML5Node >> leaveTree [

	parent := previousSibling := nextSibling := nil
]

{ #category : 'enumerating' }
HTML5Node >> nextNodeAfterMyTreeInside: aNode [

	| node |
	node := self.
	[ node == aNode or: [ node isNil ] ] whileFalse: [
			node nextSibling ifNotNil: [ :next | ^ next ].
			node := node parent ].
	^ nil
]

{ #category : 'enumerating' }
HTML5Node >> nextNodeInside: aNode [
	"Answer the node after me in the order of the document, or nil when the tree of the argument ends."

	^ self firstChild ifNil: [ self nextNodeAfterMyTreeInside: aNode ]
]

{ #category : 'accessing' }
HTML5Node >> nextSibling [

	^ nextSibling
]

{ #category : 'private' }
HTML5Node >> nextSibling: aNode [

	nextSibling := aNode
]

{ #category : 'accessing' }
HTML5Node >> parent [
	"Answer the node that has me among its children, or nil."

	^ parent
]

{ #category : 'private' }
HTML5Node >> parent: aNode [

	parent := aNode
]

{ #category : 'accessing' }
HTML5Node >> previousSibling [

	^ previousSibling
]

{ #category : 'private' }
HTML5Node >> previousSibling: aNode [

	previousSibling := aNode
]

{ #category : 'changing' }
HTML5Node >> remove [
	"Take me out of my tree, with all that is in me."

	parent ifNotNil: [ parent unlink: self ]
]

{ #category : 'accessing' }
HTML5Node >> root [
	"Answer the node at the top of my tree. For what the content of a template has, it is that content."

	| node |
	node := self.
	[ node parent isNil ] whileFalse: [ node := node parent ].
	^ node
]

{ #category : 'accessing' }
HTML5Node >> text [
	"Answer all the text in me, without the tags. This is the textContent of the DOM."

	^ ''
]

{ #category : 'private - writing' }
HTML5Node >> writeContentWith: aWriter [
	"Most nodes have nothing in them."

	
]

{ #category : 'writing' }
HTML5Node >> writeHTMLOn: aStream [

	(HTML5Writer on: aStream)
		isScripting: self root isScripting;
		write: self
]

{ #category : 'private - writing' }
HTML5Node >> writeWith: aWriter [

	^ self subclassResponsibility
]
