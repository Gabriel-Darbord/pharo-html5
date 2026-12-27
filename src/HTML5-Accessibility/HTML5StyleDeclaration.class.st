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

{ #category : 'testing' }
HTML5StyleDeclaration >> isImportant [

	^ isImportant
]

{ #category : 'testing' }
HTML5StyleDeclaration >> isRight [
	"Can I use it? I know a value with a variable only where it can hide an element."

	self isSupported ifFalse: [ ^ false ].
	^ self isVariable or: [ self usesVariable not or: [ #( 'display' 'visibility' 'opacity' ) includes: property ] ]
]

{ #category : 'testing' }
HTML5StyleDeclaration >> isSupported [
	"A browser drops a declaration whose value it cannot read. I know the words of some properties, and take the values of the others for right. With a variable, a browser reads the value only later."

	| word |
	self usesVariable ifTrue: [ ^ self parsedValue isNotNil ].
	self isVariable ifTrue: [ ^ true ].
	value isEmpty ifTrue: [ ^ false ].
	word := self keyword.
	(self class wordsForAll includes: word) ifTrue: [ ^ true ].
	property = 'display' ifTrue: [ ^ word substrings allSatisfy: [ :each | self class displayWords includes: each ] ].
	property = 'visibility' ifTrue: [ ^ #( 'visible' 'hidden' 'collapse' ) includes: word ].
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
	"Answer my value, with the texts that the block answers for the names of the variables in it. Answer nil when one is missing."

	^ self usesVariable
		  ifTrue: [ self parsedValue textWith: aBlock ]
		  ifFalse: [ value ]
]

{ #category : 'testing' }
HTML5StyleDeclaration >> usesVariable [
	"Answer whether the value has a variable, as in var(--box, none)."

	^ value includesSubstring: 'var(' caseSensitive: false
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
