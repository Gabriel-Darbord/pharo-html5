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

{ #category : 'testing - XML' }
HTML5Characters class >> isXMLCode: code [
	"The production Char of XML."

	^ (#( 9 10 13 ) includes: code) or: [
		  (code between: 16r20 and: 16rD7FF) or: [ (code between: 16rE000 and: 16rFFFD) or: [ code between: 16r10000 and: 16r10FFFF ] ] ]
]

{ #category : 'testing - XML' }
HTML5Characters class >> isXMLNameCharacter: aCharacter [
	"The production NameChar of XML."

	| code |
	(self isXMLNameStart: aCharacter) ifTrue: [ ^ true ].
	((aCharacter between: $0 and: $9) or: [ aCharacter == $- or: [ aCharacter == $. ] ]) ifTrue: [ ^ true ].
	code := aCharacter asInteger.
	^ code = 16rB7 or: [ (code between: 16r300 and: 16r36F) or: [ code between: 16r203F and: 16r2040 ] ]
]

{ #category : 'testing - XML' }
HTML5Characters class >> isXMLNameStart: aCharacter [
	"The production NameStartChar of XML."

	| code |
	(aCharacter == $: or: [ aCharacter == $_ ]) ifTrue: [ ^ true ].
	((aCharacter between: $a and: $z) or: [ aCharacter between: $A and: $Z ]) ifTrue: [ ^ true ].
	code := aCharacter asInteger.
	^ #( #( 16rC0 16rD6 ) #( 16rD8 16rF6 ) #( 16rF8 16r2FF ) #( 16r370 16r37D ) #( 16r37F 16r1FFF ) #( 16r200C 16r200D )
	     #( 16r2070 16r218F ) #( 16r2C00 16r2FEF ) #( 16r3001 16rD7FF ) #( 16rF900 16rFDCF ) #( 16rFDF0 16rFFFD )
	     #( 16r10000 16rEFFFF ) ) anySatisfy: [ :each | code between: each first and: each last ]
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
