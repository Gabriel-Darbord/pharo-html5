"
I am an item of a list. My task is `#done` or `#open` when I start with a checkbox, and nil otherwise.
"
Class {
	#name : 'HTML5ItemBlock',
	#superclass : 'HTML5ContainerBlock',
	#instVars : [
		'task',
		'box'
	],
	#category : 'HTML5-Markdown-Blocks',
	#package : 'HTML5-Markdown',
	#tag : 'Blocks'
}

{ #category : 'accessing' }
HTML5ItemBlock >> box [
	"Answer the input element that my task is from."

	^ box
]

{ #category : 'initialization' }
HTML5ItemBlock >> finish [
	"The box of a task stands at the start of its text."

	task ifNotNil: [
			(blocks isNotEmpty and: [ blocks first isTextBlock ]) ifFalse: [ blocks addFirst: (HTML5TextBlock new contents: '') ].
			blocks first contents: (self sign , ' ' , blocks first contents) trimRight ].
	super finish
]

{ #category : 'testing' }
HTML5ItemBlock >> isItem [

	^ true
]

{ #category : 'accessing' }
HTML5ItemBlock >> removeBlocks [
	"Answer the blocks that were in me."

	| removed |
	removed := blocks.
	blocks := OrderedCollection new.
	^ removed
]

{ #category : 'adding' }
HTML5ItemBlock >> removeTask [

	task := nil
]

{ #category : 'accessing' }
HTML5ItemBlock >> sign [

	^ task == #done
		  ifTrue: [ '[x]' ]
		  ifFalse: [ '[ ]' ]
]

{ #category : 'accessing' }
HTML5ItemBlock >> task [

	^ task
]

{ #category : 'accessing' }
HTML5ItemBlock >> task: aSymbol of: anElement [

	task := aSymbol.
	box := anElement
]

{ #category : 'writing' }
HTML5ItemBlock >> writeWith: aWriter [

	aWriter writeItem: self
]
