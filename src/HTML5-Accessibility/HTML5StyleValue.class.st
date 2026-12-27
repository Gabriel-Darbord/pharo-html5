"
I am the value of a declaration in a style, cut at each `var()`. So I can put the values of the variables in it.

```smalltalk
| value |
value := HTML5StyleReader new readValue: 'inline var(--box, var(--other, flex))'.
value names. ""#('--box' '--other')""
value textWith: [ :name | name = '--box' ifTrue: [ 'grid' ] ]. ""'inline grid'""
value textWith: [ :name | nil ]. ""'inline flex'""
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

{ #category : 'accessing' }
HTML5StyleValue >> names [
	"Answer those of all variables, also of those after a comma."

	^ references flatCollect: [ :each | { each key } , (each value ifNil: [ #(  ) ] ifNotNil: [ :other | other names ]) ] as: Array
]

{ #category : 'converting' }
HTML5StyleValue >> textWith: aBlock [
	"The block answers the text of the variable with this name, or nil. Answer nil when a variable has no text and no comma. Variables in variables can make a text longer and longer. So I add no more after 10000 characters: a text that long is a value, and wrong for each property whose words I know."

	| found size |
	found := OrderedCollection with: texts first.
	size := 0.
	references withIndexDo: [ :each :index |
			| text |
			text := (aBlock value: each key) ifNil: [ each value ifNotNil: [ :other | other textWith: aBlock ] ].
			text ifNil: [ ^ nil ].
			size > 10000 ifFalse: [
					found
						add: (text first: (text size min: 10001));
						add: (texts at: index + 1).
					size := size + text size ] ].
	^ ' ' join: (found reject: [ :each | each isEmpty ])
]

{ #category : 'initialization' }
HTML5StyleValue >> texts: someStrings references: someAssociations [

	texts := someStrings.
	references := someAssociations
]
