"
I am the value of a declaration in a style, cut at each `var()`. So I can put the values of the variables in it.

```smalltalk
| value |
value := HTML5StyleReader new readValue: 'inline var(--box, var(--other, flex))'.
value names. ""#('--box' '--other')""
(value textWith: [ :name | name = '--box' ifTrue: [ HTML5StyleText on: 'grid' ] ]) contents. ""'inline grid'""
(value textWith: [ :name | nil ]) contents. ""'inline flex'""
```

I have one text more than references. A reference is an association from the name of the variable to the value after its comma, or to nil without a comma.
"
Class {
	#name : 'HTML5StyleValue',
	#superclass : 'Object',
	#instVars : [
		'texts',
		'references'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'testing' }
HTML5StyleValue >> hasNames [

	^ references isNotEmpty
]

{ #category : 'accessing' }
HTML5StyleValue >> names [
	"Answer those of all variables, also of those after a comma."

	^ references flatCollect: [ :each | { each key } , (each value ifNil: [ #(  ) ] ifNotNil: [ :other | other names ]) ] as: Array
]

{ #category : 'converting' }
HTML5StyleValue >> textWith: aBlock [
	"The block answers the HTML5StyleText of the variable with this name, or nil. Answer such a text, or nil when a variable has none and no comma."

	| found |
	found := OrderedCollection with: (HTML5StyleText on: texts first).
	references withIndexDo: [ :each :index |
			| text |
			text := (aBlock value: each key) ifNil: [ each value ifNotNil: [ :other | other textWith: aBlock ] ].
			found
				add: (text ifNil: [ ^ nil ]);
				add: (HTML5StyleText on: (texts at: index + 1)) ].
	^ HTML5StyleText joining: found asArray
]

{ #category : 'initialization' }
HTML5StyleValue >> texts: someStrings references: someAssociations [

	texts := someStrings.
	references := someAssociations
]
