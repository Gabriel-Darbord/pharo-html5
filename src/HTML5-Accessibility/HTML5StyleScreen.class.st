"
I am the screen that a check has in mind when a style sheet asks for one. Without another wish I am 1280 pixels wide and 720 high. I answer whether a media query holds.

```smalltalk
| screen |
screen := HTML5StyleScreen new.
screen holds: 'screen and (min-width: 600px)'. ""true""
screen holds: 'print'. ""false""
screen holds: '(orientation: portrait)'. ""false""
screen turned holds: '(orientation: portrait)'. ""true""
```

A feature that I do not know makes its query false.
"
Class {
	#name : 'HTML5StyleScreen',
	#superclass : 'Object',
	#instVars : [
		'width',
		'height'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'testing' }
HTML5StyleScreen class >> isAboutOrientation: someQueries [
	"Does one of the media queries ask how a person holds the screen?"

	^ someQueries anySatisfy: [ :each | (HTML5Characters lowercase: each) includesSubstring: 'orientation' ]
]

{ #category : 'private' }
HTML5StyleScreen >> compare: aName with: aNumber [

	aName = 'min-width' ifTrue: [ ^ width >= aNumber ].
	aName = 'max-width' ifTrue: [ ^ width <= aNumber ].
	aName = 'width' ifTrue: [ ^ width = aNumber ].
	aName = 'min-height' ifTrue: [ ^ height >= aNumber ].
	aName = 'max-height' ifTrue: [ ^ height <= aNumber ].
	aName = 'height' ifTrue: [ ^ height = aNumber ].
	^ false
]

{ #category : 'testing' }
HTML5StyleScreen >> holds: aString [
	"The argument is a media query list. An empty one holds."

	| text |
	text := (HTML5Characters lowercase: aString) trimBoth.
	^ text isEmpty or: [ (text splitOn: $,) anySatisfy: [ :each | self holdsQuery: each trimBoth ] ]
]

{ #category : 'testing' }
HTML5StyleScreen >> holdsAll: someQueries [
	"Each argument is a media query list."

	^ someQueries allSatisfy: [ :each | self holds: each ]
]

{ #category : 'private' }
HTML5StyleScreen >> holdsFeature: aName value: aString [

	| pixels |
	aName = 'orientation' ifTrue: [
			^ aString = (self isPortrait
				   ifTrue: [ 'portrait' ]
				   ifFalse: [ 'landscape' ]) ].
	(aName beginsWith: 'prefers-') ifTrue: [ ^ aString = 'no-preference' or: [ aString = 'light' ] ].
	(aName endsWith: 'hover') ifTrue: [ ^ aString = 'hover' ].
	(aName endsWith: 'pointer') ifTrue: [ ^ aString = 'fine' ].
	pixels := self pixelsIn: aString.
	pixels ifNil: [ ^ false ].
	^ self compare: aName with: pixels
]

{ #category : 'private' }
HTML5StyleScreen >> holdsPart: aString [
	"A kind of device, a feature in brackets, or a query in brackets."

	| inner |
	(aString = 'all' or: [ aString = 'screen' ]) ifTrue: [ ^ true ].
	(aString beginsWith: 'not ') ifTrue: [ ^ (self holdsPart: (aString allButFirst: 4) trimBoth) not ].
	((aString beginsWith: '(') and: [ aString endsWith: ')' ]) ifFalse: [ ^ false ].
	inner := (aString copyFrom: 2 to: aString size - 1) trimBoth.
	(inner includes: $() ifTrue: [ ^ self holdsQuery: inner ].
	(inner includesAny: '<>=') ifTrue: [ ^ self holdsRange: inner ].
	^ (inner includes: $:)
		  ifTrue: [ self holdsFeature: (inner copyUpTo: $:) trimBoth value: (inner copyAfter: $:) trimBoth ]
		  ifFalse: [
		  #( 'width' 'height' 'color' 'hover' 'any-hover' 'pointer' 'any-pointer' 'orientation' 'aspect-ratio' ) includes: inner ]
]

{ #category : 'private' }
HTML5StyleScreen >> holdsQuery: aString [

	| text |
	text := aString.
	(text beginsWith: 'only ') ifTrue: [ text := (text allButFirst: 5) trimBoth ].
	(text beginsWith: 'not ') ifTrue: [ ^ (self holdsQuery: (text allButFirst: 4) trimBoth) not ].
	^ (self split: text at: ' or ') anySatisfy: [ :part |
		  (self split: part at: ' and ') allSatisfy: [ :each | self holdsPart: each trimBoth ] ]
]

{ #category : 'private' }
HTML5StyleScreen >> holdsRange: aString [
	"Such as width >= 600px, or 400px < width <= 700px."

	| signs values |
	signs := aString asOrderedCollection select: [ :each | '<>' includes: each ].
	values := (aString substrings: '<>=') collect: [ :each |
			          | word |
			          word := each trimBoth.
			          word = 'width'
				          ifTrue: [ width ]
				          ifFalse: [
						          word = 'height'
							          ifTrue: [ height ]
							          ifFalse: [ self pixelsIn: word ] ] ].
	(values includes: nil) ifTrue: [ ^ false ].
	signs isEmpty ifTrue: [ ^ values size = 2 and: [ values first = values last ] ].
	signs size = (values size - 1) ifFalse: [ ^ false ].
	^ (1 to: signs size) allSatisfy: [ :each |
			  | first second |
			  first := values at: each.
			  second := values at: each + 1.
			  (first = second and: [ aString includes: $= ]) or: [
					  (signs at: each) = $<
						  ifTrue: [ first < second ]
						  ifFalse: [ first > second ] ] ]
]

{ #category : 'initialization' }
HTML5StyleScreen >> initialize [

	super initialize.
	self width: 1280 height: 720
]

{ #category : 'testing' }
HTML5StyleScreen >> isPortrait [

	^ height >= width
]

{ #category : 'private' }
HTML5StyleScreen >> pixelsIn: aString [

	^ (HTML5StyleLength on: aString) ifNotNil: [ :length | length pixelsWithFont: 16 rootFont: 16 ]
]

{ #category : 'private' }
HTML5StyleScreen >> split: aString at: aWord [
	"Only where no bracket is open."

	| parts depth start index |
	parts := OrderedCollection new.
	depth := 0.
	start := index := 1.
	[ index <= aString size ] whileTrue: [
			(aString at: index) = $( ifTrue: [ depth := depth + 1 ].
			(aString at: index) = $) ifTrue: [ depth := depth - 1 ].
			(depth = 0 and: [ (aString at: index) = $  and: [ (aString indexOfSubCollection: aWord startingAt: index) = index ] ])
				ifTrue: [
						parts add: (aString copyFrom: start to: index - 1).
						start := index + aWord size.
						index := start ]
				ifFalse: [ index := index + 1 ] ].
	parts add: (aString copyFrom: start to: aString size).
	^ parts
]

{ #category : 'converting' }
HTML5StyleScreen >> turned [
	"Answer the same screen, turned by a quarter."

	^ self class new
		  width: height height: width;
		  yourself
]

{ #category : 'initialization' }
HTML5StyleScreen >> width: anInteger height: anotherInteger [
	"In pixels."

	width := anInteger.
	height := anotherInteger
]
