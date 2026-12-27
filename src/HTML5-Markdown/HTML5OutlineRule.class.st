"
I am a rule of a program for some elements: a CSS selector, and what to write for an element that it matches.

My action is a block with the element, or with the element and the text of what is in it. The block answers a string, which goes into the text as it is, or nil for an element that needs no rule after all.

```smalltalk
| writer |
writer := HTML5MarkdownWriter new.
writer on: 'span.key' do: [ :element :content | '[[' , content , ']]' ].
writer textOf: (HTML5Parser parse: '<p>Press <span class=""key"">Enter</span>.'). ""'Press [[Enter]].'""
```
"
Class {
	#name : 'HTML5OutlineRule',
	#superclass : 'Object',
	#instVars : [
		'selector',
		'action'
	],
	#category : 'HTML5-Markdown-Writing',
	#package : 'HTML5-Markdown',
	#tag : 'Writing'
}

{ #category : 'instance creation' }
HTML5OutlineRule class >> selector: aSelector action: aBlock [

	^ self new
		  selector: aSelector action: aBlock;
		  yourself
]

{ #category : 'accessing' }
HTML5OutlineRule >> elementsIn: aNode [
	"Answer the elements that I am for: the node itself, or some in it."

	| elements |
	elements := selector allIn: aNode.
	(aNode isElement and: [ selector matches: aNode ]) ifTrue: [ elements := { aNode } , elements ].
	^ elements
]

{ #category : 'testing' }
HTML5OutlineRule >> needsContent [

	^ action numArgs > 1
]

{ #category : 'initialization' }
HTML5OutlineRule >> selector: aSelector action: aBlock [

	aBlock numArgs > 2 ifTrue: [ ^ self error: 'The block of a rule has the element and its content' ].
	selector := aSelector.
	action := aBlock
]

{ #category : 'evaluating' }
HTML5OutlineRule >> textFor: anElement content: aStringOrNil [
	"Answer the text for the element, or nil when it is to be treated as if I were not there. A block can end its lines as Pharo does, with a carriage return, but each line must get the signs of the lists and quotes around it."

	| text |
	text := self needsContent
		        ifTrue: [ action value: anElement value: aStringOrNil ]
		        ifFalse: [ action cull: anElement ].
	^ text ifNotNil: [ text withUnixLineEndings ]
]
