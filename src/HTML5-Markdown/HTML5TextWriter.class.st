"
I write a page as plain text for people: a mail, a terminal, a comment. Lines are not longer than my `width`, lists have bullets, quotes have the sign `>` before each line, and the addresses of links stand as notes at the end.

```smalltalk
| writer page |
page := HTML5Parser parse: '<h1>Tea</h1><ul><li>Black, from <a href=""/assam"">Assam</a><li>Green</ul>'.
writer := HTML5TextWriter new.
writer base: 'https://example.org/'; width: 20.
(writer textOf: page) lines. ""#('Tea' '===' '' '- Black, from Assam' '  [1]' '- Green' '' '[1] https://example.org/assam')""
```

This is not what a browser shows: for that there is `innerText`. An emphasis leaves no sign in my text. Text that is struck out is among my `losses`, because it reads as if it were not.
"
Class {
	#name : 'HTML5TextWriter',
	#superclass : 'HTML5OutlineWriter',
	#instVars : [
		'width',
		'bullet',
		'linkStyle'
	],
	#category : 'HTML5-Markdown-Writing',
	#package : 'HTML5-Markdown',
	#tag : 'Writing'
}

{ #category : 'accessing - style' }
HTML5TextWriter >> bullet [

	^ bullet
]

{ #category : 'accessing - style' }
HTML5TextWriter >> bullet: aString [
	"What an item of a list starts with, with the space after it."

	bullet := aString
]

{ #category : 'testing' }
HTML5TextWriter >> indentsDescriptions [

	^ true
]

{ #category : 'initialization' }
HTML5TextWriter >> initialize [

	super initialize.
	width := 72.
	bullet := '- '.
	linkStyle := #notes
]

{ #category : 'accessing - style' }
HTML5TextWriter >> linkStyle [

	^ linkStyle
]

{ #category : 'accessing - style' }
HTML5TextWriter >> linkStyle: aSymbol [
	"Where the address of a link stands: in #notes at the end of the text, #inline between < and > after the link, or nowhere with #none."

	(#( #notes #inline #none ) includes: aSymbol) ifFalse: [
		^ self error: 'There is no such style for links: ' , aSymbol printString ].
	linkStyle := aSymbol
]

{ #category : 'private' }
HTML5TextWriter >> printerClass [

	^ HTML5TextPrinter
]

{ #category : 'testing' }
HTML5TextWriter >> showsImages [

	^ false
]

{ #category : 'private' }
HTML5TextWriter >> spellerClass [

	^ HTML5TextSpeller
]

{ #category : 'accessing - style' }
HTML5TextWriter >> width [

	^ width
]

{ #category : 'accessing - style' }
HTML5TextWriter >> width: anIntegerOrNil [
	"How many characters a line can have. Deep in lists and quotes a line is longer, so that there is room for some words. With nil no line is broken but where the page has a break."

	(anIntegerOrNil isNil or: [ anIntegerOrNil > 0 ]) ifFalse: [ ^ self error: 'A line needs a place for characters' ].
	width := anIntegerOrNil
]
