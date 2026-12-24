"
I write a tree in the format of the tree construction tests: a line for each node, with two spaces for each of its parents.

```smalltalk
(HTML5TreeDump of: (HTML5Parser parseFragment: '<p id=a>')) lines asArray. ""#('| <p>' '|   id=""""a""""')""
```
"
Class {
	#name : 'HTML5TreeDump',
	#superclass : 'Object',
	#instVars : [
		'stream'
	],
	#category : 'HTML5-Tests-Support',
	#package : 'HTML5-Tests',
	#tag : 'Support'
}

{ #category : 'dumping' }
HTML5TreeDump class >> of: aNode [

	^ self new dump: aNode
]

{ #category : 'private' }
HTML5TreeDump >> addChildrenOf: aNode level: anInteger to: waiting [

	aNode children reverseDo: [ :each | waiting addLast: each -> anInteger ]
]

{ #category : 'dumping' }
HTML5TreeDump >> dump: aNode [
	"Each node on the way has the number of its parents. The nodes wait in a stack, because a tree can be deep."

	stream := WriteStream on: String new.
	self dumpAll: [ :waiting | self addChildrenOf: aNode level: 0 to: waiting ].
	^ stream contents
]

{ #category : 'private' }
HTML5TreeDump >> dumpAll: aBlock [

	| waiting |
	waiting := OrderedCollection new.
	aBlock value: waiting.
	[ waiting isEmpty ] whileFalse: [
			| entry |
			entry := waiting removeLast.
			self write: entry key level: entry value to: waiting ]
]

{ #category : 'private' }
HTML5TreeDump >> is: aName before: anotherName [
	"Compare the codes of the characters."

	1 to: (aName size min: anotherName size) do: [ :index |
		(aName at: index) = (anotherName at: index) ifFalse: [ ^ (aName at: index) asInteger < (anotherName at: index) asInteger ] ].
	^ aName size <= anotherName size
]

{ #category : 'private' }
HTML5TreeDump >> nameOf: anAttribute [
	"Answer the name with that of its namespace, and the value."

	| name |
	name := anAttribute namespace ifNil: [ anAttribute name ] ifNotNil: [ :namespace |
			        '{1} {2}' format: {
					        namespace.
					        anAttribute localName } ].
	^ name -> anAttribute value
]

{ #category : 'private' }
HTML5TreeDump >> startLine: anInteger [

	stream position > 0 ifTrue: [ stream lf ].
	stream nextPutAll: '| '.
	anInteger timesRepeat: [ stream nextPutAll: '  ' ]
]

{ #category : 'private' }
HTML5TreeDump >> write: aNode level: anInteger to: waiting [

	self startLine: anInteger.
	aNode isString ifTrue: [ ^ stream nextPutAll: aNode ].
	aNode isElement ifTrue: [ ^ self writeElement: aNode level: anInteger to: waiting ].
	aNode isText ifTrue: [
			^ stream
				  nextPut: $";
				  nextPutAll: aNode data;
				  nextPut: $" ].
	aNode isComment ifTrue: [
			^ stream
				  nextPutAll: '<!-- ';
				  nextPutAll: aNode data;
				  nextPutAll: ' -->' ].
	aNode isDocumentType ifTrue: [ ^ self writeDocumentType: aNode ].
	stream print: aNode
]

{ #category : 'private' }
HTML5TreeDump >> writeDocumentType: aNode [

	stream
		nextPutAll: '<!DOCTYPE ';
		nextPutAll: aNode name.
	(aNode publicIdentifier isEmpty and: [ aNode systemIdentifier isEmpty ]) ifFalse: [
			stream
				nextPutAll: ' "';
				nextPutAll: aNode publicIdentifier;
				nextPutAll: '" "';
				nextPutAll: aNode systemIdentifier;
				nextPut: $" ].
	stream nextPut: $>
]

{ #category : 'private' }
HTML5TreeDump >> writeElement: anElement level: anInteger to: waiting [

	stream
		nextPut: $<;
		nextPutAll: (anElement isHTML
				 ifTrue: [ '' ]
				 ifFalse: [
						 anElement isSVG
							 ifTrue: [ 'svg ' ]
							 ifFalse: [ 'math ' ] ]);
		nextPutAll: anElement name;
		nextPut: $>.
	((anElement attributes asArray collect: [ :each | self nameOf: each ]) sort: [ :a :b | self is: a key before: b key ]) do: [
			:each |
			self startLine: anInteger + 1.
			stream
				nextPutAll: each key;
				nextPutAll: '="';
				nextPutAll: each value;
				nextPut: $" ].
	self addChildrenOf: anElement level: anInteger + 1 to: waiting.
	anElement isTemplate ifFalse: [ ^ self ].
	self addChildrenOf: anElement content level: anInteger + 2 to: waiting.
	waiting addLast: 'content' -> (anInteger + 1)
]
