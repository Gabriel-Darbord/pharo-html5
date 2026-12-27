"
I am the tree that a browser shows: the shadow tree of a host stands in the place of its children, and these are where its slots put them. In a page without shadow trees I am the tree of the document.

```smalltalk
| parser page flat host slot |
parser := HTML5Parser new allowDeclarativeShadowRoots: true; yourself.
page := parser parse: '<div><template shadowrootmode=open><p><slot></slot></p></template><b>Hi</b></div>'.
flat := HTML5FlatTree on: page.
host := page firstElementNamed: 'div'.
(flat childrenOf: host) first name. ""#p""
slot := host shadowRoot firstElementNamed: 'slot'.
(flat childrenOf: slot) first name. ""#b""
(flat parentOf: (page firstElementNamed: 'b')) name. ""#slot""
```

I remember what I find out, for an element and for those around it, so the tree must not change while I am used.
"
Class {
	#name : 'HTML5FlatTree',
	#superclass : 'Object',
	#instVars : [
		'root',
		'memos',
		'slots'
	],
	#category : 'HTML5-Accessibility-Tree',
	#package : 'HTML5-Accessibility',
	#tag : 'Tree'
}

{ #category : 'instance creation' }
HTML5FlatTree class >> on: aNode [
	"The node is a document, a fragment or an element."

	^ self new
		  root: aNode;
		  yourself
]

{ #category : 'accessing' }
HTML5FlatTree >> ancestorOf: aNode detect: aBlock [
	"Answer the nearest ancestor for which the block answers true, or nil."

	self ancestorsOf: aNode do: [ :each | (aBlock value: each) ifTrue: [ ^ each ] ].
	^ nil
]

{ #category : 'enumerating' }
HTML5FlatTree >> ancestorsOf: aNode do: aBlock [

	| element |
	element := self parentOf: aNode.
	[ element isNil ] whileFalse: [
			aBlock value: element.
			element := self parentOf: element ]
]

{ #category : 'accessing' }
HTML5FlatTree >> childrenOf: anElement [
	"Answer the nodes that a browser shows in the element."

	anElement shadowRoot ifNotNil: [ :shadow | ^ shadow children ].
	(anElement isHTMLNamed: 'slot') ifTrue: [ (self nodesIn: anElement) ifNotEmpty: [ :nodes | ^ nodes ] ].
	^ anElement children
]

{ #category : 'enumerating' }
HTML5FlatTree >> elementsDo: aBlock [
	"The elements of a shadow tree come after those of the tree with its host."

	self nodesDo: [ :each | each isElement ifTrue: [ aBlock value: each ] ]
]

{ #category : 'initialization' }
HTML5FlatTree >> forget [
	"Forget what others asked me to remember."

	memos := IdentityDictionary new
]

{ #category : 'memory' }
HTML5FlatTree >> inherited: aSymbol of: anElement default: anObject do: aBlock [
	"Answer what the block answers for the element, or for its nearest ancestor for which that is not nil, or the default."

	| memo path element value |
	memo := memos at: aSymbol ifAbsentPut: [ IdentityDictionary new ].
	path := OrderedCollection new.
	element := anElement.
	[
		element ifNil: [ value := anObject ] ifNotNil: [ value := memo at: element ifAbsent: [ aBlock value: element ] ].
		value isNil ] whileTrue: [
			path addLast: element.
			element := self parentOf: element ].
	element ifNotNil: [ memo at: element put: value ].
	path do: [ :each | memo at: each put: value ].
	^ value
]

{ #category : 'initialization' }
HTML5FlatTree >> initialize [

	super initialize.
	self forget.
	slots := IdentityDictionary new
]

{ #category : 'testing' }
HTML5FlatTree >> isShown: aNode [
	"Is there a slot for the node, when it is a child of a host?"

	^ aNode parent isNil or: [
		  aNode parent isElement not or: [ aNode parent shadowRoot isNil or: [ (self slotOf: aNode) isNotNil ] ] ]
]

{ #category : 'memory' }
HTML5FlatTree >> memoAt: aSymbol for: anObject ifAbsentPut: aBlock [

	^ (memos at: aSymbol ifAbsentPut: [ IdentityDictionary new ]) at: anObject ifAbsentPut: aBlock
]

{ #category : 'enumerating' }
HTML5FlatTree >> nodesDo: aBlock [
	"Evaluate the block with all nodes of the page, those of its shadow trees too, also when no slot shows them."

	| waiting |
	root isElement ifTrue: [ aBlock value: root ].
	waiting := OrderedCollection with: root.
	root innerTreesDo: [ :each | root isElement ifTrue: [ waiting addLast: each ] ].
	[ waiting isEmpty ] whileFalse: [
			waiting removeFirst descendantsDo: [ :each |
					aBlock value: each.
					each isElement ifTrue: [ each shadowRoot ifNotNil: [ :shadow | waiting addLast: shadow ] ] ] ]
]

{ #category : 'accessing' }
HTML5FlatTree >> nodesIn: aSlot [
	"Answer the children of the host that the slot shows. Without any, it shows its own."

	| host |
	host := aSlot root shadowHost.
	host ifNil: [ ^ #(  ) ].
	^ host children select: [ :each | (each isElement or: [ each isText ]) and: [ (self slotOf: each) == aSlot ] ]
]

{ #category : 'accessing' }
HTML5FlatTree >> parentOf: aNode [
	"Answer an element, or nil at the top and for a node that no slot shows."

	| parent |
	parent := aNode parent.
	parent ifNil: [ ^ nil ].
	parent isElement ifFalse: [ ^ parent shadowHost ].
	^ parent shadowRoot ifNil: [ parent ] ifNotNil: [ self slotOf: aNode ]
]

{ #category : 'accessing' }
HTML5FlatTree >> root [

	^ root
]

{ #category : 'initialization' }
HTML5FlatTree >> root: aNode [

	root := aNode
]

{ #category : 'accessing' }
HTML5FlatTree >> slotOf: aNode [
	"The node is a child of a host. Answer the slot that shows it, or nil."

	| name |
	name := aNode isElement
		        ifTrue: [ aNode attributeAt: 'slot' ifAbsent: [ '' ] ]
		        ifFalse: [ '' ].
	^ (self slotsOf: aNode parent) at: name ifAbsent: [ nil ]
]

{ #category : 'private' }
HTML5FlatTree >> slotsOf: aHost [
	"The first slot with a name gets the children with this name."

	^ slots at: aHost ifAbsentPut: [
			  | names |
			  names := Dictionary new.
			  aHost shadowRoot elementsDo: [ :each |
				  (each isHTMLNamed: 'slot') ifTrue: [ names at: (each attributeAt: 'name' ifAbsent: [ '' ]) ifAbsentPut: [ each ] ] ].
			  names ]
]
