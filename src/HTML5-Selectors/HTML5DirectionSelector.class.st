"
I am `:dir()`: I match an element by the direction of its text, `ltr` or `rtl`.

```smalltalk
((HTML5Parser parse: '<p>1<p dir=rtl><b>2</b>') querySelectorAll: ':dir(rtl)') size. ""2""
```

`HTML5Directionality` finds the direction.
"
Class {
	#name : 'HTML5DirectionSelector',
	#superclass : 'HTML5PseudoClassSelector',
	#instVars : [
		'direction'
	],
	#category : 'HTML5-Selectors-Pseudo-classes',
	#package : 'HTML5-Selectors',
	#tag : 'Pseudo-classes'
}

{ #category : 'private' }
HTML5DirectionSelector class >> direction: aString [

	^ (self named: 'dir')
		  direction: aString;
		  yourself
]

{ #category : 'initialization' }
HTML5DirectionSelector >> direction: aString [

	direction := aString
]

{ #category : 'private - matching' }
HTML5DirectionSelector >> matches: anElement in: aSearch [
	"The names of the standard are ltr and rtl. Any other name is allowed, and matches nothing."

	^ (HTML5Characters lowercase: direction) = (aSearch directionality of: anElement)
]

{ #category : 'printing' }
HTML5DirectionSelector >> printArgumentOn: aStream [

	self class printIdentifier: direction on: aStream
]
