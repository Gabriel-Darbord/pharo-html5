"
I am the attributes of a tag or of an element, in the order of the page. No two of them have the same name.

A few names are found faster by looking at each. From `indexThreshold` attributes on I keep a dictionary too, because a page can put a hundred thousand attributes in one tag.
"
Class {
	#name : 'HTML5Attributes',
	#superclass : 'Object',
	#instVars : [
		'items',
		'index'
	],
	#category : 'HTML5-Nodes',
	#package : 'HTML5',
	#tag : 'Nodes'
}

{ #category : 'adding' }
HTML5Attributes >> add: anAttribute [
	"The name must be new."

	items addLast: anAttribute.
	index ifNotNil: [ ^ index at: anAttribute name put: anAttribute ].
	items size > self indexThreshold ifTrue: [ self makeIndex ]
]

{ #category : 'converting' }
HTML5Attributes >> asArray [

	^ items asArray
]

{ #category : 'converting' }
HTML5Attributes >> collect: aBlock [
	"Answer attributes with the answers of the block, which must keep the names different."

	| result |
	result := self class new.
	items do: [ :each | result add: (aBlock value: each) ].
	^ result
]

{ #category : 'enumerating' }
HTML5Attributes >> do: aBlock [

	items do: aBlock
]

{ #category : 'testing' }
HTML5Attributes >> includesName: aString [

	^ (self named: aString) isNotNil
]

{ #category : 'accessing' }
HTML5Attributes >> indexThreshold [

	^ 12
]

{ #category : 'initialization' }
HTML5Attributes >> initialize [

	super initialize.
	items := OrderedCollection new: 4
]

{ #category : 'testing' }
HTML5Attributes >> isEmpty [

	^ items isEmpty
]

{ #category : 'private' }
HTML5Attributes >> makeIndex [

	index := Dictionary new: items size * 2.
	items do: [ :each | index at: each name put: each ]
]

{ #category : 'accessing' }
HTML5Attributes >> named: aString [
	"Answer the attribute, or nil."

	index ifNotNil: [ ^ index at: aString ifAbsent: [ nil ] ].
	items do: [ :each | (each name == aString or: [ each name = aString ]) ifTrue: [ ^ each ] ].
	^ nil
]

{ #category : 'copying' }
HTML5Attributes >> postCopy [

	super postCopy.
	items := items collect: [ :each | each copy ].
	index ifNotNil: [ self makeIndex ]
]

{ #category : 'adding' }
HTML5Attributes >> put: anAttribute [
	"Replace the attribute of the same name, or add it at the end."

	(self named: anAttribute name) ifNil: [ self add: anAttribute ] ifNotNil: [ :old |
			items at: (items indexOf: old) put: anAttribute.
			index ifNotNil: [ index at: anAttribute name put: anAttribute ] ]
]

{ #category : 'removing' }
HTML5Attributes >> removeNamed: aString [
	"Answer the attribute, or nil when there was none."

	| old |
	old := self named: aString.
	old ifNil: [ ^ nil ].
	items remove: old.
	index ifNotNil: [ index removeKey: aString ].
	^ old
]

{ #category : 'accessing' }
HTML5Attributes >> size [

	^ items size
]
