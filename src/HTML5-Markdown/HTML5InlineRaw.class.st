"
I am text that goes to the result as it is: a tag that stays as HTML, or what a rule of the program answered.
"
Class {
	#name : 'HTML5InlineRaw',
	#superclass : 'HTML5InlineToken',
	#instVars : [
		'contents'
	],
	#category : 'HTML5-Markdown-Inlines',
	#package : 'HTML5-Markdown',
	#tag : 'Inlines'
}

{ #category : 'accessing' }
HTML5InlineRaw >> contents: aString [
	"The string is not empty."

	contents := aString
]

{ #category : 'accessing' }
HTML5InlineRaw >> firstKind [

	^ HTML5CharacterKind of: contents first
]

{ #category : 'accessing' }
HTML5InlineRaw >> lastKind [

	^ HTML5CharacterKind of: contents last
]

{ #category : 'writing' }
HTML5InlineRaw >> spellWith: aSpeller [

	aSpeller spellRaw: contents
]

{ #category : 'testing' }
HTML5InlineRaw >> startsMarkup [

	^ contents first == $< and: [ HTML5MarkupStart is: contents afterText: true ]
]

{ #category : 'accessing' }
HTML5InlineRaw >> text [

	^ contents
]
