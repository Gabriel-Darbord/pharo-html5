"
I am a class, such as `.new`. The attribute `class` of an element is a list of words, and I must be one of them.

```smalltalk
((HTML5Parser parse: '<p class=""big new"">') querySelector: '.new') name. ""#p""
```

In a page in quirks mode, capital and small letters are the same for me.
"
Class {
	#name : 'HTML5ClassSelector',
	#superclass : 'HTML5SelectorPart',
	#instVars : [
		'name',
		'lowercaseName'
	],
	#category : 'HTML5-Selectors-Syntax',
	#package : 'HTML5-Selectors',
	#tag : 'Syntax'
}

{ #category : 'private' }
HTML5ClassSelector class >> named: aString [

	^ self new
		  name: aString;
		  yourself
]

{ #category : 'private - matching' }
HTML5ClassSelector >> matches: anElement in: aSearch [

	| value |
	value := anElement attributeAt: #class.
	(value isNil or: [ value size < name size ]) ifTrue: [ ^ false ].
	^ aSearch foldsCase
		  ifTrue: [ self class is: lowercaseName aWordOf: (HTML5Characters lowercase: value) ]
		  ifFalse: [ self class is: name aWordOf: value ]
]

{ #category : 'initialization' }
HTML5ClassSelector >> name: aString [

	name := aString.
	lowercaseName := HTML5Characters lowercase: aString
]

{ #category : 'printing' }
HTML5ClassSelector >> printOn: aStream [

	aStream nextPut: $..
	self class printIdentifier: name on: aStream
]

{ #category : 'private' }
HTML5ClassSelector >> weight [

	^ self classWeight
]
