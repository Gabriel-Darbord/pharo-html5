"
I am the value of a variable in a style, or a value with those of its variables in it.

```smalltalk
| one all |
one := HTML5StyleText on: 'inline'.
all := HTML5StyleText joining: { one. (HTML5StyleText on: ''). (HTML5StyleText on: 'grid') }.
all contents. ""'inline grid'""
all size. ""11""
all isTooLong. ""false""
```

Variables in variables can make a text that has no place in the memory: forty variables are enough, when each one has the next one twice. So I do not copy the texts that I am made of. I know my size at once, and only `contents` makes the string. Do not ask for it when I am too long.

My `parts` are a string, or an array of others like me. None of these is empty. Between two of them is a space.
"
Class {
	#name : 'HTML5StyleText',
	#superclass : 'Object',
	#instVars : [
		'parts',
		'size'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'instance creation' }
HTML5StyleText class >> joining: someTexts [
	"The size of a text that is too long does not grow any more, so that it stays a small number."

	| parts size |
	parts := someTexts reject: [ :each | each isEmpty ].
	parts ifEmpty: [ ^ self on: '' ].
	parts size = 1 ifTrue: [ ^ parts first ].
	size := parts size - 1 + (parts sum: [ :each | each size ]).
	^ self new
		  parts: parts size: (size min: self longest + 1);
		  yourself
]

{ #category : 'accessing' }
HTML5StyleText class >> longest [
	"Answer how many signs I can have. The browsers have a limit too."

	^ 100000
]

{ #category : 'instance creation' }
HTML5StyleText class >> on: aString [

	^ self new
		  parts: aString size: aString size;
		  yourself
]

{ #category : 'converting' }
HTML5StyleText >> contents [
	"The texts can be in each other very deep, so I use no recursion."

	| waiting |
	parts isString ifTrue: [ ^ parts ].
	waiting := OrderedCollection withAll: parts reversed.
	^ String streamContents: [ :stream |
			  [ waiting isEmpty ] whileFalse: [
					  | next |
					  next := waiting removeLast parts.
					  next isString
						  ifTrue: [
								  stream nextPutAll: next.
								  waiting ifNotEmpty: [ stream space ] ]
						  ifFalse: [ next reverseDo: [ :each | waiting addLast: each ] ] ] ]
]

{ #category : 'testing' }
HTML5StyleText >> isEmpty [

	^ size = 0
]

{ #category : 'testing' }
HTML5StyleText >> isTooLong [

	^ parts isString not and: [ size > self class longest ]
]

{ #category : 'converting' }
HTML5StyleText >> keyword [
	"Answer my text in lowercase when it can be one of the words that each property can have, or nil when it is too long for them."

	^ size <= 20 ifTrue: [ HTML5Characters lowercase: self contents ]
]

{ #category : 'accessing' }
HTML5StyleText >> parts [

	^ parts
]

{ #category : 'initialization' }
HTML5StyleText >> parts: aCollection size: anInteger [

	parts := aCollection.
	size := anInteger
]

{ #category : 'printing' }
HTML5StyleText >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	self isTooLong ifFalse: [ aStream nextPutAll: self contents ].
	aStream nextPut: $)
]

{ #category : 'accessing' }
HTML5StyleText >> size [

	^ size
]
