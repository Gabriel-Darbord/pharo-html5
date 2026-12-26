"
I number the addresses of the links in a text. The same address has the same number each time.

```smalltalk
| notes |
notes := HTML5LinkNotes new.
notes markFor: 'https://pharo.org'. ""'[1]'""
notes markFor: 'https://example.org'. ""'[2]'""
notes markFor: 'https://pharo.org'. ""'[1]'""
notes lines. ""an OrderedCollection('[1] https://pharo.org' '[2] https://example.org')""
```
"
Class {
	#name : 'HTML5LinkNotes',
	#superclass : 'Object',
	#instVars : [
		'numbers',
		'lines'
	],
	#category : 'HTML5-Markdown-Spelling',
	#package : 'HTML5-Markdown',
	#tag : 'Spelling'
}

{ #category : 'initialization' }
HTML5LinkNotes >> initialize [

	super initialize.
	numbers := Dictionary new.
	lines := OrderedCollection new
]

{ #category : 'accessing' }
HTML5LinkNotes >> lines [
	"Answer the notes for the end of the text."

	^ lines
]

{ #category : 'accessing' }
HTML5LinkNotes >> markFor: anAddress [
	"Answer what stands after the text of the link."

	^ numbers at: anAddress ifAbsentPut: [
			  | mark |
			  mark := '[' , (numbers size + 1) printString , ']'.
			  lines add: mark , ' ' , anAddress.
			  mark ]
]
