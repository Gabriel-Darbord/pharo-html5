"
I am a block with other blocks in me. The page as a whole is one of my direct instances.

When the last block is in me, `finish` finds out whether two of them must have an empty line between them, and how I end. It asks my children only, which are finished then, so no message goes down a deep tree.
"
Class {
	#name : 'HTML5ContainerBlock',
	#superclass : 'HTML5Block',
	#instVars : [
		'blocks',
		'endState',
		'needsEmptyLines'
	],
	#category : 'HTML5-Markdown-Blocks',
	#package : 'HTML5-Markdown',
	#tag : 'Blocks'
}

{ #category : 'adding' }
HTML5ContainerBlock >> add: aBlock [

	blocks add: aBlock
]

{ #category : 'adding' }
HTML5ContainerBlock >> addItem: anItem [
	"An li element that is in no list shows a bullet all the same. Those that follow each other make a list."

	(blocks isNotEmpty and: [ blocks last isList and: [ blocks last isImplicit ] ]) ifFalse: [ blocks add: HTML5ListBlock implicit ].
	blocks last addItem: anItem
]

{ #category : 'accessing' }
HTML5ContainerBlock >> blocks [

	^ blocks
]

{ #category : 'accessing' }
HTML5ContainerBlock >> endState [
	"A line under me is not in my last block, unless that is a text: a reader takes the line for more of it."

	^ endState
]

{ #category : 'private' }
HTML5ContainerBlock >> findNeedForEmptyLines [

	| previous |
	blocks do: [ :each |
			each isElementBlock ifTrue: [ ^ true ].
			(previous isNotNil and: [ (each canFollow: previous) not ]) ifTrue: [ ^ true ].
			previous := each ].
	^ false
]

{ #category : 'initialization' }
HTML5ContainerBlock >> finish [

	(blocks isNotEmpty and: [ blocks anySatisfy: [ :each | each isList and: [ each isImplicit ] ] ]) ifTrue: [
		blocks do: [ :each | (each isList and: [ each isImplicit ]) ifTrue: [ each finish ] ] ].
	needsEmptyLines := self findNeedForEmptyLines.
	endState := (blocks isNotEmpty and: [ blocks last endState == #text ])
		            ifTrue: [ #text ]
		            ifFalse: [ #closed ]
]

{ #category : 'accessing' }
HTML5ContainerBlock >> firstBlock [

	^ blocks isNotEmpty ifTrue: [ blocks first ]
]

{ #category : 'initialization' }
HTML5ContainerBlock >> initialize [

	super initialize.
	blocks := OrderedCollection new.
	needsEmptyLines := false.
	endState := #closed
]

{ #category : 'testing' }
HTML5ContainerBlock >> isEmpty [

	^ blocks isEmpty
]

{ #category : 'testing' }
HTML5ContainerBlock >> needsEmptyLines [
	"Answer whether two of my blocks cannot stand directly under each other."

	^ needsEmptyLines
]

{ #category : 'writing' }
HTML5ContainerBlock >> writeWith: aWriter [

	aWriter writeContainer: self
]
