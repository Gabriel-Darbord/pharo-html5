"
I repair images that a script would load. A page can have the address of such an image in two other places:

- in a `noscript` after the image, for browsers without scripts;
- in another attribute of the image, such as `data-src`, while `src` is missing or has a very small picture.

```smalltalk
| page |
page := HTML5ArticleElement copyOf: (HTML5Parser parse: '<img class=lazy data-src=/cat.jpg>') body.
HTML5ArticleImages new repairIn: page.
(page firstElementNamed: 'img') attributeAt: 'src'. ""'/cat.jpg'""
```
"
Class {
	#name : 'HTML5ArticleImages',
	#superclass : 'Object',
	#category : 'HTML5-Article-Steps',
	#package : 'HTML5-Article',
	#tag : 'Steps'
}

{ #category : 'private - noscript' }
HTML5ArticleImages >> addAddressesOf: anImage to: aNewImage [
	"An old address can be that of a better picture, so it is not lost."

	| all |
	all := aNewImage attributesByName.
	anImage attributesDo: [ :each |
			| name |
			name := each name.
			((#( 'src' 'srcset' ) includes: name) or: [ self hasImageName: each value ]) ifTrue: [
					(each value isEmpty or: [ (all at: name ifPresent: [ :other | other value ] ifAbsent: [ nil ]) = each value ]) ifFalse: [
							(all includesKey: name) ifTrue: [ name := 'data-old-' , name ].
							all at: name put: (each copyNamed: name value: each value) ] ] ].
	aNewImage attributesByName: all
]

{ #category : 'private' }
HTML5ArticleImages >> addImageTo: aFigure [
	"A figure without an image gets one."

	aFigure measure hasPictures ifTrue: [ ^ self ].
	self addressesOf: aFigure do: [ :name :address |
			| image |
			image := HTML5ArticleElement named: 'img'.
			image attributeAt: name put: address.
			^ aFigure link: image before: nil ]
]

{ #category : 'private' }
HTML5ArticleImages >> addressesOf: anElement do: aBlock [
	"Evaluate the block with `src` or `srcset`, and with the value, for each other attribute that says where a picture is."

	anElement attributesDo: [ :each |
			(#( 'src' 'srcset' 'alt' ) includes: each name) ifFalse: [
				(self attributeForAddress: each value) ifNotNil: [ :name | aBlock value: name value: each value ] ] ]
]

{ #category : 'private' }
HTML5ArticleImages >> attributeForAddress: aString [
	"Answer 'srcset' for a list of pictures with their sizes, 'src' for the address of one, and nil for anything else."

	| words |
	(self hasImageName: aString) ifFalse: [ ^ nil ].
	words := aString substrings: HTML5Characters whitespace.
	words size = 1 ifTrue: [ ^ (self hasImageName: words first allButFirst) ifTrue: [ 'src' ] ].
	words overlappingPairsDo: [ :address :size |
		(size first isDigit and: [ self endsWithImageName: address ]) ifTrue: [ ^ 'srcset' ] ].
	^ nil
]

{ #category : 'private - noscript' }
HTML5ArticleImages >> elementBefore: aNode [

	| node |
	node := aNode previousSibling.
	[ node isNil or: [ node isElement ] ] whileFalse: [ node := node previousSibling ].
	^ node
]

{ #category : 'testing' }
HTML5ArticleImages >> endsWithImageName: aString [

	^ self imageNameEnds anySatisfy: [ :each | aString endsWith: each caseSensitive: false ]
]

{ #category : 'private - noscript' }
HTML5ArticleImages >> hasAddress: anImage [
	"Answer whether an attribute of the image says where it is."

	anImage attributesDo: [ :each |
		((#( 'src' 'srcset' 'data-src' 'data-srcset' ) includes: each name) or: [ self hasImageName: each value ]) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
HTML5ArticleImages >> hasImageName: aString [
	"Answer whether the name of a file with a picture is in the string."

	^ self imageNameEnds anySatisfy: [ :each | aString includesSubstring: each caseSensitive: false ]
]

{ #category : 'private' }
HTML5ArticleImages >> imageNameEnds [

	^ #( '.jpg' '.jpeg' '.png' '.webp' )
]

{ #category : 'private - noscript' }
HTML5ArticleImages >> parseNoscript: aNoscript [
	"A parser that runs scripts has the inside of a noscript as one text."

	| text fragment |
	text := aNoscript firstChild.
	(text isNotNil and: [ text isText and: [ text data includesSubstring: '<img' caseSensitive: false ] ]) ifFalse: [ ^ self ].
	fragment := HTML5Parser new
		            isScripting: false;
		            parseFragment: text data in: 'div'.
	text remove.
	fragment childElements do: [ :each | aNoscript link: (HTML5ArticleElement copyOf: each) before: nil ]
]

{ #category : 'private' }
HTML5ArticleImages >> removePlaceholderOf: anImage [
	"Some pages have a picture of one pixel in src, written as data, until a script puts the right one there. A drawing can be small and still be one."

	| source start |
	source := (anImage attributeAt: 'src') ifNil: [ ^ self ].
	source := source trimBoth.
	(source beginsWith: 'data:' caseSensitive: false) ifFalse: [ ^ self ].
	start := source indexOf: $,.
	start = 0 ifTrue: [ ^ self ].
	((source first: start) includesSubstring: 'base64' caseSensitive: false) ifFalse: [ ^ self ].
	((source first: start) includesSubstring: 'svg' caseSensitive: false) ifTrue: [ ^ self ].
	source size - start >= 133 ifTrue: [ ^ self ].
	anImage attributesDo: [ :each |
		(each name ~= 'src' and: [ self hasImageName: each value ]) ifTrue: [ ^ anImage removeAttribute: 'src' ] ]
]

{ #category : 'private' }
HTML5ArticleImages >> repair: anElement [
	"When more than one attribute has an address, the last one wins."

	| isImage found |
	(anElement isHTMLNamed: #figure) ifTrue: [ ^ self addImageTo: anElement ].
	isImage := anElement isHTMLNamed: #img.
	isImage ifTrue: [ self removePlaceholderOf: anElement ].
	(isImage and: [
		 (self showsPicture: anElement) and: [ (anElement classAttribute includesSubstring: 'lazy' caseSensitive: false) not ] ])
		ifTrue: [ ^ self ].
	found := OrderedDictionary new.
	self addressesOf: anElement do: [ :name :address | found at: name put: address ].
	found keysAndValuesDo: [ :name :address | anElement attributeAt: name put: address ]
]

{ #category : 'repairing' }
HTML5ArticleImages >> repairIn: anElement [

	(anElement elementsNamedAnyOf: #( img picture figure )) do: [ :each | self repair: each ]
]

{ #category : 'private' }
HTML5ArticleImages >> showsPicture: anImage [

	^ #( 'src' 'srcset' ) anySatisfy: [ :each | (anImage attributeAt: each) isEmptyOrNil not ]
]

{ #category : 'private - noscript' }
HTML5ArticleImages >> singleImageIn: anElement [
	"Answer the image when there is one and nothing else, or nil. An image is not in more than a few elements that have only this one in them."

	| element |
	element := anElement.
	20 timesRepeat: [
			(element isHTMLNamed: #img) ifTrue: [ ^ element ].
			(element children anySatisfy: [ :each | each isWord ]) ifTrue: [ ^ nil ].
			element := element onlyChildElement ifNil: [ ^ nil ] ].
	^ nil
]

{ #category : 'private - noscript' }
HTML5ArticleImages >> takeFromNoscript: aNoscript [

	| previous old copy |
	previous := self elementBefore: aNoscript.
	((self singleImageIn: aNoscript) isNil or: [ previous isNil ]) ifTrue: [ ^ self ].
	old := (self singleImageIn: previous) ifNil: [ ^ self ].
	copy := aNoscript onlyChildElement copyTree.
	self addAddressesOf: old to: (self singleImageIn: copy).
	previous replaceWith: copy
]

{ #category : 'noscript' }
HTML5ArticleImages >> takeFromNoscriptsIn: anElement [
	"Put the image of a noscript in the place of the one before it."

	| noscripts |
	noscripts := anElement elementsNamedAnyOf: #( noscript ).
	noscripts do: [ :each | self parseNoscript: each ].
	(anElement elementsNamedAnyOf: #( img )) do: [ :each | (self hasAddress: each) ifFalse: [ each remove ] ].
	noscripts do: [ :each | self takeFromNoscript: each ]
]
