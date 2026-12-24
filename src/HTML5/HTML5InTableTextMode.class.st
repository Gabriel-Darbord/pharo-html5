"
I hold the rules for 13.2.6.4.10 The ""in table text"" insertion mode.
"
Class {
	#name : 'HTML5InTableTextMode',
	#superclass : 'HTML5InsertionMode',
	#instVars : [
		'pending'
	],
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5InTableTextMode class >> modeName [

	^ #inTableText
]

{ #category : 'tokens' }
HTML5InTableTextMode >> charactersIn: aString from: start to: stop [

	pending append: aString from: start to: stop
]

{ #category : 'tokens' }
HTML5InTableTextMode >> comment: aString [

	self leave.
	builder mode comment: aString
]

{ #category : 'tokens' }
HTML5InTableTextMode >> doctype: aToken [

	self leave.
	builder mode doctype: aToken
]

{ #category : 'tokens' }
HTML5InTableTextMode >> endOfFile [

	self leave.
	builder mode endOfFile
]

{ #category : 'tokens' }
HTML5InTableTextMode >> endTag: aTag [

	self leave.
	builder mode endTag: aTag
]

{ #category : 'initialization' }
HTML5InTableTextMode >> initialize [

	super initialize.
	pending := HTML5TextBuffer new
]

{ #category : 'private' }
HTML5InTableTextMode >> leave [
	"Whitespace stays in the table. Other text, with the whitespace in it, goes before the table."

	| text |
	text := pending takeContents.
	builder switchBack.
	text isEmpty ifTrue: [ ^ self ].
	(self endOfWhitespaceIn: text from: 1 to: text size) = text size ifTrue: [
		^ builder insertCharactersIn: text from: 1 to: text size ].
	(builder modeNamed: #inTable) asInBody: [ :inBody | inBody charactersIn: text from: 1 to: text size ]
]

{ #category : 'tokens' }
HTML5InTableTextMode >> nullCharacter [
	"Ignore the token. The tokenizer has the error already."

	
]

{ #category : 'tokens' }
HTML5InTableTextMode >> processingInstruction: aTarget data: aString [

	self leave.
	builder mode processingInstruction: aTarget data: aString
]

{ #category : 'tokens' }
HTML5InTableTextMode >> startTag: aTag [

	self leave.
	builder mode startTag: aTag
]
