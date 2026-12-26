"
I am code in a line: the text of a `code` element that has only text in it.

The speller chooses my `form`: `#mark` for backticks, `#html` for tags, and `#nothing` for my text alone.
"
Class {
	#name : 'HTML5InlineCode',
	#superclass : 'HTML5InlineToken',
	#instVars : [
		'text',
		'form'
	],
	#category : 'HTML5-Markdown-Inlines',
	#package : 'HTML5-Markdown',
	#tag : 'Inlines'
}

{ #category : 'accessing' }
HTML5InlineCode >> firstKind [

	^ form == #nothing
		  ifTrue: [ HTML5CharacterKind of: text first ]
		  ifFalse: [ super firstKind ]
]

{ #category : 'accessing' }
HTML5InlineCode >> form [

	^ form
]

{ #category : 'accessing' }
HTML5InlineCode >> form: aSymbol [

	form := aSymbol
]

{ #category : 'initialization' }
HTML5InlineCode >> initialize [

	super initialize.
	form := #mark
]

{ #category : 'testing' }
HTML5InlineCode >> isCode [

	^ true
]

{ #category : 'testing' }
HTML5InlineCode >> isDropped [

	^ form == #nothing and: [ text isEmpty ]
]

{ #category : 'accessing' }
HTML5InlineCode >> lastKind [

	^ form == #nothing
		  ifTrue: [ HTML5CharacterKind of: text last ]
		  ifFalse: [ super lastKind ]
]

{ #category : 'writing' }
HTML5InlineCode >> spellWith: aSpeller [

	aSpeller spellCode: self
]

{ #category : 'accessing' }
HTML5InlineCode >> text [

	^ text
]

{ #category : 'accessing' }
HTML5InlineCode >> text: aString [

	text := aString
]
