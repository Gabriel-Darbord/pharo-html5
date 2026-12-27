"
I put the names of variables in the order in which somebody can compute their values: what a name needs comes before it. Names that need each other come together, as one group.

```smalltalk
| needs groups done |
needs := Dictionary newFromPairs: #( 'a' #( 'b' 'c' ) 'b' #( 'c' ) 'c' #( 'b' ) ).
groups := OrderedCollection new.
done := Set new.
HTML5StyleNameGroups new groupsFrom: 'a' do: [ :group :isCircle |
	| missing |
	missing := (needs at: group first) reject: [ :each | done includes: each ].
	(isCircle or: [ missing isEmpty ]) ifTrue: [
		done addAll: group.
		groups add: group sorted asArray -> isCircle ].
	missing ].
groups asArray printString. ""'{#(''b'' ''c'')->true. #(''a'')->false}'""
```

The block gets each name when I come to it, and it answers the names that it needs before. It gets the name again when they are done, and it can answer more names. So it does not have to know all of them at the start. When it answers none, the name is done too. A circle comes only once, and then I do not look at the answer.

This is the algorithm of Tarjan for the strongly connected components of a graph. A page can have a very long chain of variables, so I go in a loop and not deeper and deeper.

- `numbers` counts the names in the order in which I came to them.
- `lowest` has for each open name the smallest number of an open name that I can reach from it.
- `open` has the names that are in no group yet, in the order in which I came to them.
- `path` has the names on the way to where I am, each with a stream on what it needs.
- `circles` has the names that need themselves.
"
Class {
	#name : 'HTML5StyleNameGroups',
	#superclass : 'Object',
	#instVars : [
		'numbers',
		'lowest',
		'open',
		'path',
		'circles'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'private' }
HTML5StyleNameGroups >> enter: aName [
	"What the name needs, the block says later."

	| number |
	number := numbers size + 1.
	numbers at: aName put: number.
	lowest at: aName put: number.
	open addLast: aName.
	path addLast: aName -> #(  ) readStream
]

{ #category : 'private' }
HTML5StyleNameGroups >> finishAndDo: aBlock [
	"The last name on the path needs nothing more for now. When it reaches no open name before itself, the open names from here on are its group."

	| name number |
	name := path last key.
	number := lowest at: name.
	number = (numbers at: name) ifTrue: [
			| group isCircle needed |
			group := self groupOf: name.
			isCircle := group size > 1 or: [ circles includes: name ].
			needed := aBlock value: group value: isCircle.
			(isCircle or: [ needed isEmpty ]) ifFalse: [ ^ path last value: needed readStream ].
			open removeLast: group size.
			group do: [ :each | lowest removeKey: each ] ].
	path removeLast.
	path ifNotEmpty: [ self lower: path last key to: number ]
]

{ #category : 'private' }
HTML5StyleNameGroups >> follow: aName from: anotherName [
	"A name whose group is finished has no number in lowest."

	aName = anotherName ifTrue: [ circles add: aName ].
	(numbers includesKey: aName) ifFalse: [ ^ self enter: aName ].
	lowest at: aName ifPresent: [ self lower: anotherName to: (numbers at: aName) ]
]

{ #category : 'private' }
HTML5StyleNameGroups >> groupOf: aName [
	"Answer the open names from this one on."

	open last = aName ifTrue: [ ^ { aName } ].
	^ open last: open size - (open lastIndexOf: aName) + 1
]

{ #category : 'enumerating' }
HTML5StyleNameGroups >> groupsFrom: aName do: aBlock [
	"Evaluate the block with each group that this name needs, and at the end with its own group. The second argument says whether it is a circle. The block answers the names that are needed before."

	self enter: aName.
	[ path isEmpty ] whileFalse: [
			path last value atEnd
				ifTrue: [ self finishAndDo: aBlock ]
				ifFalse: [ self follow: path last value next from: path last key ] ]
]

{ #category : 'initialization' }
HTML5StyleNameGroups >> initialize [

	super initialize.
	numbers := Dictionary new.
	lowest := Dictionary new.
	open := OrderedCollection new.
	path := OrderedCollection new.
	circles := Set new
]

{ #category : 'private' }
HTML5StyleNameGroups >> lower: aName to: aNumber [

	lowest at: aName put: ((lowest at: aName) min: aNumber)
]
