"
I am one selector of a style sheet with its declarations. A rule of the sheet with a list of selectors is one of me for each, because each has its own weight.

```smalltalk
| rules |
rules := HTML5StyleReader new readSheet: '@media (orientation: landscape) { p, .x::before { display: none } }'.
rules size. ""2""
rules first conditions. ""#('(orientation: landscape)')""
rules last pseudoElement. ""'before'""
```

My conditions are the texts of the media queries around me. All of them must hold.
"
Class {
	#name : 'HTML5StyleRule',
	#superclass : 'Object',
	#instVars : [
		'selector',
		'pseudoElement',
		'weight',
		'declarations',
		'conditions',
		'layer',
		'order'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'accessing' }
HTML5StyleRule >> conditions [

	^ conditions
]

{ #category : 'initialization' }
HTML5StyleRule >> conditions: anArray layer: anInteger order: anotherInteger [
	"The layer is nil outside of all layers."

	conditions := anArray.
	layer := anInteger.
	order := anotherInteger
]

{ #category : 'accessing' }
HTML5StyleRule >> declarations [

	^ declarations
]

{ #category : 'testing' }
HTML5StyleRule >> isOrientationRule [
	"Do I hold only when the screen is upright, or only when it lies?"

	^ conditions anySatisfy: [ :each | (HTML5Characters lowercase: each) includesSubstring: 'orientation' ]
]

{ #category : 'accessing' }
HTML5StyleRule >> key [
	"Answer the id, class or name that an element must have, or an empty text. So nobody tries me on all elements."

	| keys |
	keys := selector compounds last parts collect: [ :each | each styleKey ] thenSelect: [ :each | each isNotNil ].
	^ keys
		  detect: [ :each | each first = $# ]
		  ifNone: [ keys detect: [ :each | each first = $. ] ifNone: [ keys ifEmpty: [ '' ] ifNotEmpty: [ keys first ] ] ]
]

{ #category : 'accessing' }
HTML5StyleRule >> layer [

	^ layer
]

{ #category : 'accessing' }
HTML5StyleRule >> order [

	^ order
]

{ #category : 'printing' }
HTML5StyleRule >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		print: selector.
	pseudoElement ifNotNil: [
			aStream
				nextPutAll: '::';
				nextPutAll: pseudoElement ]
]

{ #category : 'accessing' }
HTML5StyleRule >> pseudoElement [
	"Answer a name such as 'before', or nil when I am for the element."

	^ pseudoElement
]

{ #category : 'accessing' }
HTML5StyleRule >> selector [

	^ selector
]

{ #category : 'initialization' }
HTML5StyleRule >> selector: aComplexSelector declarations: anArray [
	"A selector such as p::before is that of the paragraph, and I keep the name of the pseudo-element."

	| last parts |
	weight := aComplexSelector weight.
	declarations := anArray.
	conditions := #(  ).
	selector := aComplexSelector.
	last := aComplexSelector compounds last.
	last hasPseudoElement ifFalse: [ ^ self ].
	pseudoElement := (last parts detect: [ :each | each isPseudoElement ]) name.
	parts := last parts copyUpThrough: (last parts detect: [ :each | each isPseudoElement ]).
	parts := parts allButLast ifEmpty: [ { (HTML5TypeSelector impliedIn: #any) } ].
	selector := HTML5ComplexSelector
		            compounds: (aComplexSelector compounds allButLast copyWith: (HTML5CompoundSelector parts: parts))
		            combinators: aComplexSelector combinators
]

{ #category : 'accessing' }
HTML5StyleRule >> weight [

	^ weight
]
