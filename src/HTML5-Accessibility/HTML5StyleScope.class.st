"
I know the values of the variables that a style declares for one element, or for one of its pseudo-elements such as `::before`. So I can put them into the value of another property.

```smalltalk
| page styles scope |
page := HTML5Parser parse: '<style>p { --a: 1 } p::before { --b: var(--a) 2 }</style><p>'.
styles := HTML5Styles on: page.
scope := HTML5StyleScope on: styles element: (page firstElementNamed: 'p') pseudo: 'before'.
scope variable: '--a'. ""'1'""
scope variable: '--b'. ""'1 2'""
scope variable: '--c'. ""nil""
```

The name of the pseudo-element is empty when I am for the element. A pseudo-element has the variables of its element, and an element those of the element around it, unless they declare their own.

A variable can need others. I compute the values in an order in which each one is there before somebody needs it. Variables that need each other have no value.
"
Class {
	#name : 'HTML5StyleScope',
	#superclass : 'Object',
	#instVars : [
		'styles',
		'element',
		'pseudo',
		'values'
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
HTML5StyleScope >> computeAll: someNames [
	"They need each other when they are more than one. A name alone can need itself."

	| isCircle |
	isCircle := someNames size > 1 or: [ (self namesNeededBy: someNames first) includes: someNames first ].
	someNames do: [ :each |
			values at: each put: (isCircle
					 ifTrue: [ #none ]
					 ifFalse: [ self computeVariable: each ]) ]
]

{ #category : 'private' }
HTML5StyleScope >> computeVariable: aName [
	"The values of the variables that it needs are there already."

	| text word |
	text := (self textOf: aName ifAbsent: [ ^ nil ]) ifNil: [ ^ #none ].
	word := HTML5Characters lowercase: text.
	word = 'initial' ifTrue: [ ^ #none ].
	^ (HTML5StyleDeclaration wordsForAll includes: word) ifFalse: [ text ]
]

{ #category : 'initialization' }
HTML5StyleScope >> initialize [

	super initialize.
	values := Dictionary new
]

{ #category : 'private' }
HTML5StyleScope >> namesNeededBy: aName [
	"These are all variables in its declaration, also after a comma, but only those that I did not compute before. When the declaration can go back to a weaker one, I take the names in all of them."

	| declaration |
	(values includesKey: aName) ifTrue: [ ^ #(  ) ].
	declaration := (styles declarationOf: pseudo , aName for: element) ifNil: [ ^ #(  ) ].
	^ (declaration usesVariable and: [ declaration value includesSubstring: 'revert' caseSensitive: false ])
		  ifTrue: [ (self candidatesFor: aName) variableNames ]
		  ifFalse: [ declaration variableNames ]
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
	(HTML5StyleNameGroups needs: [ :name | self namesNeededBy: name ]) groupsFrom: aName do: [ :group | self computeAll: group ].
	^ values at: aName
]

{ #category : 'private' }
HTML5StyleScope >> textIn: aDeclaration [

	^ aDeclaration textWith: [ :name | self variable: name ]
]

{ #category : 'accessing' }
HTML5StyleScope >> textOf: aProperty [
	"Answer the value of the property, with those of the variables in it. Answer nil without a declaration, when a variable has no value, or when its value makes the declaration wrong."

	| text |
	text := (self textOf: aProperty ifAbsent: [ ^ nil ]) ifNil: [ ^ nil ].
	^ (HTML5StyleDeclaration new
		   property: aProperty value: text isImportant: false;
		   isRight) ifTrue: [ text ]
]

{ #category : 'private' }
HTML5StyleScope >> textOf: aName ifAbsent: aBlock [
	"Answer nil when a variable in the value has none. A value such as var(--box, revert-layer) goes back to a weaker declaration only when the variable has no value."

	| declaration text |
	declaration := (styles declarationOf: pseudo , aName for: element) ifNil: [ ^ aBlock value ].
	text := self textIn: declaration.
	(HTML5StyleDeclaration wordsToGoBack includes: (self wordIn: declaration)) ifFalse: [ ^ text ].
	declaration := (self candidatesFor: aName) strongestWith: [ :each | self wordIn: each ].
	^ self textIn: (declaration ifNil: [ ^ aBlock value ])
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
HTML5StyleScope >> wordIn: aDeclaration [

	^ (self textIn: aDeclaration) ifNotNil: [ :text | HTML5Characters lowercase: text ]
]
