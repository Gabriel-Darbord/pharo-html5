"
A text is not a CSS selector. I say where the reader stopped, and what it expected there.

```smalltalk
[ HTML5Selector on: 'p > .' ] on: HTML5SelectorError do: [ :error | error position ]. ""6""
```
"
Class {
	#name : 'HTML5SelectorError',
	#superclass : 'Error',
	#instVars : [
		'source',
		'position',
		'expected'
	],
	#category : 'HTML5-Selectors-Parsing',
	#package : 'HTML5-Selectors',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
HTML5SelectorError >> expected [
	"Answer a text such as 'a name'."

	^ expected
]

{ #category : 'accessing' }
HTML5SelectorError >> position [
	"Answer the place of the first character that cannot be there. After the last character, it is the size of the text plus one."

	^ position
]

{ #category : 'accessing' }
HTML5SelectorError >> source [
	"Answer the text that is not a selector."

	^ source
]

{ #category : 'initialization' }
HTML5SelectorError >> source: aString position: anInteger expected: aText [

	source := aString.
	position := anInteger.
	expected := aText.
	self messageText: 'Expected ' , expected , ' at ' , position asString , ' in ' , source printString
]
