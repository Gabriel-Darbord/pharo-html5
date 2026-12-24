"
I am the root of the tree of a page. A page that was parsed always has an `html` element with a `head`, and then a `body` or a `frameset`, whatever was written in it.

```smalltalk
| document |
document := HTML5Parser parse: '<title>A  page</title>Hello'.
document title. ""'A page'""
document body text. ""'Hello'""
document quirksMode. ""#quirks""
document parseErrors first code. ""#'missing-doctype'""
```

`quirksMode` is `#noQuirks`, `#limitedQuirks` or `#quirks`: how browsers lay the page out, which depends on its doctype. `encoding` is the name of the encoding of a page that was parsed from bytes, and nil for one that was a string.
"
Class {
	#name : 'HTML5Document',
	#superclass : 'HTML5ParentNode',
	#instVars : [
		'quirksMode',
		'encoding',
		'errorLog',
		'isScripting'
	],
	#category : 'HTML5-Nodes',
	#package : 'HTML5',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
HTML5Document >> body [
	"Answer the body, or the frameset of a page that has one, as document.body does."

	^ self childOfRootNamed: #( 'body' 'frameset' )
]

{ #category : 'private' }
HTML5Document >> childOfRootNamed: aCollection [

	^ self rootElement ifNotNil: [ :root |
		  root childElements detect: [ :each | aCollection anySatisfy: [ :name | each isHTMLNamed: name ] ] ifNone: [ nil ] ]
]

{ #category : 'accessing' }
HTML5Document >> doctype [
	"Answer the document type node, or nil."

	self childrenDo: [ :each | each isDocumentType ifTrue: [ ^ each ] ].
	^ nil
]

{ #category : 'accessing' }
HTML5Document >> encoding [

	^ encoding
]

{ #category : 'accessing' }
HTML5Document >> encoding: aString [

	encoding := aString
]

{ #category : 'private' }
HTML5Document >> errorLog: aLog [

	errorLog := aLog
]

{ #category : 'accessing' }
HTML5Document >> head [

	^ self childOfRootNamed: #( 'head' )
]

{ #category : 'initialization' }
HTML5Document >> initialize [

	super initialize.
	quirksMode := #noQuirks
]

{ #category : 'testing' }
HTML5Document >> isDocument [

	^ true
]

{ #category : 'testing' }
HTML5Document >> isScripting [

	^ isScripting ifNil: [ true ]
]

{ #category : 'private' }
HTML5Document >> isScripting: aBoolean [

	isScripting := aBoolean
]

{ #category : 'accessing' }
HTML5Document >> parseErrors [
	"Answer what was wrong in the page, in its order: instances of HTML5ParseError. Their places are lines and columns of the text of the page."

	^ errorLog ifNil: [ #(  ) ] ifNotNil: [ errorLog errors ]
]

{ #category : 'accessing' }
HTML5Document >> quirksMode [

	^ quirksMode
]

{ #category : 'accessing' }
HTML5Document >> quirksMode: aSymbol [

	quirksMode := aSymbol
]

{ #category : 'accessing' }
HTML5Document >> rootElement [
	"Answer the html element."

	self childrenDo: [ :each | each isElement ifTrue: [ ^ each ] ].
	^ nil
]

{ #category : 'accessing' }
HTML5Document >> title [
	"Answer the text of the first title element, with its whitespace made single spaces, as document.title does."

	| title |
	title := self firstElementSelect: [ :each | each isHTMLNamed: 'title' ].
	^ title ifNil: [ '' ] ifNotNil: [ ' ' join: (title text substrings: HTML5Characters whitespace) ]
]
