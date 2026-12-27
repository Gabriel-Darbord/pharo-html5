"
I am one declaration of a style sheet or of a `style` attribute, such as `display: none !important`. My value is the text after the colon, without the comments and without the mark.

```smalltalk
| declaration |
declaration := (HTML5StyleReader new readDeclarations: 'Display: NONE !important') first.
declaration property. ""'display'""
declaration keyword. ""'none'""
declaration isImportant. ""true""
```
"
Class {
	#name : 'HTML5StyleDeclaration',
	#superclass : 'Object',
	#instVars : [
		'property',
		'value',
		'isImportant',
		'parsed'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'accessing' }
HTML5StyleDeclaration class >> displayWords [

	^ #( 'none' 'contents' 'block' 'inline' 'flow' 'flow-root' 'inline-block' 'run-in' 'list-item' 'flex' 'inline-flex' 'grid' 'inline-grid'
	     'ruby' 'math' 'table' 'inline-table' 'table-row' 'table-cell' 'table-row-group' 'table-header-group' 'table-footer-group'
	     'table-column' 'table-column-group' 'table-caption' 'ruby-base' 'ruby-text' 'ruby-base-container' 'ruby-text-container'
	     '-webkit-box' '-webkit-inline-box' '-webkit-flex' '-webkit-inline-flex' '-ms-flexbox' '-ms-grid' )
]

{ #category : 'accessing' }
HTML5StyleDeclaration class >> usedProperties [
	"The others say nothing that a rule asks for, so a sheet does not keep them."

	^ #( 'display' 'visibility' 'content' 'content-visibility' 'opacity' 'position' 'left' 'right' 'top' 'bottom' 'width' 'height'
	     'overflow' 'clip' 'clip-path' 'margin-left' 'margin-top' 'text-indent' 'font' 'font-size' 'font-family' 'letter-spacing'
	     'word-spacing' 'transform' 'rotate' )
]

{ #category : 'accessing' }
HTML5StyleDeclaration class >> wordsForAll [
	"Each property can have these."

	^ #( 'inherit' 'initial' 'unset' 'revert' 'revert-layer' )
]

{ #category : 'accessing' }
HTML5StyleDeclaration class >> wordsToGoBack [
	"With these, a weaker declaration counts."

	^ #( 'revert' 'revert-layer' )
]

{ #category : 'testing' }
HTML5StyleDeclaration >> goesBack [
	"Does a weaker declaration count in my place?"

	^ self class wordsToGoBack includes: self keyword
]

{ #category : 'testing' }
HTML5StyleDeclaration >> hides [
	"Do I hide an element or its text? Answer nil when my value alone does not say it."

	| word |
	word := self keyword.
	(self usesVariable or: [ self class wordsForAll includes: word ]) ifTrue: [ ^ nil ].
	property = 'display' ifTrue: [ ^ word = 'none' ].
	property = 'visibility' ifTrue: [ ^ word ~= 'visible' ].
	property = 'content' ifTrue: [ ^ #( 'none' 'normal' ) includes: word ].
	^ nil
]

{ #category : 'private' }
HTML5StyleDeclaration >> isDisplay: someWords [
	"Most words stand alone. Several words say how the box is in the page, what is in it, and whether it is an item of a list, each once and in every order: https://www.w3.org/TR/css-display-3/#the-display-properties"

	| inner outer others |
	someWords size = 1 ifTrue: [ ^ self class displayWords includes: someWords first ].
	outer := someWords select: [ :each | #( 'block' 'inline' 'run-in' ) includes: each ].
	inner := someWords select: [ :each | #( 'flow' 'flow-root' 'table' 'flex' 'grid' 'ruby' 'math' ) includes: each ].
	others := someWords size - outer size - inner size.
	(outer size > 1 or: [ inner size > 1 ]) ifTrue: [ ^ false ].
	others = 0 ifTrue: [ ^ true ].
	^ others = 1 and: [
		  (someWords includes: 'list-item') and: [ inner allSatisfy: [ :each | #( 'flow' 'flow-root' ) includes: each ] ] ]
]

{ #category : 'testing' }
HTML5StyleDeclaration >> isImportant [

	^ isImportant
]

{ #category : 'testing' }
HTML5StyleDeclaration >> isRight [
	"Can I use it? I know a value with a variable only where it can hide an element or add a text."

	self isSupported ifFalse: [ ^ false ].
	^ self isVariable or: [ self usesVariable not or: [ #( 'display' 'visibility' 'opacity' 'content' ) includes: property ] ]
]

{ #category : 'testing' }
HTML5StyleDeclaration >> isSupported [
	"A browser drops a declaration whose value it cannot read. I know the values of some properties, and take those of the others for right. With a variable, a browser reads the value only later."

	| word |
	self usesVariable ifTrue: [ ^ self parsedValue isNotNil ].
	self isVariable ifTrue: [ ^ true ].
	value isEmpty ifTrue: [ ^ false ].
	word := self keyword.
	(self class wordsForAll includes: word) ifTrue: [ ^ true ].
	property = 'display' ifTrue: [ ^ self isDisplay: word substrings ].
	property = 'visibility' ifTrue: [ ^ #( 'visible' 'hidden' 'collapse' ) includes: word ].
	property = 'content' ifTrue: [ ^ (HTML5StyleReader new readContent: value) isRight ].
	property = 'opacity' ifTrue: [ ^ HTML5StyleLength isShare: word ].
	(property = 'letter-spacing' or: [ property = 'word-spacing' ]) ifTrue: [
		^ word = 'normal' or: [ HTML5StyleLength isLength: word ] ].
	^ true
]

{ #category : 'testing' }
HTML5StyleDeclaration >> isUsed [
	"Answer whether some rule asks for the property."

	^ self isVariable or: [ self class usedProperties includes: property ]
]

{ #category : 'testing' }
HTML5StyleDeclaration >> isVariable [

	^ property beginsWith: '--'
]

{ #category : 'accessing' }
HTML5StyleDeclaration >> keyword [
	"Answer my value in lowercase, for the properties whose value is a word."

	^ HTML5Characters lowercase: value
]

{ #category : 'converting' }
HTML5StyleDeclaration >> longhands [
	"The property font has a size and the names of fonts."

	| size |
	property = 'font' ifFalse: [ ^ { self } ].
	size := (self class wordsForAll includes: self keyword)
		        ifTrue: [ value ]
		        ifFalse: [
				        (self keyword substrings collect: [ :each | each copyUpTo: $/ ])
					        detect: [ :each | HTML5StyleLength isSize: each ]
					        ifNone: [ 'medium' ] ].
	^ {
		  ('font-size' -> size).
		  ('font-family' -> value) } collect: [ :each |
			  self class new
				  property: each key value: each value isImportant: isImportant;
				  yourself ]
]

{ #category : 'private' }
HTML5StyleDeclaration >> parsedValue [
	"Answer nil when a var() in it is wrong."

	^ parsed ifNil: [ parsed := HTML5StyleReader new readValue: value ]
]

{ #category : 'printing' }
HTML5StyleDeclaration >> printOn: aStream [

	aStream
		nextPutAll: property;
		nextPutAll: ': ';
		nextPutAll: value.
	isImportant ifTrue: [ aStream nextPutAll: ' !important' ]
]

{ #category : 'accessing' }
HTML5StyleDeclaration >> property [
	"Answer my name in lowercase. That of a variable is as the page writes it."

	^ property
]

{ #category : 'initialization' }
HTML5StyleDeclaration >> property: aString value: aValue isImportant: aBoolean [

	property := aString.
	value := aValue.
	isImportant := aBoolean
]

{ #category : 'accessing' }
HTML5StyleDeclaration >> textWith: aBlock [
	"Answer my value as an HTML5StyleText. The block answers such a text for the name of each variable in it, or nil. Answer nil when one is missing."

	^ self usesVariable
		  ifTrue: [ self parsedValue textWith: aBlock ]
		  ifFalse: [ HTML5StyleText on: value ]
]

{ #category : 'testing' }
HTML5StyleDeclaration >> usesVariable [
	"Answer whether the value has a variable, as in var(--box, none). A var() that is wrong counts too. In a string or in an address, these signs mean nothing."

	^ (value includes: $() and: [ self parsedValue ifNil: [ true ] ifNotNil: [ :found | found hasNames ] ]
]

{ #category : 'accessing' }
HTML5StyleDeclaration >> value [

	^ value
]

{ #category : 'accessing' }
HTML5StyleDeclaration >> variableNames [
	"Answer those of the variables that my value asks for."

	^ self usesVariable
		  ifTrue: [ self parsedValue names ]
		  ifFalse: [ #(  ) ]
]
