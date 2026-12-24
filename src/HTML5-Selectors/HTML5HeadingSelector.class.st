"
I am `:heading()` with levels as argument. The attribute `headingoffset` of an ancestor changes the level of a heading.

```smalltalk
((HTML5Parser parse: '<h1>1</h1><div headingoffset=1><h1>2</h1></div>') querySelector: ':heading(2)') text. ""'2'""
```
"
Class {
	#name : 'HTML5HeadingSelector',
	#superclass : 'HTML5PseudoClassSelector',
	#instVars : [
		'levels'
	],
	#category : 'HTML5-Selectors-Pseudo-classes',
	#package : 'HTML5-Selectors',
	#tag : 'Pseudo-classes'
}

{ #category : 'private' }
HTML5HeadingSelector class >> levels: anArray [

	^ (self named: 'heading')
		  levels: anArray;
		  yourself
]

{ #category : 'initialization' }
HTML5HeadingSelector >> levels: anArray [

	levels := anArray
]

{ #category : 'private - matching' }
HTML5HeadingSelector >> matches: anElement in: aSearch [

	^ (aSearch states isHeading: anElement) and: [ levels includes: (aSearch states headingLevelOf: anElement) ]
]

{ #category : 'printing' }
HTML5HeadingSelector >> printArgumentOn: aStream [

	self print: levels on: aStream
]
