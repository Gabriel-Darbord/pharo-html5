"
I make the content of an article ready to stand without its page. I make its addresses absolute, take away the boxes that have only another box in them, remove the classes that the program does not want, and answer a tree of plain elements.

```smalltalk
| content |
content := HTML5ArticleElement copyOf: (HTML5Parser parse: '<div><div class=x><a href=/cat>Cat</a></div></div>') body.
(HTML5ArticleFinisher new
	base: (HTML5ArticleAddress from: 'https://example.org/a');
	finish: content) html. ""'<body><div><a href=""""https://example.org/cat"""">Cat</a></div></body>'""
```

A link that runs a script does nothing without the page, so only what is in it stays. This does not make the content safe: see the documentation about articles.
"
Class {
	#name : 'HTML5ArticleFinisher',
	#superclass : 'Object',
	#instVars : [
		'content',
		'base',
		'hasBaseElement',
		'keptClasses'
	],
	#category : 'HTML5-Article-Steps',
	#package : 'HTML5-Article',
	#tag : 'Steps'
}

{ #category : 'private - addresses' }
HTML5ArticleFinisher >> absolute: aString [
	"What is no address, or cannot be completed, stays as it is. So does a place in the same page."

	(hasBaseElement not and: [ aString beginsWith: '#' ]) ifTrue: [ ^ aString ].
	^ (self addressFrom: aString) ifNil: [ aString ] ifNotNil: [ :address | address asString ]
]

{ #category : 'private - addresses' }
HTML5ArticleFinisher >> absoluteSet: aString [
	"The string has addresses, each with the size of the picture after it. All that is not an address stays."

	| stream |
	stream := aString readStream.
	^ String streamContents: [ :out |
			  [ stream atEnd ] whileFalse: [
					  | word commas |
					  out nextPutAll: (self nextFrom: stream while: [ :each | each == $, or: [ HTML5Characters whitespace includes: each ] ]).
					  word := self nextFrom: stream while: [ :each | (HTML5Characters whitespace includes: each) not ].
					  commas := word size - (word findLast: [ :each | each ~= $, ]).
					  word size > commas ifTrue: [ out nextPutAll: (self absolute: (word allButLast: commas)) ].
					  out nextPutAll: (word last: commas).
					  commas = 0 ifTrue: [ out nextPutAll: (self nextFrom: stream while: [ :each | each ~= $, ]) ] ] ]
]

{ #category : 'private' }
HTML5ArticleFinisher >> addElement: anElement to: aCopy [

	| copy |
	copy := self plainCopyOf: anElement.
	aCopy link: copy before: nil.
	^ copy
]

{ #category : 'private' }
HTML5ArticleFinisher >> addText: aString to: anElement [
	"What was between two texts can be gone. They are one text then."

	| last |
	last := anElement lastChild.
	(last isNotNil and: [ last isText ])
		ifTrue: [ last append: aString from: 1 to: aString size ]
		ifFalse: [ anElement link: (HTML5Text with: aString) before: nil ]
]

{ #category : 'private - addresses' }
HTML5ArticleFinisher >> addressFrom: aString [

	^ HTML5ArticleAddressParser new parse: aString in: base
]

{ #category : 'accessing' }
HTML5ArticleFinisher >> base: anAddress [
	"The address is that of the page, or nil."

	base := anAddress
]

{ #category : 'private - addresses' }
HTML5ArticleFinisher >> complete: aName of: anElement [

	(anElement attributeAt: aName) ifNotNil: [ :value |
		value isEmpty ifFalse: [ anElement attributeAt: aName put: (self absolute: value) ] ]
]

{ #category : 'private - addresses' }
HTML5ArticleFinisher >> completeAddresses [

	(content elementsNamedAnyOf: #( a )) do: [ :each | self completeLink: each ].
	(content elementsNamedAnyOf: #( img picture figure video audio source )) do: [ :each |
			#( 'src' 'poster' ) do: [ :name | self complete: name of: each ].
			(each attributeAt: 'srcset') ifNotNil: [ :value | each attributeAt: 'srcset' put: (self absoluteSet: value) ] ].
	(content elementsNamedAnyOf: #( iframe embed )) do: [ :each | self complete: 'src' of: each ].
	(content elementsNamedAnyOf: #( object )) do: [ :each | self complete: 'data' of: each ].
	(content elementsNamedAnyOf: #( param )) do: [ :each | each namesFilm ifTrue: [ self complete: 'value' of: each ] ]
]

{ #category : 'private - addresses' }
HTML5ArticleFinisher >> completeLink: aLink [

	((aLink attributeAt: 'href') ifNil: [ ^ self ] ifNotNil: [ :address | self isScript: address ]) ifFalse: [
		^ self complete: 'href' of: aLink ].
	(aLink firstChild isNotNil and: [ aLink firstChild == aLink lastChild and: [ aLink firstChild isText ] ]) ifTrue: [
		^ aLink replaceWith: aLink firstChild ].
	aLink rename: 'span'.
	aLink attributes asArray do: [ :each | aLink removeAttribute: each name ]
]

{ #category : 'running' }
HTML5ArticleFinisher >> finish: anElement [

	content := anElement.
	self completeAddresses.
	self removeBoxesInBoxes.
	self removeClasses.
	^ self plainCopy
]

{ #category : 'initialization' }
HTML5ArticleFinisher >> initialize [

	super initialize.
	hasBaseElement := false.
	keptClasses := #(  )
]

{ #category : 'private - boxes' }
HTML5ArticleFinisher >> isBox: anElement [

	^ (anElement isHTMLNamed: #div) or: [ anElement isHTMLNamed: #section ]
]

{ #category : 'private - addresses' }
HTML5ArticleFinisher >> isScript: aString [
	"The address is read first, because a browser takes no notice of a line break in the word `javascript`."

	(aString includes: $:) ifFalse: [ ^ false ].
	^ (self addressFrom: aString) ifNil: [ false ] ifNotNil: [ :address | address scheme = 'javascript' ]
]

{ #category : 'accessing' }
HTML5ArticleFinisher >> keptClasses: aCollection [

	keptClasses := aCollection
]

{ #category : 'private - addresses' }
HTML5ArticleFinisher >> nextFrom: aStream while: aBlock [

	^ String streamContents: [ :out |
		  [ aStream atEnd not and: [ aBlock value: aStream peek ] ] whileTrue: [ out nextPut: aStream next ] ]
]

{ #category : 'private - boxes' }
HTML5ArticleFinisher >> onlyBoxIn: aBox [

	^ (aBox onlyChildNamed: #div) ifNil: [ aBox onlyChildNamed: #section ]
]

{ #category : 'private' }
HTML5ArticleFinisher >> plainCopy [
	"The elements of the steps know more than an article needs."

	| copy waiting |
	copy := self plainCopyOf: content.
	waiting := OrderedCollection with: content -> copy.
	[ waiting isEmpty ] whileFalse: [
			waiting removeLast in: [ :pair |
					pair key childrenDo: [ :each |
							each isText
								ifTrue: [ self addText: each data to: pair value ]
								ifFalse: [ waiting addLast: each -> (self addElement: each to: pair value) ] ] ] ].
	^ copy
]

{ #category : 'private' }
HTML5ArticleFinisher >> plainCopyOf: anElement [

	^ HTML5Element new
		  name: anElement name namespace: anElement namespace attributes: anElement attributes copy;
		  yourself
]

{ #category : 'initialization' }
HTML5ArticleFinisher >> readBaseOf: aDocument [
	"A page can say that its relative addresses start from another place."

	| element |
	element := aDocument firstElementSelect: [ :each | (each isHTMLNamed: #base) and: [ each includesAttribute: 'href' ] ].
	element ifNil: [ ^ self ].
	(self addressFrom: (element attributeAt: 'href')) ifNotNil: [ :address |
			base := address.
			hasBaseElement := true ]
]

{ #category : 'private - boxes' }
HTML5ArticleFinisher >> removeBoxesInBoxes [

	| element |
	element := content nextElementInside: content.
	[ element isNil ] whileFalse: [
			element := (self isBox: element)
				           ifTrue: [ self simplify: element ]
				           ifFalse: [ element nextElementInside: content ] ]
]

{ #category : 'private - classes' }
HTML5ArticleFinisher >> removeClasses [

	self removeClassesOf: content.
	content elementsDo: [ :each | self removeClassesOf: each ]
]

{ #category : 'private - classes' }
HTML5ArticleFinisher >> removeClassesOf: anElement [

	| classes |
	classes := anElement classes select: [ :each | keptClasses includes: each ].
	classes isEmpty
		ifTrue: [ anElement removeAttribute: 'class' ]
		ifFalse: [ anElement attributeAt: 'class' put: (' ' join: classes) ]
]

{ #category : 'private - boxes' }
HTML5ArticleFinisher >> simplify: aBox [
	"Answer the next element. Of boxes that have each only the next one in them, the last one stays, and the attributes of the first one win."

	| boxes last next |
	boxes := OrderedCollection new.
	last := aBox.
	[ (next := self onlyBoxIn: last) isNil ] whileFalse: [
			boxes addFirst: last.
			last := next ].
	last takeAttributesOf: boxes.
	last == aBox ifFalse: [ aBox replaceWith: last ].
	last isWithoutContent ifFalse: [ ^ last nextElementInside: content ].
	next := last nextElementAfterMyTreeInside: content.
	last remove.
	^ next
]
