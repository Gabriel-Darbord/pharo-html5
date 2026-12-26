"
I am text in a line. My white space is already that of the screen: one space between words. The run adds to me as long as no other token comes.
"
Class {
	#name : 'HTML5InlineText',
	#superclass : 'HTML5InlineToken',
	#instVars : [
		'buffer'
	],
	#category : 'HTML5-Markdown-Inlines',
	#package : 'HTML5-Markdown',
	#tag : 'Inlines'
}

{ #category : 'changing' }
HTML5InlineText >> append: aString from: start to: stop [

	buffer append: aString from: start to: stop
]

{ #category : 'accessing' }
HTML5InlineText >> firstKind [

	^ HTML5CharacterKind of: self text first
]

{ #category : 'initialization' }
HTML5InlineText >> initialize [

	super initialize.
	buffer := HTML5TextBuffer new
]

{ #category : 'testing' }
HTML5InlineText >> isInvisible [

	^ self text allSatisfy: [ :each | (HTML5CharacterKind of: each) == #space ]
]

{ #category : 'testing' }
HTML5InlineText >> isText [

	^ true
]

{ #category : 'accessing' }
HTML5InlineText >> lastKind [

	^ HTML5CharacterKind of: self text last
]

{ #category : 'writing' }
HTML5InlineText >> spellWith: aSpeller [

	aSpeller spellText: self
]

{ #category : 'changing' }
HTML5InlineText >> takeBlankEnd [
	"Take the spaces at my end away, and answer them. No-break spaces and the like count."

	| text size |
	text := self text.
	size := text size.
	[ size > 0 and: [ (HTML5CharacterKind of: (text at: size)) == #space ] ] whileTrue: [ size := size - 1 ].
	size = text size ifTrue: [ ^ '' ].
	buffer := HTML5TextBuffer copyOf: text from: 1 to: size.
	^ text copyFrom: size + 1 to: text size
]

{ #category : 'accessing' }
HTML5InlineText >> text [

	^ buffer contents
]
