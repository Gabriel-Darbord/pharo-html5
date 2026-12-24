"
I am a text between tags. The character references in it are already replaced.

```smalltalk
| paragraph |
paragraph := (HTML5Parser parse: '<p>1 &lt; 2<!-- of course -->!') firstElementNamed: 'p'.
paragraph firstChild data. ""'1 < 2'""
paragraph text. ""'1 < 2!'""
```

The parser adds to me while it reads. My characters are then in a buffer, and `data` makes a string of it the first time that somebody asks.
"
Class {
	#name : 'HTML5Text',
	#superclass : 'HTML5Node',
	#instVars : [
		'characters'
	],
	#category : 'HTML5-Nodes',
	#package : 'HTML5',
	#tag : 'Nodes'
}

{ #category : 'instance creation' }
HTML5Text class >> with: aString [

	^ self new
		  data: aString;
		  yourself
]

{ #category : 'private' }
HTML5Text >> append: aString from: start to: stop [
	"The buffer makes many short additions cheap."

	characters ifNil: [ ^ characters := HTML5TextBuffer copyOf: aString from: start to: stop ].
	characters isString ifTrue: [
			| buffer |
			buffer := HTML5TextBuffer new.
			buffer append: characters from: 1 to: characters size.
			characters := buffer ].
	characters append: aString from: start to: stop
]

{ #category : 'private - converting' }
HTML5Text >> coerceWith: aCoercion [

	self data: (aCoercion coerceText: self data)
]

{ #category : 'accessing' }
HTML5Text >> data [

	characters isString ifFalse: [ characters := characters contents ].
	^ characters
]

{ #category : 'accessing' }
HTML5Text >> data: aString [

	characters := aString
]

{ #category : 'testing' }
HTML5Text >> isBlank [
	"Answer whether I am only whitespace."

	^ self data allSatisfy: [ :each | HTML5Characters whitespace includes: each ]
]

{ #category : 'testing' }
HTML5Text >> isText [

	^ true
]

{ #category : 'copying' }
HTML5Text >> postCopy [
	"A buffer has one writer."

	super postCopy.
	characters := self data
]

{ #category : 'printing' }
HTML5Text >> printOn: aStream [

	aStream print: self data
]

{ #category : 'accessing' }
HTML5Text >> text [

	^ self data
]

{ #category : 'private - writing' }
HTML5Text >> writeWith: aWriter [

	aWriter writeText: self
]
