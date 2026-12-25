"
I write a page as Markdown, by CommonMark 0.31.2, with the tables, the strikethrough and the task lists of GitHub.

```smalltalk
| writer |
writer := HTML5MarkdownWriter new.
writer headingStyle: #setext; bullet: '*   '; emphasisMark: '_'.
(writer textOf: (HTML5Parser parse: '<h1>Cats</h1><ul><li>are <em>nice</em>')) lines. ""#('Cats' '====' '' '*   are _nice_')""
```

Markdown has no form for some elements, such as `sub`, or a cell over two columns. By default they stay in the text as HTML, without what is only for scripts and style sheets. With `keepNoHTML` they become plain text, and I report them as `losses`. With `keepAllHTML` a reader of Markdown gets the same tree back.

I am not a sanitizer: the text and the addresses are those of the page.
"
Class {
	#name : 'HTML5MarkdownWriter',
	#superclass : 'HTML5OutlineWriter',
	#instVars : [
		'markupMode',
		'isGitHub',
		'headingStyle',
		'bullet',
		'numberMark',
		'codeStyle',
		'fence',
		'emphasisMark',
		'strongMark',
		'ruleMark',
		'lineBreakStyle',
		'linkStyle',
		'preservesSpacesInCode'
	],
	#category : 'HTML5-Markdown-Writing',
	#package : 'HTML5-Markdown',
	#tag : 'Writing'
}

{ #category : 'private' }
HTML5MarkdownWriter >> builderClass [

	^ self isFaithful
		  ifTrue: [ HTML5FaithfulBuilder ]
		  ifFalse: [ HTML5OutlineBuilder ]
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> bullet [

	^ bullet
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> bullet: aString [
	"What an item of a list starts with: one of the signs - * and +, and one to four spaces."

	self check: aString is: (('-*+' includes: (aString at: 1 ifAbsent: [ nil ])) and: [ self hasSpaces: aString allButFirst ]).
	bullet := aString
]

{ #category : 'private' }
HTML5MarkdownWriter >> check: aValue in: someValues [

	self check: aValue is: (someValues includes: aValue)
]

{ #category : 'private' }
HTML5MarkdownWriter >> check: aValue is: aBoolean [

	aBoolean ifFalse: [ self error: 'Markdown has no such style: ' , aValue printString ]
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> codeStyle [

	^ codeStyle
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> codeStyle: aSymbol [
	"#fenced for code between two fences, or #indented for code with four spaces before each line, where that is possible."

	self check: aSymbol in: #( #fenced #indented ).
	codeStyle := aSymbol
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> emphasisMark: aString [
	"The signs around an emphasis: * or _. Where one does not work, the other one is taken."

	self check: aString in: #( '*' '_' ).
	emphasisMark := aString
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> fence [

	^ fence
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> fence: aString [
	"The line before and after code: three or more signs ` or ~. It gets longer when the code has such a line."

	self
		check: aString
		is: (aString size > 2 and: [ ('`~' includes: aString first) and: [ aString allSatisfy: [ :each | each == aString first ] ] ]).
	fence := aString
]

{ #category : 'private' }
HTML5MarkdownWriter >> hasSpaces: aString [

	^ (aString size between: 1 and: 4) and: [ aString allSatisfy: [ :each | each == Character space ] ]
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> headingStyle [

	^ headingStyle
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> headingStyle: aSymbol [
	"#atx for signs # before the heading, or #setext for a line under those of the first two levels."

	self check: aSymbol in: #( #atx #setext ).
	headingStyle := aSymbol
]

{ #category : 'initialization' }
HTML5MarkdownWriter >> initialize [

	super initialize.
	markupMode := #meaningful.
	isGitHub := true.
	headingStyle := #atx.
	bullet := '- '.
	numberMark := '. '.
	codeStyle := #fenced.
	fence := '```'.
	emphasisMark := '*'.
	strongMark := '**'.
	ruleMark := '***'.
	lineBreakStyle := #backslash.
	linkStyle := #inline.
	preservesSpacesInCode := false
]

{ #category : 'testing' }
HTML5MarkdownWriter >> isFaithful [

	^ markupMode == #all
]

{ #category : 'testing' }
HTML5MarkdownWriter >> isGitHub [

	^ isGitHub
]

{ #category : 'accessing' }
HTML5MarkdownWriter >> isGitHub: aBoolean [
	"Whether the reader knows the tables, the strikethrough and the task lists of GitHub. If not, only CommonMark is written."

	isGitHub := aBoolean
]

{ #category : 'accessing' }
HTML5MarkdownWriter >> keepAllHTML [
	"Write as HTML whatever Markdown would change, and leave nothing out: a reader gets the same tree back."

	markupMode := #all
]

{ #category : 'rules' }
HTML5MarkdownWriter >> keepAsHTML: aSelector [
	"Write the elements that this CSS selector matches as HTML."

	| markup |
	markup := HTML5MarkupWriter for: self.
	self
		on: aSelector
		do: [ :element |
				markup isInline: (HTML5Display of: element) == #inline.
				markup markupOf: element ]
]

{ #category : 'accessing' }
HTML5MarkdownWriter >> keepMeaningfulHTML [
	"Write as HTML what says something that Markdown cannot say. It is so when I am new."

	markupMode := #meaningful
]

{ #category : 'accessing' }
HTML5MarkdownWriter >> keepNoHTML [
	"Write text for what Markdown cannot say. What is lost is in my losses. A line break in a cell or a small heading becomes a space, and that is not among them."

	markupMode := #none
]

{ #category : 'testing' }
HTML5MarkdownWriter >> keepsMarkup [

	^ markupMode ~~ #none
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> lineBreakStyle [

	^ lineBreakStyle
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> lineBreakStyle: aSymbol [
	"How a line ends inside a paragraph: with a #backslash or with two #spaces."

	self check: aSymbol in: #( #backslash #spaces ).
	lineBreakStyle := aSymbol
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> linkStyle [

	^ linkStyle
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> linkStyle: aSymbol [
	"Where the address of a link stands: #inline after its text, or at the end of the page. There the link has a number with #numbered: [text][1], and its text as the label with #collapsed: [text][] and with #shortcut: [text]."

	self check: aSymbol in: #( #inline #numbered #collapsed #shortcut ).
	linkStyle := aSymbol
]

{ #category : 'private' }
HTML5MarkdownWriter >> marksFor: aSymbol [
	"Answer the signs for an emphasis, the best first."

	aSymbol == #emphasis ifTrue: [
			^ emphasisMark = '*'
				  ifTrue: [ #( '*' '_' ) ]
				  ifFalse: [ #( '_' '*' ) ] ].
	aSymbol == #strong ifTrue: [
			^ strongMark = '**'
				  ifTrue: [ #( '**' '__' ) ]
				  ifFalse: [ #( '__' '**' ) ] ].
	^ isGitHub
		  ifTrue: [ #( '~~' ) ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> numberMark [

	^ numberMark
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> numberMark: aString [
	"What comes after the number of an item: a dot or a parenthesis, and one to four spaces."

	self check: aString is: (('.)' includes: (aString at: 1 ifAbsent: [ nil ])) and: [ self hasSpaces: aString allButFirst ]).
	numberMark := aString
]

{ #category : 'testing' }
HTML5MarkdownWriter >> preservesSpacesInCode [

	^ preservesSpacesInCode
]

{ #category : 'accessing' }
HTML5MarkdownWriter >> preservesSpacesInCode: aBoolean [
	"Whether several spaces in a code element stay in the Markdown. A browser shows one, and so do I when I am new."

	preservesSpacesInCode := aBoolean
]

{ #category : 'private' }
HTML5MarkdownWriter >> printerClass [

	^ HTML5MarkdownPrinter
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> ruleMark [

	^ ruleMark
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> ruleMark: aString [
	"The line for an hr element: three or more of the same sign - * or _, with or without spaces."

	| signs |
	signs := aString copyWithout: Character space.
	self check: aString is: (signs size > 2 and: [
			 ('-*_' includes: signs first) and: [
				 (signs allSatisfy: [ :each | each == signs first ]) and: [ aString first == signs first ] ] ]).
	ruleMark := aString
]

{ #category : 'private' }
HTML5MarkdownWriter >> spellerClass [

	^ HTML5MarkdownSpeller
]

{ #category : 'accessing - style' }
HTML5MarkdownWriter >> strongMark: aString [
	"The signs around a strong emphasis: ** or __."

	self check: aString in: #( '**' '__' ).
	strongMark := aString
]

{ #category : 'testing' }
HTML5MarkdownWriter >> underlinesHeadings [

	^ headingStyle == #setext
]
