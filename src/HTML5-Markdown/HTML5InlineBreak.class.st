"
I am a line break: a `br` element, or the border between two blocks in a cell of a table.
"
Class {
	#name : 'HTML5InlineBreak',
	#superclass : 'HTML5InlineToken',
	#category : 'HTML5-Markdown-Inlines',
	#package : 'HTML5-Markdown',
	#tag : 'Inlines'
}

{ #category : 'accessing' }
HTML5InlineBreak >> firstKind [

	^ #space
]

{ #category : 'testing' }
HTML5InlineBreak >> isBreak [

	^ true
]

{ #category : 'testing' }
HTML5InlineBreak >> isInvisible [

	^ true
]

{ #category : 'accessing' }
HTML5InlineBreak >> lastKind [

	^ #space
]

{ #category : 'writing' }
HTML5InlineBreak >> spellWith: aSpeller [

	aSpeller spellBreak
]
