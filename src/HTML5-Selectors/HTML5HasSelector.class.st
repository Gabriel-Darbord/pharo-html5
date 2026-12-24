"
I am `:has()`: I match an element by what is in it or after it.

```smalltalk
((HTML5Parser parse: '<ul><li>1<li><b>2</b></ul><ul><li>3</ul>') querySelectorAll: 'ul:has(b)') size. ""1""
```

Each part of my argument is an `HTML5RelativeSelector`.
"
Class {
	#name : 'HTML5HasSelector',
	#superclass : 'HTML5PseudoClassSelector',
	#instVars : [
		'relatives'
	],
	#category : 'HTML5-Selectors-Pseudo-classes',
	#package : 'HTML5-Selectors',
	#tag : 'Pseudo-classes'
}

{ #category : 'private' }
HTML5HasSelector class >> relatives: anArray [

	^ (self named: 'has')
		  relatives: anArray;
		  yourself
]

{ #category : 'private - matching' }
HTML5HasSelector >> matches: anElement in: aSearch [

	^ relatives anySatisfy: [ :each | each matches: anElement in: aSearch ]
]

{ #category : 'printing' }
HTML5HasSelector >> printArgumentOn: aStream [

	self print: relatives on: aStream
]

{ #category : 'initialization' }
HTML5HasSelector >> relatives: anArray [

	relatives := anArray
]

{ #category : 'private' }
HTML5HasSelector >> weight [

	^ self highestWeightOf: relatives
]
