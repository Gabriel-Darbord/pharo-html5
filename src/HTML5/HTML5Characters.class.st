"
I name the characters of the HTML Standard that have no literal in Pharo. The classes that read or write HTML have me as a shared pool.

The standard calls Tab, LineFeed, FormFeed, CarriageReturn and Space the ASCII whitespace.

I also compare strings as the standard does, where only the letters from A to Z are equal to those from a to z:

```smalltalk
HTML5Characters lowercase: 'Content-TYPE'. ""'content-type'""
```
"
Class {
	#name : 'HTML5Characters',
	#superclass : 'SharedPool',
	#classVars : [
		'CarriageReturn',
		'FormFeed',
		'LineFeed',
		'NoBreakSpace',
		'NullCharacter',
		'ReplacementCharacter',
		'Space',
		'Tab',
		'Whitespace'
	],
	#category : 'HTML5-Tokenizer',
	#package : 'HTML5',
	#tag : 'Tokenizer'
}

{ #category : 'class initialization' }
HTML5Characters class >> initialize [

	Tab := Character tab.
	LineFeed := Character lf.
	FormFeed := Character newPage.
	CarriageReturn := Character cr.
	Space := Character space.
	NullCharacter := Character null.
	NoBreakSpace := Character value: 16rA0.
	ReplacementCharacter := Character value: 16rFFFD.
	Whitespace := String
		              with: Tab
		              with: LineFeed
		              with: FormFeed
		              with: CarriageReturn
		              with: Space
]

{ #category : 'converting' }
HTML5Characters class >> lowercase: aString [
	"asLowercase changes other letters too, and even makes a k of the sign for kelvin."

	^ aString collect: [ :each |
			  (each between: $A and: $Z)
				  ifTrue: [ each asLowercase ]
				  ifFalse: [ each ] ]
]

{ #category : 'accessing' }
HTML5Characters class >> whitespace [
	"Answer the string of the characters that are ASCII whitespace."

	^ Whitespace
]
