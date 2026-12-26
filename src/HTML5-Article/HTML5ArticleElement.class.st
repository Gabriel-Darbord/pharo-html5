"
I am an element in the copy of a page that the search of an article works on. The search removes, moves and renames me, and the page of the program stays as it is. I know the element of the page that I was copied from.

```smalltalk
| page copy |
page := HTML5Parser parse: '<div><p>One, <a href=/2>two</a></p><!-- no --></div>'.
copy := HTML5ArticleElement copyOf: page body.
copy firstChild firstChild measure textLength. ""8""
copy firstChild linkDensity. ""(3/8)""
copy firstChild firstChild remove.
copy html. ""'<body><div></div></body>'""
page body text. ""'One, two'""
```

My `measure` is kept until something changes in me. Then I forget it, and my ancestors forget theirs.
"
Class {
	#name : 'HTML5ArticleElement',
	#superclass : 'HTML5Element',
	#instVars : [
		'original',
		'kind',
		'measure',
		'score',
		'isDataTable',
		'isInDataTable',
		'isVideo'
	],
	#category : 'HTML5-Article-Tree',
	#package : 'HTML5-Article',
	#tag : 'Tree'
}

{ #category : 'private' }
HTML5ArticleElement class >> copyAlone: anElement [

	| attributes |
	anElement attributesDo: [ :each |
			attributes ifNil: [ attributes := HTML5Attributes new ].
			attributes put: each ].
	^ self new
		  name: anElement name namespace: anElement namespace attributes: attributes;
		  original: anElement;
		  yourself
]

{ #category : 'private' }
HTML5ArticleElement class >> copyChildrenOf: aNode to: aCopy waiting: anOrderedCollection [

	aNode childrenDo: [ :each |
			each isText ifTrue: [ aCopy link: (HTML5ArticleText with: each data) before: nil ].
			(each isElement and: [ each isTemplate not ]) ifTrue: [
					| copy |
					copy := self copyAlone: each.
					aCopy link: copy before: nil.
					anOrderedCollection addLast: each -> copy ] ]
]

{ #category : 'instance creation' }
HTML5ArticleElement class >> copyOf: anElement [
	"Answer a copy of the element and of what is in it, without comments, templates and shadow trees."

	| copy waiting |
	copy := self copyAlone: anElement.
	waiting := OrderedCollection with: anElement -> copy.
	[ waiting isEmpty ] whileFalse: [
		waiting removeLast in: [ :pair | self copyChildrenOf: pair key to: pair value waiting: waiting ] ].
	^ copy
]

{ #category : 'instance creation' }
HTML5ArticleElement class >> named: aString [
	"Answer a new element, which is not one of the page."

	^ self new
		  name: (HTML5NameTable default nameFor: aString) namespace: #html attributes: nil;
		  yourself
]

{ #category : 'private' }
HTML5ArticleElement >> addTo: aMeasure [

	aMeasure addElement: self
]

{ #category : 'accessing' }
HTML5ArticleElement >> attributesByName [
	"Answer my attributes by their names, in their order. To change many of them there and to give them back is faster than to change each one here."

	| all |
	all := OrderedDictionary new.
	self attributesDo: [ :each | all at: each name put: each ].
	^ all
]

{ #category : 'accessing' }
HTML5ArticleElement >> attributesByName: aDictionary [

	attributes := HTML5Attributes new.
	aDictionary valuesDo: [ :each | attributes add: each ]
]

{ #category : 'changing' }
HTML5ArticleElement >> beDataTable [

	isDataTable := true.
	parent ifNotNil: [ parent forgetMeasure ]
]

{ #category : 'changing' }
HTML5ArticleElement >> beVideo [

	isVideo := true.
	parent ifNotNil: [ parent forgetMeasure ]
]

{ #category : 'accessing' }
HTML5ArticleElement >> classAttribute [
	"Answer my class attribute, or an empty string. Drawings and formulas have none here."

	^ (self isHTML ifTrue: [ self attributeAt: 'class' ]) ifNil: [ '' ]
]

{ #category : 'measuring' }
HTML5ArticleElement >> countAsTableIn: aMeasure [

	(self isHTMLNamed: #caption) ifTrue: [ firstChild ifNotNil: [ aMeasure countTableHead ] ].
	(self isHTMLNamed: #table) ifFalse: [ ^ self ].
	aMeasure countTable.
	isDataTable ifTrue: [ aMeasure countDataTable ]
]

{ #category : 'private' }
HTML5ArticleElement >> elementFrom: aNode inside: anElement [

	| node |
	node := aNode.
	[ node isNil or: [ node isElement ] ] whileFalse: [ node := node nextNodeInside: anElement ].
	^ node
]

{ #category : 'finding' }
HTML5ArticleElement >> elementsNamedAnyOf: anArray [
	"Answer the elements of HTML in me with one of these names."

	^ self elementsSelect: [ :each | each isHTML and: [ anArray includes: each name ] ]
]

{ #category : 'private' }
HTML5ArticleElement >> forgetMeasure [
	"An element without a measure is only in elements without one, so the way up ends at the first of them."

	| node |
	node := self.
	[ node isNotNil and: [ node isMeasured ] ] whileTrue: [
			node forgetMyMeasure.
			node := node parent ]
]

{ #category : 'private' }
HTML5ArticleElement >> forgetMyMeasure [

	measure := nil
]

{ #category : 'testing' }
HTML5ArticleElement >> hasManyElements [
	"Answer whether I have more than one element as a child."

	| hasOne |
	hasOne := false.
	self childrenDo: [ :each |
			each isElement ifTrue: [
					hasOne ifTrue: [ ^ true ].
					hasOne := true ] ].
	^ false
]

{ #category : 'accessing' }
HTML5ArticleElement >> idName [

	^ self id ifNil: [ '' ]
]

{ #category : 'initialization' }
HTML5ArticleElement >> initialize [

	super initialize.
	isDataTable := isInDataTable := isVideo := false
]

{ #category : 'testing' }
HTML5ArticleElement >> isCloselyInside: aSymbol [
	"Answer whether one of the first four elements around me has this name."

	| node |
	node := parent.
	4 timesRepeat: [
			node ifNil: [ ^ false ].
			(node isHTMLNamed: aSymbol) ifTrue: [ ^ true ].
			node := node parent ].
	^ false
]

{ #category : 'testing' }
HTML5ArticleElement >> isDataTable [

	^ isDataTable
]

{ #category : 'testing' }
HTML5ArticleElement >> isInDataTable [
	"Answer whether a table around me is one of data."

	^ isInDataTable
]

{ #category : 'accessing' }
HTML5ArticleElement >> isInDataTable: aBoolean [

	isInDataTable := aBoolean
]

{ #category : 'private' }
HTML5ArticleElement >> isMeasured [

	^ measure isNotNil
]

{ #category : 'testing' }
HTML5ArticleElement >> isPhrasing [
	"Answer whether I can stand in a line of text."

	^ kind isPhrasing or: [ kind isPhrasingByContent and: [ self measure isPhrasing ] ]
]

{ #category : 'testing' }
HTML5ArticleElement >> isSpace [
	"Answer whether I am nothing but room between two things."

	^ self isHTMLNamed: #br
]

{ #category : 'testing' }
HTML5ArticleElement >> isVideo [
	"Answer whether I show a video from a place that the program allows."

	^ isVideo
]

{ #category : 'testing' }
HTML5ArticleElement >> isWithoutContent [
	"Answer whether there is no text in me, and nothing else than breaks and lines."

	| elements |
	self measure isBlank ifFalse: [ ^ false ].
	elements := 0.
	self childrenDo: [ :each | each isElement ifTrue: [ elements := elements + 1 ] ].
	^ elements = 0 or: [ elements = self measure breaks ]
]

{ #category : 'testing' }
HTML5ArticleElement >> isWord [

	^ false
]

{ #category : 'accessing' }
HTML5ArticleElement >> kind [

	^ kind
]

{ #category : 'accessing' }
HTML5ArticleElement >> lineOfText [
	"Answer all the text in me, on one line."

	^ HTML5ArticleText oneLine: self text
]

{ #category : 'private' }
HTML5ArticleElement >> link: aNode before: aChild [

	super link: aNode before: aChild.
	self forgetMeasure
]

{ #category : 'measuring' }
HTML5ArticleElement >> linkDensity [
	"Answer how much of my text is in links, from 0 to 1."

	| all |
	all := self measure.
	^ all textLength = 0
		  ifTrue: [ 0 ]
		  ifFalse: [ all linkLength / all textLength ]
]

{ #category : 'measuring' }
HTML5ArticleElement >> linkWeight [
	"Answer how much the text in me counts when I am a link. A link to a place of the same page says less against the text around it."

	| address |
	address := self attributeAt: 'href'.
	^ (address isNotNil and: [ address size > 1 and: [ address first == $# ] ])
		  ifTrue: [ 3 / 10 ]
		  ifFalse: [ 1 ]
]

{ #category : 'measuring' }
HTML5ArticleElement >> measure [
	"Answer what is in me, counted. It is counted once, until something in me changes."

	measure ifNil: [ self measureWithoutRecursion ].
	^ measure
]

{ #category : 'private' }
HTML5ArticleElement >> measureMyChildren [

	| sum |
	sum := HTML5ArticleMeasure new.
	self childrenDo: [ :each | each addTo: sum ].
	measure := sum
]

{ #category : 'private' }
HTML5ArticleElement >> measureWithoutRecursion [
	"In the collection, an element is before those in it. From the end to the start, each one finds the measures of its children ready."

	| elements index |
	elements := OrderedCollection with: self.
	index := 1.
	[ index <= elements size ] whileTrue: [
			(elements at: index) childrenDo: [ :each | (each isElement and: [ each isMeasured not ]) ifTrue: [ elements addLast: each ] ].
			index := index + 1 ].
	elements reverseDo: [ :each | each measureMyChildren ]
]

{ #category : 'initialization' }
HTML5ArticleElement >> name: aString namespace: aSymbol attributes: anHTML5Attributes [

	super name: aString namespace: aSymbol attributes: anHTML5Attributes.
	kind := HTML5ArticleKind named: (aSymbol == #html ifTrue: [ aString ])
]

{ #category : 'testing' }
HTML5ArticleElement >> namesFilm [
	"Answer whether I am the `param` with the address of what an old object shows."

	| parameter |
	(self isHTMLNamed: #param) ifFalse: [ ^ false ].
	parameter := self attributeAt: 'name'.
	^ parameter isNotNil and: [ #( 'movie' 'src' ) includes: (HTML5Characters lowercase: parameter trimBoth) ]
]

{ #category : 'enumerating' }
HTML5ArticleElement >> nextElementAfterMyTreeInside: aNode [
	"Answer the element after me and after all that is in me, or nil."

	^ self elementFrom: (self nextNodeAfterMyTreeInside: aNode) inside: aNode
]

{ #category : 'enumerating' }
HTML5ArticleElement >> nextElementInside: aNode [
	"Answer the element after me in the order of the document, or nil."

	^ self elementFrom: (self nextNodeInside: aNode) inside: aNode
]

{ #category : 'accessing' }
HTML5ArticleElement >> onlyChildElement [
	"Answer the element that is my only one, or nil. There can be text beside it."

	| only |
	self childrenDo: [ :each |
			each isElement ifTrue: [
					only ifNotNil: [ ^ nil ].
					only := each ] ].
	^ only
]

{ #category : 'accessing' }
HTML5ArticleElement >> onlyChildNamed: aSymbol [
	"Answer my only child when it is an element with this name, or nil. White space beside it does not count."

	| only |
	self childrenDo: [ :each |
			(each isWord or: [ each isElement and: [ only isNotNil ] ]) ifTrue: [ ^ nil ].
			each isElement ifTrue: [ only := each ] ].
	^ only ifNotNil: [ (only isHTMLNamed: aSymbol) ifTrue: [ only ] ]
]

{ #category : 'accessing' }
HTML5ArticleElement >> original [
	"Answer the element of the page that I am a copy of, or nil when a step made me."

	^ original
]

{ #category : 'accessing' }
HTML5ArticleElement >> original: anElement [

	original := anElement
]

{ #category : 'changing' }
HTML5ArticleElement >> removeAttributes [

	attributes := nil
]

{ #category : 'changing' }
HTML5ArticleElement >> rename: aString [
	"I keep my attributes and my children."

	name := HTML5NameTable default nameFor: aString.
	kind := HTML5ArticleKind named: name.
	parent ifNotNil: [ parent forgetMeasure ]
]

{ #category : 'changing' }
HTML5ArticleElement >> replaceWith: aNode [
	"The node can be one that is in me."

	parent moveNode: aNode before: self.
	self remove
]

{ #category : 'accessing' }
HTML5ArticleElement >> score [
	"Answer the points of the element as a candidate, or nil when it is none."

	^ score
]

{ #category : 'accessing' }
HTML5ArticleElement >> score: aNumber [

	score := aNumber
]

{ #category : 'changing' }
HTML5ArticleElement >> takeAttributesOf: aCollection [
	"The collection has the elements around me, from the nearest one on. For a name that more than one of us has, the last one wins."

	| all |
	aCollection isEmpty ifTrue: [ ^ self ].
	all := self attributesByName.
	aCollection do: [ :element | element attributesDo: [ :each | all at: each name put: each ] ].
	self attributesByName: all
]

{ #category : 'private' }
HTML5ArticleElement >> unlink: aChild [

	super unlink: aChild.
	self forgetMeasure
]
