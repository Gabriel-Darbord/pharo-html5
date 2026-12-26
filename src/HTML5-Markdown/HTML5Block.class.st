"
I am a block of a page as a text can show it: a paragraph, a heading, a list. `HTML5OutlineBuilder` makes me from the tree, and a writer writes me with `writeWith:`.

I know the element that I come from, or nil.

In a list without empty lines, blocks stand directly under each other. Then what ends one block and starts the next must be clear to a reader of Markdown. `endState` and `canFollow:` say so.
"
Class {
	#name : 'HTML5Block',
	#superclass : 'Object',
	#instVars : [
		'element'
	],
	#category : 'HTML5-Markdown-Blocks',
	#package : 'HTML5-Markdown',
	#tag : 'Blocks'
}

{ #category : 'testing' }
HTML5Block >> canFollow: aBlock [
	"Answer whether I can stand under this block without an empty line between us."

	^ aBlock endState ~~ #raw
]

{ #category : 'testing' }
HTML5Block >> canInterruptText [
	"Answer whether a reader sees my start also in the line after a text. Some readers look at the first blocks in a quote and in an item in the same way."

	| block |
	block := self.
	[ block isNil ] whileFalse: [
			block hasClearStart ifFalse: [ ^ false ].
			block := block firstBlock ].
	^ true
]

{ #category : 'accessing' }
HTML5Block >> element [

	^ element
]

{ #category : 'accessing' }
HTML5Block >> element: anElement [

	element := anElement
]

{ #category : 'accessing' }
HTML5Block >> endState [
	"Answer what a line under me would be without an empty line between us: more of my text for #text, more of my HTML or of my table for #raw, and a new block for #closed."

	^ #closed
]

{ #category : 'initialization' }
HTML5Block >> finish [
	"No more comes into me."

	
]

{ #category : 'accessing' }
HTML5Block >> firstBlock [
	"Answer the first block in me, or nil."

	^ nil
]

{ #category : 'testing' }
HTML5Block >> hasClearStart [
	"Answer whether my own sign starts a block also in the line after a text."

	^ true
]

{ #category : 'testing' }
HTML5Block >> isElementBlock [

	^ false
]

{ #category : 'testing' }
HTML5Block >> isIndented [
	"Answer whether I stand more to the right than what is before me."

	^ false
]

{ #category : 'testing' }
HTML5Block >> isItem [

	^ false
]

{ #category : 'testing' }
HTML5Block >> isList [

	^ false
]

{ #category : 'testing' }
HTML5Block >> isMarkup [

	^ false
]

{ #category : 'testing' }
HTML5Block >> isParagraph [
	"Answer whether I am the text of a p element."

	^ false
]

{ #category : 'testing' }
HTML5Block >> isPlainText [
	"Answer whether I am text that is in no element of its own."

	^ false
]

{ #category : 'testing' }
HTML5Block >> isQuote [

	^ false
]

{ #category : 'testing' }
HTML5Block >> isTextBlock [

	^ false
]

{ #category : 'testing' }
HTML5Block >> takesIndentedLines [
	"Answer whether a line after me that starts with four spaces is a part of me, also after an empty line."

	^ false
]

{ #category : 'writing' }
HTML5Block >> writeWith: aWriter [

	^ self subclassResponsibility
]
