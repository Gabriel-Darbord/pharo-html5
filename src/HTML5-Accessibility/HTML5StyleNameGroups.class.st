"
I put the names of variables in the order in which somebody can compute their values: what a name needs comes before it. Names that need each other come together, as one group.

```smalltalk
| needs groups |
needs := Dictionary newFromPairs: #( 'a' #( 'b' 'c' ) 'b' #( 'c' ) 'c' #( 'b' ) ).
groups := OrderedCollection new.
(HTML5StyleNameGroups needs: [ :name | needs at: name ]) groupsFrom: 'a' do: [ :group | groups add: group sorted asArray ].
groups asArray. ""#(#('b' 'c') #('a'))""
```

This is the algorithm of Tarjan for the strongly connected components of a graph. A page can have a very long chain of variables, so I go in a loop and not deeper and deeper.

- `numbers` counts the names in the order in which I came to them.
- `lowest` has for each open name the smallest number of an open name that I can reach from it.
- `open` has the names that are in no group yet, in the order in which I came to them.
- `path` has the names on the way to where I am, each with a stream on what it needs.
"
Class {
	#name : 'HTML5StyleNameGroups',
	#superclass : 'Object',
	#instVars : [
		'needs',
		'numbers',
		'lowest',
		'open',
		'path'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'instance creation' }
HTML5StyleNameGroups class >> needs: aBlock [
	"The block answers the names that a name needs."

	^ self new
		  needs: aBlock;
		  yourself
]

{ #category : 'private' }
HTML5StyleNameGroups >> enter: aName [

	| number |
	number := numbers size + 1.
	numbers at: aName put: number.
	lowest at: aName put: number.
	open addLast: aName.
	path addLast: aName -> (needs value: aName) readStream
]

{ #category : 'private' }
HTML5StyleNameGroups >> follow: aName from: anotherName [
	"A name whose group is finished has no number in lowest."

	(numbers includesKey: aName) ifFalse: [ ^ self enter: aName ].
	lowest at: aName ifPresent: [ self lower: anotherName to: (numbers at: aName) ]
]

{ #category : 'enumerating' }
HTML5StyleNameGroups >> groupsFrom: aName do: aBlock [
	"Evaluate the block with each group of names that this one needs, and at the end with its own group."

	self enter: aName.
	[ path isEmpty ] whileFalse: [
			path last value atEnd
				ifTrue: [ self leaveAndDo: aBlock ]
				ifFalse: [ self follow: path last value next from: path last key ] ]
]

{ #category : 'initialization' }
HTML5StyleNameGroups >> initialize [

	super initialize.
	numbers := Dictionary new.
	lowest := Dictionary new.
	open := OrderedCollection new.
	path := OrderedCollection new
]

{ #category : 'private' }
HTML5StyleNameGroups >> leaveAndDo: aBlock [
	"When no open name before this one can be reached from it, the open names from here on are its group."

	| name number group |
	name := path removeLast key.
	number := lowest at: name.
	path ifNotEmpty: [ self lower: path last key to: number ].
	number = (numbers at: name) ifFalse: [ ^ self ].
	group := OrderedCollection new.
	[
		group add: open removeLast.
		lowest removeKey: group last.
		group last = name ] whileFalse.
	aBlock value: group
]

{ #category : 'private' }
HTML5StyleNameGroups >> lower: aName to: aNumber [

	lowest at: aName put: ((lowest at: aName) min: aNumber)
]

{ #category : 'initialization' }
HTML5StyleNameGroups >> needs: aBlock [

	needs := aBlock
]
