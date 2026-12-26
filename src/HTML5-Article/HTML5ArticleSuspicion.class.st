"
I judge a form, a list, a table or a `div` inside the article by what is in it. Much text says that it belongs there. Many links, images or inputs for little text say that it does not.

```smalltalk
| links |
links := (HTML5Parser parse: '<div><a href=/>The home page</a> or <a href=/shop>our big shop</a></div>') body firstChild.
(HTML5ArticleSuspicion on: (HTML5ArticleElement copyOf: links) weight: 0) reason. ""'Much of its text is in links.'""
```

`weight` has the points of the class and the id, see `HTML5ArticleNames`. An element with a bad name is left without a look at its content.
"
Class {
	#name : 'HTML5ArticleSuspicion',
	#superclass : 'Object',
	#instVars : [
		'element',
		'weight',
		'measure',
		'isList'
	],
	#category : 'HTML5-Article-Steps',
	#package : 'HTML5-Article',
	#tag : 'Steps'
}

{ #category : 'instance creation' }
HTML5ArticleSuspicion class >> on: anElement weight: aNumber [

	^ self new
		  element: anElement weight: aNumber;
		  yourself
]

{ #category : 'initialization' }
HTML5ArticleSuspicion >> element: anElement weight: aNumber [

	element := anElement.
	weight := aNumber.
	measure := anElement measure
]

{ #category : 'private' }
HTML5ArticleSuspicion >> hasEmbedsOnly [

	^ measure otherEmbeds > 1 or: [ measure otherEmbeds = 1 and: [ measure textLength < 75 ] ]
]

{ #category : 'private' }
HTML5ArticleSuspicion >> hasManyLinks [
	"A good name lets an element have more of them."

	| links |
	links := element linkDensity.
	weight >= 25 ifTrue: [ ^ links > (1 / 2) ].
	^ links > (1 / 5) and: [ self isList not ]
]

{ #category : 'private' }
HTML5ArticleSuspicion >> hasMorePicturesThanText [

	^ measure images > 1 and: [ measure paragraphs * 2 < measure images and: [ self isInFigure not ] ]
]

{ #category : 'testing' }
HTML5ArticleSuspicion >> isInFigure [

	^ element isCloselyInside: #figure
]

{ #category : 'testing' }
HTML5ArticleSuspicion >> isList [
	"Answer whether nine tenths of the text are in lists."

	^ isList ifNil: [
		  isList := (element isHTMLNamed: #ul) or: [ measure textLength > 0 and: [ measure listLength / measure textLength > (9 / 10) ] ] ]
]

{ #category : 'private' }
HTML5ArticleSuspicion >> isListOfPictures [
	"Answer whether this is a list with one image in each item, such as a gallery."

	self isList ifFalse: [ ^ false ].
	measure images = measure items ifFalse: [ ^ false ].
	element childrenDo: [ :each | (each isElement and: [ each hasManyElements ]) ifTrue: [ ^ false ] ].
	^ true
]

{ #category : 'testing' }
HTML5ArticleSuspicion >> isNotice [

	| text |
	text := measure shortText ifNil: [ ^ false ].
	text isEmpty ifTrue: [ ^ false ].
	text := text asLowercase.
	(self wordsForAdvertisement includes: text) ifTrue: [ ^ true ].
	text last = (Character value: 16r2026) ifTrue: [ text := text allButLast ].
	^ self wordsForLoading includes: (text withoutSuffix: '...')
]

{ #category : 'testing' }
HTML5ArticleSuspicion >> isPartOfData [
	"A table of data and the text of a program stay as they are."

	^ element isDataTable or: [ element isInDataTable or: [ measure dataTables > 0 or: [ element isCloselyInside: #code ] ] ]
]

{ #category : 'private' }
HTML5ArticleSuspicion >> isShortWithLinks [

	measure textLength < 25 ifFalse: [ ^ false ].
	measure linkLength > 0 ifFalse: [ ^ false ].
	(measure images between: 1 and: 2) ifTrue: [ ^ false ].
	measure headingLength / measure textLength < (9 / 10) ifFalse: [ ^ false ].
	^ (self isList or: [ self isInFigure ]) not
]

{ #category : 'accessing' }
HTML5ArticleSuspicion >> reason [
	"Answer why the element does not belong to the article, or nil when it does."

	| reason |
	self isPartOfData ifTrue: [ ^ nil ].
	weight < 0 ifTrue: [ ^ 'Its class or its id is that of something beside an article.' ].
	measure plainCommas >= 10 ifTrue: [ ^ nil ].
	measure videos > 0 ifTrue: [ ^ nil ].
	self isNotice ifTrue: [ ^ 'It only says that something is loading, or that it is an advertisement.' ].
	reason := self reasonOfCounts ifNil: [ ^ nil ].
	^ self isListOfPictures
		  ifTrue: [ nil ]
		  ifFalse: [ reason ]
]

{ #category : 'private' }
HTML5ArticleSuspicion >> reasonOfCounts [

	self hasMorePicturesThanText ifTrue: [ ^ 'It has more images than paragraphs.' ].
	(self isList not and: [ measure items - 100 > measure paragraphs ]) ifTrue: [ ^ 'It has many items for its paragraphs.' ].
	measure inputs > (measure paragraphs // 3) ifTrue: [ ^ 'It has inputs, and little text.' ].
	self isShortWithLinks ifTrue: [ ^ 'It is very short and has a link.' ].
	self hasManyLinks ifTrue: [ ^ 'Much of its text is in links.' ].
	self hasEmbedsOnly ifTrue: [ ^ 'It has something embedded, and little text.' ].
	(measure images = 0 and: [ measure textualLength = 0 ]) ifTrue: [ ^ 'It has no paragraph, no list and no image.' ].
	^ nil
]

{ #category : 'private' }
HTML5ArticleSuspicion >> wordsForAdvertisement [

	^ #( 'ad' 'advertising' 'advertisement' 'pub' 'publicité' 'werb' 'werbung' '广告' 'реклама' 'anuncio' )
]

{ #category : 'private' }
HTML5ArticleSuspicion >> wordsForLoading [

	^ #( 'loading' '正在加载' 'загрузка' 'chargement' 'cargando' )
]
