"
I name the characters of the HTML Standard that have no literal in Pharo. The classes that read or write HTML have me as a shared pool.

The standard calls Tab, LineFeed, FormFeed, CarriageReturn and Space the ASCII whitespace.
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
		'Tab'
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
	ReplacementCharacter := Character value: 16rFFFD
]
