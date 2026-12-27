"
I am text that goes to the result as it is: an element that stays as HTML, or what a rule of the program answered.

HTML in Markdown ends at an empty line, unless it is a comment, a `pre` or the like. So there must be an empty line after me when my end state is `#raw`.
"
Class {
	#name : 'HTML5RawBlock',
	#superclass : 'HTML5Block',
	#instVars : [
		'contents',
		'startState',
		'endState',
		'isRuled',
		'markup'
	],
	#category : 'HTML5-Markdown-Blocks',
	#package : 'HTML5-Markdown',
	#tag : 'Blocks'
}

{ #category : 'testing' }
HTML5RawBlock >> canFollow: aBlock [
	"Two blocks of HTML make one, which shows the same."

	aBlock isMarkup ifTrue: [ ^ self isMarkup ].
	^ startState == #block
		  ifTrue: [ super canFollow: aBlock ]
		  ifFalse: [ aBlock endState == #closed ]
]

{ #category : 'accessing' }
HTML5RawBlock >> contents [
	"The HTML of an element is written when I am, as a block around me can still become HTML as a whole. Most elements start a block only with their tag in a line of its own. An empty line after the tag would end that block, so I add no second line feed."

	| text size |
	contents ifNotNil: [ ^ contents ].
	text := markup markupOf: element.
	startState == #block ifTrue: [ ^ text ].
	size := (markup startTagOf: element) size.
	(text at: size + 1 ifAbsent: [ nil ]) == Character lf ifTrue: [ ^ text ].
	^ (text copyFrom: 1 to: size) , String lf , (text copyFrom: size + 1 to: text size)
]

{ #category : 'initialization' }
HTML5RawBlock >> contents: aString startState: aSymbol endState: anotherSymbol [
	"The first symbol is #block when a reader sees my start also in the line after a text. The second one is as for all blocks."

	contents := aString.
	startState := aSymbol.
	endState := anotherSymbol
]

{ #category : 'accessing' }
HTML5RawBlock >> endState [

	^ endState
]

{ #category : 'initialization' }
HTML5RawBlock >> initialize [

	super initialize.
	isRuled := false.
	startState := #block.
	endState := #raw
]

{ #category : 'testing' }
HTML5RawBlock >> isMarkup [
	"Answer whether I am HTML up to the next empty line."

	^ isRuled not and: [ endState == #raw and: [ startState == #block ] ]
]

{ #category : 'initialization' }
HTML5RawBlock >> node: aNode markup: aMarkupWriter [

	element := aNode.
	markup := aMarkupWriter.
	aNode isElement ifFalse: [ ^ endState := #closed ].
	(HTML5MarkupStart isBlockName: aNode name isStart: true) ifFalse: [ ^ startState := #text ].
	(HTML5MarkupStart isBlockName: aNode name isStart: false) ifFalse: [ endState := #closed ]
]

{ #category : 'initialization' }
HTML5RawBlock >> ruled: aString [
	"The string is from a rule of the program, and can be anything."

	isRuled := true.
	self contents: aString startState: #text endState: #raw
]

{ #category : 'writing' }
HTML5RawBlock >> writeWith: aWriter [

	aWriter writeRaw: self
]
