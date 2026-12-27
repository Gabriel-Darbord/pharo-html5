"
I am the type in an `attr()` of a style sheet, such as `type(<number>)` or `px`. The value of the attribute must have this type, or else the text after the comma counts.

```smalltalk
(HTML5StyleAttributeType on: 'type(<number>)') read: '42'. ""#wrong->nil""
(HTML5StyleAttributeType on: 'type(<number>)') read: 'many'. ""nil""
(HTML5StyleAttributeType on: 'type(<string>)') read: '""many""'. ""#text->'many'""
(HTML5StyleAttributeType on: 'type(<color>)') read: 'red'. ""#unknown->nil""
```

I am only for the property `content`. A number or a length is no text, so it makes the whole value wrong. I do not read colours, pictures and words, and say that I do not know. The rules are in https://www.w3.org/TR/css-values-5/#attr-notation
"
Class {
	#name : 'HTML5StyleAttributeType',
	#superclass : 'Object',
	#instVars : [
		'tokens'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'accessing' }
HTML5StyleAttributeType class >> names [
	"Answer the words that stand between the signs < and >."

	^ #( 'angle' 'color' 'custom-ident' 'image' 'integer' 'length' 'length-percentage' 'number' 'percentage' 'resolution'
	     'string' 'time' 'transform-function' 'transform-list' )
]

{ #category : 'instance creation' }
HTML5StyleAttributeType class >> on: aString [

	^ self onTokens: (HTML5SelectorTokenizer on: aString) tokens allButLast
]

{ #category : 'instance creation' }
HTML5StyleAttributeType class >> onTokens: someTokens [
	"Those of HTML5SelectorTokenizer, without the end."

	^ self new
		  tokens: someTokens;
		  yourself
]

{ #category : 'accessing' }
HTML5StyleAttributeType class >> units [
	"Answer the units of each type."

	^ Dictionary newFromPairs: {
			  'length'.
			  (HTML5StyleLength units copyWithout: '%').
			  'length-percentage'.
			  HTML5StyleLength units.
			  'percentage'.
			  #( '%' ).
			  'angle'.
			  #( 'deg' 'grad' 'rad' 'turn' ).
			  'time'.
			  #( 's' 'ms' ).
			  'resolution'.
			  #( 'dpi' 'dpcm' 'dppx' 'x' ).
			  'frequency'.
			  #( 'hz' 'khz' ).
			  'flex'.
			  #( 'fr' ) }
]

{ #category : 'testing' }
HTML5StyleAttributeType >> is: aToken a: aName [

	| type units |
	type := aToken type.
	aName = '<string>' ifTrue: [ ^ type == #string ].
	aName = '<custom-ident>' ifTrue: [ ^ aToken isIdentifier ].
	aName = '<number>' ifTrue: [ ^ type == #number ].
	aName = '<integer>' ifTrue: [ ^ aToken isInteger ].
	(aName beginsWith: '<') ifFalse: [ ^ aToken isIdentifier and: [ aToken value = aName ] ].
	units := self class units at: (aName copyWithoutAll: '<>').
	type == #percentage ifTrue: [ ^ units includes: '%' ].
	type == #dimension ifTrue: [ ^ units includes: (HTML5Characters lowercase: aToken value value) ].
	^ aToken isInteger and: [ aToken value = 0 and: [ aName beginsWith: '<length' ] ]
]

{ #category : 'testing' }
HTML5StyleAttributeType >> isCalculation: someTokens as: aName [
	"I do not compute it, and do not look at its units."

	^ someTokens first type == #function and: [
			  (HTML5StyleLength calculations includes: (HTML5Characters lowercase: someTokens first value)) and: [
				  (aName beginsWith: '<') and: [ (#( '<string>' '<custom-ident>' ) includes: aName) not ] ] ]
]

{ #category : 'testing' }
HTML5StyleAttributeType >> isRight [
	"A word that is no unit is right too, but then no attribute has this type."

	^ self isWord or: [ self syntax isNotNil ]
]

{ #category : 'testing' }
HTML5StyleAttributeType >> isWord [

	^ tokens size = 1 and: [ tokens first isIdentifier or: [ tokens first isDelimiter: $% ] ]
]

{ #category : 'private' }
HTML5StyleAttributeType >> itemsIn: someComponents multiplier: aCharacter [
	"Answer the parts of the value without the commas between them, or nothing when their number or a comma is wrong. The multiplier is a plus sign for a list with spaces, and # for one with commas. Without it there is one part."

	| isComma items |
	isComma := [ :each | each first isDelimiter: $, ].
	aCharacter = $# ifFalse: [
			^ ((aCharacter isNil and: [ someComponents size > 1 ]) or: [ someComponents anySatisfy: isComma ])
				  ifTrue: [ #(  ) ]
				  ifFalse: [ someComponents ] ].
	"The property content can have no comma, but the type is right."
	items := someComponents splitOn: isComma.
	^ (items allSatisfy: [ :each | each size = 1 ])
		  ifTrue: [ items collect: [ :each | each first ] ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'reading' }
HTML5StyleAttributeType >> read: aString [
	"Answer nil when the attribute with this value does not have my type. Else answer what the value is in the property content, as HTML5StyleContent has it."

	| components |
	self isWord ifTrue: [ ^ self readWord: aString ].
	components := (HTML5StyleReader new readContent: aString) components.
	self syntax do: [ :each | (self read: components as: each key multiplier: each value) ifNotNil: [ :found | ^ found ] ].
	^ nil
]

{ #category : 'reading' }
HTML5StyleAttributeType >> read: someComponents as: aName multiplier: aCharacter [
	"Answer nil when these parts of a value do not have the type with this name."

	| items |
	aName = '*' ifTrue: [ ^ #unknown -> nil ].
	items := self itemsIn: someComponents multiplier: (aName = '<transform-list>'
			          ifTrue: [ $+ ]
			          ifFalse: [ aCharacter ]).
	items ifEmpty: [ ^ nil ].
	(#( '<color>' '<image>' '<transform-function>' '<transform-list>' ) includes: aName) ifTrue: [ ^ #unknown -> nil ].
	(items allSatisfy: [ :each | (self isCalculation: each as: aName) or: [ each size = 1 and: [ self is: each first a: aName ] ] ])
		ifFalse: [ ^ nil ].
	(aCharacter = $# and: [ items size > 1 ]) ifTrue: [ ^ #wrong -> nil ].
	aName = '<string>' ifTrue: [ ^ #text -> ('' join: (items collect: [ :each | each first value ])) ].
	^ (aName = '<custom-ident>' or: [ (aName beginsWith: '<') not or: [ items anySatisfy: [ :each | each size > 1 ] ] ])
		  ifTrue: [ #unknown -> nil ]
		  ifFalse: [ #wrong -> nil ]
]

{ #category : 'reading' }
HTML5StyleAttributeType >> readWord: aString [
	"The attribute has only the number, and I give it the unit."

	| values |
	self word = 'raw-string' ifTrue: [ ^ #text -> aString ].
	values := (HTML5SelectorTokenizer on: aString trimBoth) tokens.
	(values size = 2 and: [ values first type == #number ]) ifFalse: [ ^ nil ].
	^ (self word = 'number' or: [ self class units anySatisfy: [ :each | each includes: self word ] ]) ifTrue: [ #wrong -> nil ]
]

{ #category : 'private' }
HTML5StyleAttributeType >> syntax [
	"Answer the types that I allow, each with its multiplier or nil. Answer nil when I am wrong. The text in the brackets can also be a string."

	| parts found |
	(tokens size > 2 and: [ tokens first type == #function and: [ (HTML5Characters lowercase: tokens first value) = 'type' ] ])
		ifFalse: [ ^ nil ].
	(tokens last isDelimiter: $)) ifFalse: [ ^ nil ].
	parts := self withoutSpacesAround: (tokens copyFrom: 2 to: tokens size - 1).
	(parts size = 1 and: [ parts first type == #string ]) ifTrue: [
		parts := self withoutSpacesAround: (HTML5SelectorTokenizer on: parts first value) tokens allButLast ].
	(parts size = 1 and: [ parts first isDelimiter: $* ]) ifTrue: [ ^ { ('*' -> nil) } ].
	found := OrderedCollection new.
	(parts splitOn: [ :each | each isDelimiter: $| ]) do: [ :each |
		found add: ((self syntaxIn: (self withoutSpacesAround: each)) ifNil: [ ^ nil ]) ].
	^ found asArray
]

{ #category : 'private' }
HTML5StyleAttributeType >> syntaxIn: someTokens [
	"The tokens are one part of the syntax, such as <length>+ or auto. Answer nil when they are wrong. A list of transforms is a list already."

	| name multiplier |
	someTokens ifEmpty: [ ^ nil ].
	multiplier := '+#' detect: [ :each | someTokens last isDelimiter: each ] ifNone: [ nil ].
	name := multiplier ifNil: [ someTokens ] ifNotNil: [ someTokens allButLast ].
	(name size = 1 and: [ name first isIdentifier ]) ifTrue: [ ^ name first value -> multiplier ].
	(name size = 3 and: [ (name first isDelimiter: $<) and: [ name second isIdentifier and: [ name third isDelimiter: $> ] ] ])
		ifFalse: [ ^ nil ].
	name := name second value.
	(name = 'transform-list' and: [ multiplier isNotNil ]) ifTrue: [ ^ nil ].
	^ (self class names includes: name) ifTrue: [ ('<{1}>' format: { name }) -> multiplier ]
]

{ #category : 'initialization' }
HTML5StyleAttributeType >> tokens: someTokens [

	tokens := someTokens
]

{ #category : 'private' }
HTML5StyleAttributeType >> withoutSpacesAround: someTokens [

	| first last |
	first := someTokens findFirst: [ :each | each type ~~ #whitespace ].
	first = 0 ifTrue: [ ^ #(  ) ].
	last := someTokens findLast: [ :each | each type ~~ #whitespace ].
	^ someTokens copyFrom: first to: last
]

{ #category : 'private' }
HTML5StyleAttributeType >> word [

	^ tokens first isIdentifier
		  ifTrue: [ HTML5Characters lowercase: tokens first value ]
		  ifFalse: [ '%' ]
]
