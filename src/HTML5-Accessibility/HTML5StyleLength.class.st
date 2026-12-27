"
I am a number with a unit in a style, such as `-9999px`, `1.5em`, `50%` or `90deg`.

```smalltalk
| length |
length := HTML5StyleLength on: '1.5em'.
length number. ""1.5""
length pixelsWithFont: 20 rootFont: 16. ""30.0""
(HTML5StyleLength on: '0.25turn') degrees. ""90.0""
HTML5StyleLength on: 'calc(1px + 2em)'. ""nil""
```

I do not know the size of the page, so I answer nil for the pixels of a percentage and of units such as `vw`.
"
Class {
	#name : 'HTML5StyleLength',
	#superclass : 'Object',
	#instVars : [
		'number',
		'unit'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'accessing' }
HTML5StyleLength class >> calculations [
	"Answer the functions whose result can be a length."

	^ #( 'calc' 'min' 'max' 'clamp' 'round' 'mod' 'rem' 'hypot' 'abs' )
]

{ #category : 'accessing' }
HTML5StyleLength class >> fontSizes [
	"Answer the pixels for the words of font-size, with the usual 16 pixels for medium."

	^ Dictionary newFromPairs:
		  #( 'xx-small' 9 'x-small' 10 'small' 13 'medium' 16 'large' 18 'x-large' 24 'xx-large' 32 'xxx-large' 48 )
]

{ #category : 'testing' }
HTML5StyleLength class >> isCalculation: aString [
	"Is it one function that computes a length? I look at the units, not at each step."

	| tokens depth units |
	tokens := (HTML5SelectorTokenizer on: aString trimBoth) tokens allButLast.
	(tokens isNotEmpty and: [
		 tokens first type == #function and: [ self calculations includes: (HTML5Characters lowercase: tokens first value) ] ])
		ifFalse: [ ^ false ].
	depth := 0.
	tokens withIndexDo: [ :each :index |
			each closingCharacter ifNotNil: [ depth := depth + 1 ].
			(each isDelimiter: $)) ifTrue: [ depth := depth - 1 ].
			(depth = 0 and: [ index < tokens size ]) ifTrue: [ ^ false ] ].
	units := tokens select: [ :each | #( #dimension #percentage ) includes: each type ] thenCollect: [ :each |
			         each type == #percentage
				         ifTrue: [ '%' ]
				         ifFalse: [ HTML5Characters lowercase: each value value ] ].
	^ (units anySatisfy: [ :each | self units includes: each ]) and: [
		  units allSatisfy: [ :each | (self units includes: each) or: [ #( 'deg' 'grad' 'rad' 'turn' ) includes: each ] ] ]
]

{ #category : 'testing' }
HTML5StyleLength class >> isLength: aString [
	"A calculation is a length too, even if I do not compute it."

	| length |
	length := self on: aString.
	length ifNil: [ ^ self isCalculation: aString ].
	^ (self units includes: length unit) or: [ length unit isEmpty and: [ length number = 0 ] ]
]

{ #category : 'testing' }
HTML5StyleLength class >> isShare: aString [
	"Is it a number or a percentage, as for the opacity? A calculation can be one."

	^ (self on: aString)
		  ifNil: [ self calculations anySatisfy: [ :each | aString beginsWith: each , '(' ] ]
		  ifNotNil: [ :length | #( '' '%' ) includes: length unit ]
]

{ #category : 'testing' }
HTML5StyleLength class >> isSize: aString [

	^ (self isLength: aString) or: [ self fontSizes includesKey: aString ]
]

{ #category : 'instance creation' }
HTML5StyleLength class >> on: aString [
	"Answer nil when the text is not one number with or without a unit."

	| tokens token stop text digits |
	tokens := (HTML5SelectorTokenizer on: aString trimBoth) tokens.
	token := tokens first.
	(tokens size = 2 and: [ #( #number #dimension #percentage ) includes: token type ]) ifFalse: [ ^ nil ].
	text := HTML5Characters lowercase: aString trimBoth.
	stop := token type == #dimension
		        ifTrue: [ text size - token value value size ]
		        ifFalse: [
				        token type == #percentage
					        ifTrue: [ text size - 1 ]
					        ifFalse: [ text size ] ].
	digits := text first: stop.
	^ (self readNumber: digits) ifNotNil: [ :number |
			  self new
				  number: number unit: (text allButFirst: stop);
				  yourself ]
]

{ #category : 'private' }
HTML5StyleLength class >> readNumber: aString [
	"CSS writes .5 and +1, which Pharo does not read."

	| text isNegative number |
	isNegative := aString beginsWith: '-'.
	text := ('+-' includes: aString first)
		        ifTrue: [ aString allButFirst ]
		        ifFalse: [ aString ].
	(text beginsWith: '.') ifTrue: [ text := '0' , text ].
	text size > 40 ifTrue: [ ^ nil ].
	number := [ Number readFrom: text ]
		          on: Error
		          do: [ ^ nil ].
	^ isNegative
		  ifTrue: [ number negated ]
		  ifFalse: [ number ]
]

{ #category : 'accessing' }
HTML5StyleLength class >> units [
	"Answer those of a length, with the sign for a percentage."

	^ #( '%' 'px' 'cm' 'mm' 'q' 'in' 'pt' 'pc' 'em' 'rem' 'ex' 'rex' 'ch' 'rch' 'cap' 'rcap' 'ic' 'ric' 'lh' 'rlh' 'vw' 'vh' 'vi'
	     'vb' 'vmin' 'vmax' 'svw' 'svh' 'svi' 'svb' 'svmin' 'svmax' 'lvw' 'lvh' 'lvi' 'lvb' 'lvmin' 'lvmax' 'dvw' 'dvh' 'dvi' 'dvb'
	     'dvmin' 'dvmax' 'cqw' 'cqh' 'cqi' 'cqb' 'cqmin' 'cqmax' )
]

{ #category : 'converting' }
HTML5StyleLength >> degrees [
	"Answer nil when I am no angle."

	unit = 'deg' ifTrue: [ ^ number ].
	unit = 'turn' ifTrue: [ ^ number * 360 ].
	unit = 'grad' ifTrue: [ ^ number * 9 / 10 ].
	unit = 'rad' ifTrue: [ ^ number * 180 / Float pi ].
	^ (unit isEmpty and: [ number = 0 ]) ifTrue: [ 0 ]
]

{ #category : 'accessing' }
HTML5StyleLength >> number [

	^ number
]

{ #category : 'initialization' }
HTML5StyleLength >> number: aNumber unit: aString [

	number := aNumber.
	unit := aString
]

{ #category : 'converting' }
HTML5StyleLength >> pixelsWithFont: aNumber rootFont: anotherNumber [
	"The arguments are font sizes in pixels, or nil when nobody knows them. Answer nil when I do not know the pixels."

	number = 0 ifTrue: [ ^ 0 ].
	unit = 'em' ifTrue: [ ^ aNumber ifNotNil: [ number * aNumber ] ].
	unit = 'rem' ifTrue: [ ^ anotherNumber ifNotNil: [ number * anotherNumber ] ].
	(unit = 'ex' or: [ unit = 'ch' ]) ifTrue: [ ^ nil ].
	^ (Dictionary newFromPairs: {
			   'px'.
			   1.
			   'in'.
			   96.
			   'cm'.
			   (9600 / 254).
			   'mm'.
			   (960 / 254).
			   'q'.
			   (240 / 254).
			   'pt'.
			   (4 / 3).
			   'pc'.
			   16 }) at: unit ifPresent: [ :factor | number * factor ] ifAbsent: [ nil ]
]

{ #category : 'printing' }
HTML5StyleLength >> printOn: aStream [

	aStream
		print: number;
		nextPutAll: unit
]

{ #category : 'accessing' }
HTML5StyleLength >> unit [

	^ unit
]
