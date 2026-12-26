"
I am the place where an `HTML5InlineSpan` starts in a run. A span that goes over several paragraphs starts in each of them.

The speller chooses how each of my places is written: my `form` is `#mark` for signs such as `**`, which are then my `mark`, `#html` for tags, and `#nothing` for text without either.
"
Class {
	#name : 'HTML5SpanStart',
	#superclass : 'HTML5InlineToken',
	#instVars : [
		'span',
		'mark',
		'form',
		'index',
		'endIndex'
	],
	#category : 'HTML5-Markdown-Inlines',
	#package : 'HTML5-Markdown',
	#tag : 'Inlines'
}

{ #category : 'accessing' }
HTML5SpanStart >> endIndex [
	"Answer the place in the run where I end."

	^ endIndex
]

{ #category : 'accessing' }
HTML5SpanStart >> endIndex: anInteger [

	endIndex := anInteger
]

{ #category : 'accessing' }
HTML5SpanStart >> form [

	^ form
]

{ #category : 'accessing' }
HTML5SpanStart >> form: aSymbol [

	form := aSymbol
]

{ #category : 'accessing' }
HTML5SpanStart >> index [

	^ index
]

{ #category : 'accessing' }
HTML5SpanStart >> index: anInteger [

	index := anInteger
]

{ #category : 'initialization' }
HTML5SpanStart >> initialize [

	super initialize.
	form := #mark
]

{ #category : 'testing' }
HTML5SpanStart >> isDropped [

	^ form == #nothing
]

{ #category : 'testing' }
HTML5SpanStart >> isSpanStart [

	^ true
]

{ #category : 'accessing' }
HTML5SpanStart >> mark [

	^ mark
]

{ #category : 'accessing' }
HTML5SpanStart >> mark: aStringOrNil [

	mark := aStringOrNil
]

{ #category : 'accessing' }
HTML5SpanStart >> span [

	^ span
]

{ #category : 'accessing' }
HTML5SpanStart >> span: aSpan [

	span := aSpan
]

{ #category : 'writing' }
HTML5SpanStart >> spellWith: aSpeller [

	aSpeller spellStart: self
]
