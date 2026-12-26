"
I am a picture: its address, the text that stands for it, and a title or nil.
"
Class {
	#name : 'HTML5InlineImage',
	#superclass : 'HTML5InlineToken',
	#instVars : [
		'address',
		'alternative',
		'title'
	],
	#category : 'HTML5-Markdown-Inlines',
	#package : 'HTML5-Markdown',
	#tag : 'Inlines'
}

{ #category : 'accessing' }
HTML5InlineImage >> address [

	^ address
]

{ #category : 'initialization' }
HTML5InlineImage >> address: aString alternative: anotherString title: aStringOrNil [

	address := aString.
	alternative := anotherString.
	title := aStringOrNil
]

{ #category : 'accessing' }
HTML5InlineImage >> alternative [
	"Answer the text that stands for me."

	^ alternative
]

{ #category : 'writing' }
HTML5InlineImage >> spellWith: aSpeller [

	aSpeller spellImage: self
]

{ #category : 'accessing' }
HTML5InlineImage >> text [

	^ alternative
]

{ #category : 'accessing' }
HTML5InlineImage >> title [

	^ title
]
