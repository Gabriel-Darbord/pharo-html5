"
I am a piece of a line: a text, a picture, a line break, or the start or the end of an element such as `em`. An `HTML5InlineRun` has my kinds in the order of the page, and a speller writes them with `spellWith:`.
"
Class {
	#name : 'HTML5InlineToken',
	#superclass : 'Object',
	#category : 'HTML5-Markdown-Inlines',
	#package : 'HTML5-Markdown',
	#tag : 'Inlines'
}

{ #category : 'accessing' }
HTML5InlineToken >> firstKind [
	"Answer the kind of my first character: a sign, unless I am text."

	^ #punctuation
]

{ #category : 'testing' }
HTML5InlineToken >> isBreak [

	^ false
]

{ #category : 'testing' }
HTML5InlineToken >> isCode [

	^ false
]

{ #category : 'testing' }
HTML5InlineToken >> isDropped [
	"Answer whether the speller writes nothing for me."

	^ false
]

{ #category : 'testing' }
HTML5InlineToken >> isInvisible [
	"Answer whether I am only space."

	^ false
]

{ #category : 'testing' }
HTML5InlineToken >> isSpanEnd [

	^ false
]

{ #category : 'testing' }
HTML5InlineToken >> isSpanStart [

	^ false
]

{ #category : 'testing' }
HTML5InlineToken >> isText [

	^ false
]

{ #category : 'accessing' }
HTML5InlineToken >> lastKind [

	^ #punctuation
]

{ #category : 'accessing' }
HTML5InlineToken >> mark [
	"Answer the signs that I am written with, or nil."

	^ nil
]

{ #category : 'printing' }
HTML5InlineToken >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		space;
		print: self text
]

{ #category : 'writing' }
HTML5InlineToken >> spellWith: aSpeller [

	^ self subclassResponsibility
]

{ #category : 'testing' }
HTML5InlineToken >> startsMarkup [
	"Answer whether I start a block of HTML at the start of a line."

	^ false
]

{ #category : 'accessing' }
HTML5InlineToken >> text [

	^ ''
]
