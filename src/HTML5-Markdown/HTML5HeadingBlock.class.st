"
I am a heading with a level from 1 to 6. My contents have more than one line only when the level is 1 or 2, because Markdown has a form for that.
"
Class {
	#name : 'HTML5HeadingBlock',
	#superclass : 'HTML5Block',
	#instVars : [
		'contents',
		'level',
		'underlined'
	],
	#category : 'HTML5-Markdown-Blocks',
	#package : 'HTML5-Markdown',
	#tag : 'Blocks'
}

{ #category : 'testing' }
HTML5HeadingBlock >> canFollow: aBlock [
	"The form for several lines starts as a text does."

	^ self isMultiLine
		  ifTrue: [ aBlock endState == #closed ]
		  ifFalse: [ super canFollow: aBlock ]
]

{ #category : 'accessing' }
HTML5HeadingBlock >> contents [

	^ contents
]

{ #category : 'initialization' }
HTML5HeadingBlock >> contents: aString level: anInteger [

	contents := aString.
	level := anInteger
]

{ #category : 'testing' }
HTML5HeadingBlock >> isMultiLine [

	^ underlined isNotNil and: [ underlined includes: Character lf ]
]

{ #category : 'accessing' }
HTML5HeadingBlock >> level [

	^ level
]

{ #category : 'accessing' }
HTML5HeadingBlock >> underlined [
	"Answer my text for the form with a line under it, or nil when I cannot have that form."

	^ underlined
]

{ #category : 'accessing' }
HTML5HeadingBlock >> underlined: aStringOrNil [

	underlined := aStringOrNil
]

{ #category : 'writing' }
HTML5HeadingBlock >> writeWith: aWriter [

	aWriter writeHeading: self
]
