"
I write a tree as HTML, as 13.3 Serializing HTML fragments says. This is what a browser answers for innerHTML. Most programs send `html` or `innerHTML` to a node instead of using me.

```smalltalk
| paragraph |
paragraph := (HTML5Parser parse: '<P CLASS=a>1 &lt; 2 <BR> <I>3') firstElementNamed: 'p'.
paragraph html. ""'<p class=""""a"""">1 &lt; 2 <br> <i>3</i></p>'""
paragraph innerHTML. ""'1 &lt; 2 <br> <i>3</i>'""
```

Shadow roots are left out, as in a browser, unless `writesShadowRoots: true`:

```smalltalk
| document |
document := HTML5Parser new
	allowDeclarativeShadowRoots: true;
	parse: '<div><template shadowrootmode=open>in</template>out</div>'.
document body innerHTML. ""'<div>out</div>'""
String streamContents: [ :stream |
	(HTML5Writer on: stream)
		writesShadowRoots: true;
		writeContentOf: document body ]. ""'<div><template shadowrootmode=""""open"""">in</template>out</div>'""
```

What I write is not always parsed to the same tree again. The standard gives examples, and warns: a program that puts text into `script` or `style` elements must check it itself, because I write it as it is.
"
Class {
	#name : 'HTML5Writer',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'isScripting',
		'writesShadowRoots',
		'nodes',
		'ends'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Writing',
	#package : 'HTML5',
	#tag : 'Writing'
}

{ #category : 'instance creation' }
HTML5Writer class >> on: aStream [

	^ self new
		  stream: aStream;
		  yourself
]

{ #category : 'private' }
HTML5Writer >> closeLast [

	nodes removeLast.
	ends removeLast ifNotNil: [ :name |
			stream
				nextPutAll: '</';
				nextPutAll: name;
				nextPut: $> ]
]

{ #category : 'initialization' }
HTML5Writer >> initialize [

	super initialize.
	isScripting := true.
	writesShadowRoots := false.
	nodes := OrderedCollection new.
	ends := OrderedCollection new
]

{ #category : 'testing' }
HTML5Writer >> isRawIn: aNode [
	"Answer whether the text in the node has no references."

	(aNode isNotNil and: [ aNode isElement and: [ aNode isHTML ] ]) ifFalse: [ ^ false ].
	^ (#( style script xmp iframe noembed noframes plaintext ) includes: aNode name) or: [
		  isScripting and: [ aNode isHTMLNamed: #noscript ] ]
]

{ #category : 'settings' }
HTML5Writer >> isScripting: aBoolean [
	"In a browser that runs scripts, the text in a noscript element is written as it is. It is so when I am new."

	isScripting := aBoolean
]

{ #category : 'testing' }
HTML5Writer >> isVoid: anElement [
	"An element that serializes as void: a void element of today, or one that was one."

	^ anElement isHTML and: [
		  #( area base basefont bgsound br col embed frame hr img input keygen link meta param source track wbr ) includes:
			  anElement name ]
]

{ #category : 'private' }
HTML5Writer >> referenceFor: aCharacter inAttribute: aBoolean [

	aCharacter == $& ifTrue: [ ^ '&amp;' ].
	aCharacter == $< ifTrue: [ ^ '&lt;' ].
	aCharacter == $> ifTrue: [ ^ '&gt;' ].
	aCharacter == NoBreakSpace ifTrue: [ ^ '&nbsp;' ].
	(aBoolean and: [ aCharacter == $" ]) ifTrue: [ ^ '&quot;' ].
	^ nil
]

{ #category : 'initialization' }
HTML5Writer >> stream: aStream [

	stream := aStream
]

{ #category : 'private' }
HTML5Writer >> wait: aNode end: aStringOrNil [
	"Write the node and those after it, and then the end tag with this name."

	nodes addLast: aNode.
	ends addLast: aStringOrNil
]

{ #category : 'writing' }
HTML5Writer >> write: aNode [
	"Write the node with all that is in it. A document or a fragment is only what is in it."

	aNode writeWith: self.
	self writeWaiting
]

{ #category : 'nodes' }
HTML5Writer >> writeChildrenOf: aNode [

	self wait: aNode firstChild end: nil
]

{ #category : 'nodes' }
HTML5Writer >> writeComment: aComment [

	stream
		nextPutAll: '<!--';
		nextPutAll: aComment data;
		nextPutAll: '-->'
]

{ #category : 'writing' }
HTML5Writer >> writeContentOf: aNode [
	"Write what is in the node."

	aNode writeContentWith: self.
	self writeWaiting
]

{ #category : 'nodes' }
HTML5Writer >> writeContentOfElement: anElement [

	(self isVoid: anElement) ifFalse: [ self writeContentOfElement: anElement end: nil ]
]

{ #category : 'private' }
HTML5Writer >> writeContentOfElement: anElement end: aStringOrNil [
	"What waits last is written first: a shadow root comes before the children."

	self wait: anElement contentNode firstChild end: aStringOrNil.
	(writesShadowRoots and: [ anElement shadowRoot isNotNil ]) ifTrue: [ self writeShadowRoot: anElement shadowRoot ]
]

{ #category : 'nodes' }
HTML5Writer >> writeDocumentType: aDocumentType [

	stream
		nextPutAll: '<!DOCTYPE ';
		nextPutAll: aDocumentType name;
		nextPut: $>
]

{ #category : 'nodes' }
HTML5Writer >> writeElement: anElement [

	stream
		nextPut: $<;
		nextPutAll: anElement name.
	anElement attributesDo: [ :each |
			stream space.
			stream nextPutAll: each name.
			stream nextPutAll: '="'.
			self writeEscaped: each value inAttribute: true.
			stream nextPut: $" ].
	stream nextPut: $>.
	(self isVoid: anElement) ifFalse: [ self writeContentOfElement: anElement end: anElement name ]
]

{ #category : 'private' }
HTML5Writer >> writeEscaped: aString inAttribute: aBoolean [

	| start |
	start := 1.
	1 to: aString size do: [ :index |
			(self referenceFor: (aString at: index) inAttribute: aBoolean) ifNotNil: [ :reference |
					stream next: index - start putAll: aString startingAt: start.
					stream nextPutAll: reference.
					start := index + 1 ] ].
	start = 1
		ifTrue: [ stream nextPutAll: aString ]
		ifFalse: [ stream next: aString size - start + 1 putAll: aString startingAt: start ]
]

{ #category : 'nodes' }
HTML5Writer >> writeProcessingInstruction: anInstruction [

	stream
		nextPutAll: '<?';
		nextPutAll: anInstruction target;
		space;
		nextPutAll: anInstruction data;
		nextPutAll: '?>'
]

{ #category : 'nodes' }
HTML5Writer >> writeShadowRoot: aShadowRoot [

	stream
		nextPutAll: '<template shadowrootmode="';
		nextPutAll: aShadowRoot mode;
		nextPut: $".
	aShadowRoot delegatesFocus ifTrue: [ stream nextPutAll: ' shadowrootdelegatesfocus=""' ].
	aShadowRoot isSerializable ifTrue: [ stream nextPutAll: ' shadowrootserializable=""' ].
	aShadowRoot hasManualSlots ifTrue: [ stream nextPutAll: ' shadowrootslotassignment="manual"' ].
	aShadowRoot isClonable ifTrue: [ stream nextPutAll: ' shadowrootclonable=""' ].
	aShadowRoot hasOwnElementRegistry ifTrue: [ stream nextPutAll: ' shadowrootcustomelementregistry=""' ].
	stream nextPut: $>.
	self wait: aShadowRoot firstChild end: 'template'
]

{ #category : 'nodes' }
HTML5Writer >> writeText: aText [

	(self isRawIn: aText parent)
		ifTrue: [ stream nextPutAll: aText data ]
		ifFalse: [ self writeEscaped: aText data inAttribute: false ]
]

{ #category : 'private' }
HTML5Writer >> writeWaiting [
	"I keep the next node of each element that is open, and do not call myself for a child, so a tree can be deeper than the stack of Pharo."

	[ nodes isEmpty ] whileFalse: [
			nodes last ifNil: [ self closeLast ] ifNotNil: [ :node |
					nodes at: nodes size put: node nextSibling.
					node writeWith: self ] ]
]

{ #category : 'settings' }
HTML5Writer >> writesShadowRoots: aBoolean [
	"Write the shadow roots as the template elements that declare them."

	writesShadowRoots := aBoolean
]
