"
I know the values of the variables that a style declares for one element, or for one of its pseudo-elements such as `::before`. So I can put them into the value of another property.

```smalltalk
| page styles scope |
page := HTML5Parser parse: '<style>p { --a: 1 } p::before { --b: var(--a) 2 }</style><p>'.
styles := HTML5Styles on: page.
scope := HTML5StyleScope on: styles element: (page firstElementNamed: 'p') pseudo: 'before'.
(scope variable: '--a') contents. ""'1'""
(scope variable: '--b') contents. ""'1 2'""
scope variable: '--c'. ""nil""
```

The name of the pseudo-element is empty when I am for the element. A pseudo-element has the variables of its element, and an element those of the element around it, unless they declare their own.

A variable can need others. I compute the values in an order in which each one is there before somebody needs it. Variables that need each other have no value.

My `values` have an HTML5StyleText for each variable that I computed, nil when the value comes from outside, and `#none` when there is no value. While I compute a variable that goes back to a weaker declaration, `places` says at which of its declarations I am.
"
Class {
	#name : 'HTML5StyleScope',
	#superclass : 'Object',
	#instVars : [
		'styles',
		'element',
		'pseudo',
		'values',
		'places'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'instance creation' }
HTML5StyleScope class >> on: someStyles element: anElement pseudo: aName [

	^ self new
		  on: someStyles element: anElement pseudo: aName;
		  yourself
]

{ #category : 'private' }
HTML5StyleScope >> candidatesFor: aName [

	^ styles candidatesFor: pseudo , aName of: element
]

{ #category : 'private' }
HTML5StyleScope >> compute: aName [
	"Answer the names of the variables that I must compute before, or nothing when I know the value of this one. A weaker declaration counts only when those before it go back to it."

	| candidates place declaration |
	(values includesKey: aName) ifTrue: [ ^ #(  ) ].
	candidates := self declarationsOf: aName.
	place := places at: aName ifAbsent: [ 1 ].
	[ (declaration := candidates at: place) isNil ] whileFalse: [
			| missing text |
			missing := self namesMissingFor: declaration.
			missing ifNotEmpty: [
					places at: aName put: place.
					^ missing ].
			text := self textIn: declaration.
			(self goesBack: text) ifFalse: [
					values at: aName put: (self variableWith: text).
					^ #(  ) ].
			place := candidates placeAfter: place for: text keyword ].
	values at: aName put: nil.
	^ #(  )
]

{ #category : 'private' }
HTML5StyleScope >> declarationsOf: aName [
	"To find all of them takes time, and mostly the strongest is enough."

	| declaration |
	declaration := styles declarationOf: pseudo , aName for: element.
	declaration ifNil: [ ^ HTML5StyleCandidates on: #(  ) ].
	(declaration value includesSubstring: 'revert' caseSensitive: false) ifTrue: [ ^ self candidatesFor: aName ].
	^ HTML5StyleCandidates on: { (#( 0 0 0 0 ) -> declaration) }
]

{ #category : 'testing' }
HTML5StyleScope >> goesBack: aText [

	^ aText isNotNil and: [ HTML5StyleDeclaration wordsToGoBack includes: aText keyword ]
]

{ #category : 'initialization' }
HTML5StyleScope >> initialize [

	super initialize.
	values := Dictionary new.
	places := Dictionary new
]

{ #category : 'private' }
HTML5StyleScope >> namesMissingFor: aDeclaration [
	"Answer the variables in it that have a declaration here, and that I did not compute."

	^ aDeclaration variableNames select: [ :each |
		  (values includesKey: each) not and: [ (styles declarationOf: pseudo , each for: element) isNotNil ] ]
]

{ #category : 'initialization' }
HTML5StyleScope >> on: someStyles element: anElement pseudo: aName [

	styles := someStyles.
	element := anElement.
	pseudo := aName
]

{ #category : 'accessing' }
HTML5StyleScope >> ownVariable: aName [
	"Answer nil when the variable has its value from outside, and #none when it has no value."

	values at: aName ifPresent: [ :value | ^ value ].
	HTML5StyleNameGroups new groupsFrom: aName do: [ :group :isCircle |
			isCircle
				ifTrue: [ group do: [ :each | values at: each put: #none ] ]
				ifFalse: [ self compute: group first ] ].
	^ values at: aName
]

{ #category : 'private' }
HTML5StyleScope >> textIn: aDeclaration [

	^ aDeclaration textWith: [ :name | self variable: name ]
]

{ #category : 'accessing' }
HTML5StyleScope >> textOf: aProperty [
	"Answer the value of the property, with those of the variables in it. Answer nil without a declaration, when a variable has no value, or when its value makes the declaration wrong. The properties that I know have a few words as their value, but the content can have a long text. When it is too long for me, the styles say what stands for it."

	| text |
	text := (self valueOf: aProperty) ifNil: [ ^ nil ].
	text isTooLong ifTrue: [ ^ aProperty = 'content' ifTrue: [ styles unknownText ifNotNil: [ :sign | '"{1}"' format: { sign } ] ] ].
	^ (HTML5StyleDeclaration new
		   property: aProperty value: text contents isImportant: false;
		   isRight) ifTrue: [ text contents ]
]

{ #category : 'private' }
HTML5StyleScope >> valueOf: aProperty [
	"Answer nil when a variable in the value has none. A value such as var(--box, revert-layer) goes back to a weaker declaration only when the variable has no value."

	| text |
	text := self textIn: ((styles declarationOf: pseudo , aProperty for: element) ifNil: [ ^ nil ]).
	(self goesBack: text) ifFalse: [ ^ text ].
	^ ((self candidatesFor: aProperty) strongestWith: [ :each | (self textIn: each) ifNotNil: [ :other | other keyword ] ])
		  ifNotNil: [ :declaration | self textIn: declaration ]
]

{ #category : 'accessing' }
HTML5StyleScope >> variable: aName [
	"Answer the value of the variable, or nil when it has none."

	| own |
	pseudo ifEmpty: [ ^ styles variable: aName of: element ].
	own := self ownVariable: aName.
	own ifNil: [ ^ styles variable: aName of: element ].
	^ own == #none ifFalse: [ own ]
]

{ #category : 'private' }
HTML5StyleScope >> variableWith: aText [

	| word |
	aText ifNil: [ ^ #none ].
	word := aText keyword.
	word = 'initial' ifTrue: [ ^ #none ].
	^ (HTML5StyleDeclaration wordsForAll includes: word) ifFalse: [ aText ]
]
