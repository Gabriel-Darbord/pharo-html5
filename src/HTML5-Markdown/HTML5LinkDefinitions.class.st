"
I keep the addresses of a text whose links have them at its end, as `[label]: address`.

Two links with the same address and title have one number. A label is the text of the link, when that text can be one and has no other address already; if not, the link gets a number.

```smalltalk
| definitions |
definitions := HTML5LinkDefinitions style: #collapsed.
definitions referenceFor: 'Pharo' target: 'https://pharo.org' before: nil. ""'[]'""
definitions referenceFor: 'Pharo' target: 'https://example.org' before: nil. ""'[1]'""
definitions lines. ""an OrderedCollection('[Pharo]: https://pharo.org' '[1]: https://example.org')""
```
"
Class {
	#name : 'HTML5LinkDefinitions',
	#superclass : 'Object',
	#instVars : [
		'style',
		'definitions',
		'labels',
		'numbers',
		'nextNumber'
	],
	#category : 'HTML5-Markdown-Spelling',
	#package : 'HTML5-Markdown',
	#tag : 'Spelling'
}

{ #category : 'instance creation' }
HTML5LinkDefinitions class >> style: aSymbol [

	^ self new
		  style: aSymbol;
		  yourself
]

{ #category : 'testing' }
HTML5LinkDefinitions >> canBeLabel: aString [
	"A label has no brackets and at most 999 characters. One that starts with ^ is a footnote on GitHub."

	| index |
	(aString isEmpty or: [ aString size > 900 or: [ aString first == $^ or: [ aString allSatisfy: [ :each | each isSeparator ] ] ] ])
		ifTrue: [ ^ false ].
	index := 1.
	[ index <= aString size ] whileTrue: [
			| character |
			character := aString at: index.
			(character == $[ or: [ character == $] or: [ character == Character lf ] ]) ifTrue: [ ^ false ].
			index := index + (character == $\
				          ifTrue: [ 2 ]
				          ifFalse: [ 1 ]) ].
	^ index = (aString size + 1)
]

{ #category : 'private' }
HTML5LinkDefinitions >> define: aLabel as: aString [

	labels at: (self keyOf: aLabel) put: aString.
	definitions add: '[' , aLabel , ']: ' , aString.
	^ aString
]

{ #category : 'initialization' }
HTML5LinkDefinitions >> initialize [

	super initialize.
	style := #inline.
	definitions := OrderedCollection new.
	labels := Dictionary new.
	numbers := Dictionary new.
	nextNumber := 1
]

{ #category : 'testing' }
HTML5LinkDefinitions >> isInline [
	"Answer whether each link has its address with it, so that I have nothing to do."

	^ style == #inline
]

{ #category : 'private' }
HTML5LinkDefinitions >> keyOf: aLabel [
	"Labels are the same without a look at capitals and at the number of spaces."

	^ ' ' join: aLabel asLowercase substrings
]

{ #category : 'accessing' }
HTML5LinkDefinitions >> lines [

	^ definitions
]

{ #category : 'private' }
HTML5LinkDefinitions >> numberFor: aString [

	^ numbers at: aString ifAbsentPut: [
			  | number |
			  [ labels includesKey: nextNumber printString ] whileTrue: [ nextNumber := nextNumber + 1 ].
			  number := nextNumber printString.
			  self define: number as: aString.
			  number ]
]

{ #category : 'accessing' }
HTML5LinkDefinitions >> referenceFor: aLabel target: aString before: aCharacterOrNil [
	"Answer what comes after the text of the link in its brackets. The last argument is the next character of the text."

	((style == #collapsed or: [ style == #shortcut ]) and: [ self canBeLabel: aLabel ]) ifTrue: [
			| known |
			known := labels at: (self keyOf: aLabel) ifAbsent: [ self define: aLabel as: aString ].
			known = aString ifTrue: [
					^ (style == #shortcut and: [ self standsAlone: aLabel before: aCharacterOrNil ])
						  ifTrue: [ '' ]
						  ifFalse: [ '[]' ] ] ].
	^ '[' , (self numberFor: aString) , ']'
]

{ #category : 'testing' }
HTML5LinkDefinitions >> standsAlone: aLabel before: aCharacterOrNil [
	"With some characters after it, a label is something else. One of a single letter can be the box of a task."

	^ aLabel size > 1 and: [ aCharacterOrNil isNil or: [ ('([:' includes: aCharacterOrNil) not ] ]
]

{ #category : 'initialization' }
HTML5LinkDefinitions >> style: aSymbol [

	style := aSymbol
]
