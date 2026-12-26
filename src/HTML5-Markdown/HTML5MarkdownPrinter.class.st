"
I write blocks as Markdown, in the styles of my `HTML5MarkdownWriter`.

A style does not fit in every place. Two lists next to each other would be one, so the second has another bullet:

```smalltalk
(HTML5Parser parse: '<ul><li>a</ul><ul><li>b</ul>') markdown lines. ""#('- a' '' '* b')""
```

In the same way, a fence is longer than any in the code, a line across the page is not made of the bullets before it, and code in the first line of an item has a fence also when the style is to indent it.
"
Class {
	#name : 'HTML5MarkdownPrinter',
	#superclass : 'HTML5OutlinePrinter',
	#category : 'HTML5-Markdown-Printing',
	#package : 'HTML5-Markdown',
	#tag : 'Printing'
}

{ #category : 'private' }
HTML5MarkdownPrinter >> canIndent: aCode [
	"Answer whether four spaces are enough for a reader. They are not after a text, a list or other code, and not next to a bullet. Some readers have trouble directly under a quote, and look at the block after such code as if it came after a text."

	| previous following |
	(aCode language isNil and: [ aCode lines isNotEmpty ]) ifFalse: [ ^ false ].
	(aCode lines first trim isEmpty or: [ aCode lines last trim isEmpty ]) ifTrue: [ ^ false ].
	(isAfterText or: [ lines isInOpenedLine ]) ifTrue: [ ^ false ].
	previous := openBlocks last previous.
	following := openBlocks last following.
	(following isNil or: [ following canInterruptText ]) ifFalse: [ ^ false ].
	^ previous isNil or: [ (previous takesIndentedLines or: [ previous isQuote and: [ isApart not ] ]) not ]
]

{ #category : 'private' }
HTML5MarkdownPrinter >> dashesFor: aSymbolOrNil [

	aSymbolOrNil == #left ifTrue: [ ^ ':--' ].
	aSymbolOrNil == #right ifTrue: [ ^ '--:' ].
	aSymbolOrNil == #center ifTrue: [ ^ ':-:' ].
	^ '---'
]

{ #category : 'private' }
HTML5MarkdownPrinter >> fenceFor: aCode [
	"Answer a line that is longer than any such line in the code. A language with a backtick in its name cannot follow backticks."

	| sign size |
	sign := (aCode language isNotNil and: [ aCode language includes: $` ])
		        ifTrue: [ $~ ]
		        ifFalse: [ writer fence first ].
	size := writer fence size.
	aCode lines do: [ :line |
			| start stop |
			start := 1.
			[ start <= line size and: [ (line at: start) == Space ] ] whileTrue: [ start := start + 1 ].
			stop := start.
			[ stop <= line size and: [ (line at: stop) == sign ] ] whileTrue: [ stop := stop + 1 ].
			size := size max: stop - start + 1 ].
	^ String new: size withAll: sign
]

{ #category : 'private' }
HTML5MarkdownPrinter >> indentFor: aMark [
	"Answer what the other lines of the item start with."

	^ String new: aMark size withAll: Space
]

{ #category : 'private' }
HTML5MarkdownPrinter >> isRuleConflict: aCharacter [
	"Answer whether a line of these signs would be more of the bullets before it, or the line under a heading."

	(isAfterText and: [ aCharacter == $- ]) ifTrue: [ ^ true ].
	^ lines isInOpenedLine and: [ (self numberOf: aCharacter atEndOf: lines openedText) > 0 ]
]

{ #category : 'private' }
HTML5MarkdownPrinter >> markOf: anItem in: aList at: anInteger [

	| mark |
	mark := aList isOrdered
		        ifTrue: [ writer numberMark ]
		        ifFalse: [ writer bullet ].
	mark := (String with: aList sign) , mark allButFirst.
	^ aList isOrdered
		  ifTrue: [ (aList numberAt: anInteger) printString , mark ]
		  ifFalse: [ mark ]
]

{ #category : 'private' }
HTML5MarkdownPrinter >> numberOf: aCharacter atEndOf: aString [
	"Answer how often the character is at the end, with only spaces between. A number or a quote sign before it starts a new line for a reader."

	| count |
	count := 0.
	aString reverseDo: [ :each |
			each == aCharacter
				ifTrue: [ count := count + 1 ]
				ifFalse: [ each == Space ifFalse: [ ^ count ] ] ].
	^ count
]

{ #category : 'private' }
HTML5MarkdownPrinter >> other: aCharacter [
	"Answer the sign for a list next to one with this sign."

	aCharacter == $. ifTrue: [ ^ $) ].
	aCharacter == $) ifTrue: [ ^ $. ].
	^ aCharacter == $-
		  ifTrue: [ $* ]
		  ifFalse: [ $- ]
]

{ #category : 'private' }
HTML5MarkdownPrinter >> signFor: aList [

	| previous |
	previous := openBlocks last previous.
	(previous isNotNil and: [ previous isList and: [ previous isOrdered = aList isOrdered ] ]) ifTrue: [ ^ self other: previous sign ].
	^ aList isOrdered
		  ifTrue: [ writer numberMark first ]
		  ifFalse: [ writer bullet first ]
]

{ #category : 'writing' }
HTML5MarkdownPrinter >> writeCode: aCode [

	| line |
	(writer codeStyle == #indented and: [ self canIndent: aCode ]) ifTrue: [
		^ lines indent: '    ' then: '    ' while: [ aCode lines do: [ :each | lines line: each ] ] ].
	line := self fenceFor: aCode.
	lines line: line , (aCode language ifNil: [ '' ]).
	aCode lines do: [ :each | lines line: each ].
	lines line: line
]

{ #category : 'writing blocks' }
HTML5MarkdownPrinter >> writeElementBlock: aBlock [

	| endTag |
	endTag := '</' , aBlock element name , '>'.
	aBlock isEmpty ifTrue: [ ^ lines line: aBlock startTag , (aBlock line ifNil: [ '' ]) , endTag ].
	lines
		line: aBlock startTag;
		line: ''.
	self open: aBlock isLoose: false ending: [
			lines
				line: '';
				line: endTag ]
]

{ #category : 'writing' }
HTML5MarkdownPrinter >> writeHeading: aHeading [
	"A line under the text needs an empty line before the text, or it would be under that before it too."

	| isUnderlined |
	isUnderlined := aHeading isMultiLine or: [
		                writer headingStyle == #setext and: [ aHeading underlined isNotNil and: [ isAfterText not ] ] ].
	isUnderlined ifTrue: [ ^ self writeUnderlined: aHeading ].
	lines line: ((String new: aHeading level withAll: $#) , ' ' , aHeading contents) trimRight
]

{ #category : 'writing' }
HTML5MarkdownPrinter >> writeItem: anItem [
	"Three bullets with nothing after them would be a line across the page."

	| list mark size |
	list := openBlocks last block.
	mark := self markOf: anItem in: list at: openBlocks last index.
	(anItem isEmpty and: [
		 lines isInOpenedLine and: [ list isOrdered not and: [ (self numberOf: list sign atEndOf: lines openedText) > 1 ] ] ]) ifTrue: [
			list sign: (self other: list sign).
			mark := self markOf: anItem in: list at: openBlocks last index ].
	size := lines indent: mark then: (self indentFor: mark).
	anItem isEmpty ifTrue: [ lines line: '' ].
	self open: anItem isLoose: list isLoose ending: [ lines outdentTo: size ]
]

{ #category : 'writing' }
HTML5MarkdownPrinter >> writeList: aList [

	aList sign: (self signFor: aList).
	self open: aList isLoose: aList isLoose ending: [ ]
]

{ #category : 'writing blocks' }
HTML5MarkdownPrinter >> writeRow: aRow size: anInteger [

	lines line: (String streamContents: [ :stream |
				 stream nextPut: $|.
				 1 to: anInteger do: [ :index |
						 stream space.
						 index <= aRow size ifTrue: [ stream nextPutAll: (aRow at: index) contents ].
						 stream nextPutAll: ' |' ] ])
]

{ #category : 'writing' }
HTML5MarkdownPrinter >> writeRule: aRule [

	lines line: ((self isRuleConflict: writer ruleMark first)
			 ifTrue: [ '___' ]
			 ifFalse: [ writer ruleMark ])
]

{ #category : 'writing' }
HTML5MarkdownPrinter >> writeTable: aTable [

	| size |
	size := aTable numberOfColumns.
	self writeRow: aTable header size: size.
	lines line: (String streamContents: [ :stream |
				 stream nextPut: $|.
				 aTable alignments do: [ :each |
						 stream
							 space;
							 nextPutAll: (self dashesFor: each);
							 nextPutAll: ' |' ] ]).
	aTable rows do: [ :each | self writeRow: each size: each size ]
]

{ #category : 'writing blocks' }
HTML5MarkdownPrinter >> writeUnderlined: aHeading [

	| size |
	size := (aHeading underlined splitOn: LineFeed) inject: 3 into: [ :most :each | most max: each size ].
	lines
		lines: aHeading underlined;
		line: (String new: size withAll: (aHeading level = 1
						  ifTrue: [ $= ]
						  ifFalse: [ $- ]))
]
