"
I am a block of which a printer writes the parts. I know which part is next, whether empty lines go between the parts, and what to do after the last one.
"
Class {
	#name : 'HTML5OpenBlock',
	#superclass : 'Object',
	#instVars : [
		'block',
		'index',
		'isLoose',
		'ending'
	],
	#category : 'HTML5-Markdown-Printing',
	#package : 'HTML5-Markdown',
	#tag : 'Printing'
}

{ #category : 'instance creation' }
HTML5OpenBlock class >> block: aContainer isLoose: aBoolean ending: aBlock [

	^ self new
		  block: aContainer isLoose: aBoolean ending: aBlock;
		  yourself
]

{ #category : 'accessing' }
HTML5OpenBlock >> block [

	^ block
]

{ #category : 'initialization' }
HTML5OpenBlock >> block: aContainer isLoose: aBoolean ending: aBlock [
	"The block is evaluated after the last part."

	block := aContainer.
	isLoose := aBoolean.
	ending := aBlock.
	index := 0
]

{ #category : 'evaluating' }
HTML5OpenBlock >> end [

	ending value
]

{ #category : 'accessing' }
HTML5OpenBlock >> following [
	"Answer the part after the one that is written now, or nil."

	^ index < block blocks size ifTrue: [ block blocks at: index + 1 ]
]

{ #category : 'accessing' }
HTML5OpenBlock >> index [
	"Answer which part is written now, or 0 before the first one."

	^ index
]

{ #category : 'testing' }
HTML5OpenBlock >> isAtEnd [

	^ index = block blocks size
]

{ #category : 'testing' }
HTML5OpenBlock >> isLoose [

	^ isLoose
]

{ #category : 'accessing' }
HTML5OpenBlock >> next [

	index := index + 1.
	^ block blocks at: index
]

{ #category : 'accessing' }
HTML5OpenBlock >> previous [
	"Answer the part before the one that is written now, or nil."

	^ index > 1 ifTrue: [ block blocks at: index - 1 ]
]
