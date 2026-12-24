"
I am an id, such as `#top`.

```smalltalk
((HTML5Parser parse: '<p id=top>') querySelector: '#top') name. ""#p""
```

In a page in quirks mode, capital and small letters are the same for me.
"
Class {
	#name : 'HTML5IdSelector',
	#superclass : 'HTML5SelectorPart',
	#instVars : [
		'id',
		'lowercaseId'
	],
	#category : 'HTML5-Selectors-Syntax',
	#package : 'HTML5-Selectors',
	#tag : 'Syntax'
}

{ #category : 'private' }
HTML5IdSelector class >> id: aString [

	^ self new
		  id: aString;
		  yourself
]

{ #category : 'initialization' }
HTML5IdSelector >> id: aString [

	id := aString.
	lowercaseId := HTML5Characters lowercase: aString
]

{ #category : 'private - matching' }
HTML5IdSelector >> matches: anElement in: aSearch [

	| value |
	value := anElement attributeAt: #id.
	value ifNil: [ ^ false ].
	^ aSearch foldsCase
		  ifTrue: [ value size = id size and: [ (HTML5Characters lowercase: value) = lowercaseId ] ]
		  ifFalse: [ value = id ]
]

{ #category : 'printing' }
HTML5IdSelector >> printOn: aStream [

	aStream nextPut: $#.
	self class printIdentifier: id on: aStream
]

{ #category : 'private' }
HTML5IdSelector >> weight [

	^ self idWeight
]
