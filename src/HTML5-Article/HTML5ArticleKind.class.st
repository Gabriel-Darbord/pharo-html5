"
I say what the name of an element means for the search of an article: whether it is a block, whether its text gets a score, and so on. All elements with the same name share one of me, and those with a name that no rule mentions share another.

```smalltalk
(HTML5ArticleKind named: #p) isScored. ""true""
(HTML5ArticleKind named: #div) baseScore. ""5""
(HTML5ArticleKind named: #h2) baseScore. ""-5""
(HTML5ArticleKind named: 'my-element') isBlock. ""false""
```

The lists on my class side are those of Readability.
"
Class {
	#name : 'HTML5ArticleKind',
	#superclass : 'Object',
	#instVars : [
		'isPhrasing',
		'isPhrasingByContent',
		'isBlock',
		'isTextual',
		'isHeading',
		'isList',
		'isLink',
		'isEmbed',
		'isScored',
		'isLeftWhenEmpty',
		'staysInArticle',
		'isTableHead',
		'baseScore',
		'counter'
	],
	#classInstVars : [
		'kinds',
		'other'
	],
	#category : 'HTML5-Article-Tree',
	#package : 'HTML5-Article',
	#tag : 'Tree'
}

{ #category : 'private' }
HTML5ArticleKind class >> blockNames [
	"A div with one of these in it is not a paragraph."

	^ #( blockquote dl div img ol p pre table ul )
]

{ #category : 'private' }
HTML5ArticleKind class >> countingRules [
	"The message says to a measure that one more element of this kind is in it."

	^ {
		  (#( p ) -> [ :kind | kind counter: #countParagraph ]).
		  (#( img ) -> [ :kind | kind counter: #countImage ]).
		  (#( picture ) -> [ :kind | kind counter: #countPicture ]).
		  (#( li ) -> [ :kind | kind counter: #countItem ]).
		  (#( input ) -> [ :kind | kind counter: #countInput ]).
		  (#( br hr ) -> [ :kind | kind counter: #countBreak ]) }
]

{ #category : 'accessing' }
HTML5ArticleKind class >> kinds [

	^ kinds ifNil: [ kinds := self makeKinds ]
]

{ #category : 'private' }
HTML5ArticleKind class >> makeKinds [

	| table |
	table := Dictionary new.
	self rules do: [ :rule | rule key do: [ :each | rule value value: (table at: each ifAbsentPut: [ self new ]) ] ].
	^ table
]

{ #category : 'accessing' }
HTML5ArticleKind class >> named: aString [

	^ self kinds at: aString ifAbsent: [ other ifNil: [ other := self new ] ]
]

{ #category : 'private' }
HTML5ArticleKind class >> phrasingNames [
	"The elements that stand in a line of text. The standard has more: canvas, iframe, svg and video are not here, because the search would leave a paragraph with only one of them."

	^ #( abbr audio b bdo br button cite code data datalist dfn em embed i img input kbd label mark math meter noscript object output
	     progress q ruby samp script select small span strong sub sup textarea time var wbr )
]

{ #category : 'class initialization' }
HTML5ArticleKind class >> reset [
	"The baseline sends this after a load, because the lists may have changed."

	kinds := other := nil
]

{ #category : 'private' }
HTML5ArticleKind class >> rules [
	"Answer the names that have something in common, each time with a block that says what."

	^ {
		  (self phrasingNames -> [ :kind | kind bePhrasing ]).
		  (#( a del ins ) -> [ :kind | kind bePhrasingByContent ]).
		  (self blockNames -> [ :kind | kind beBlock ]).
		  (#( span li td ) -> [ :kind | kind beTextual ]).
		  (#( h1 h2 h3 h4 h5 h6 ) -> [ :kind | kind beHeading ]).
		  (#( ul ol ) -> [ :kind | kind beList ]).
		  (#( a ) -> [ :kind | kind beLink ]).
		  (#( object embed iframe ) -> [ :kind | kind beEmbed ]).
		  (#( col colgroup tfoot thead th ) -> [ :kind | kind beTableHead ]).
		  (#( section h2 h3 h4 h5 h6 p td pre ) -> [ :kind | kind beScored ]).
		  (#( div section header h1 h2 h3 h4 h5 h6 ) -> [ :kind | kind beLeftWhenEmpty ]).
		  (#( div article section p ol ul ) -> [ :kind | kind stayInArticle ]).
		  (#( div ) -> [ :kind | kind baseScore: 5 ]).
		  (#( pre td blockquote ) -> [ :kind | kind baseScore: 3 ]).
		  (#( address ol ul dl dd dt li form ) -> [ :kind | kind baseScore: -3 ]).
		  (#( h1 h2 h3 h4 h5 h6 th ) -> [ :kind | kind baseScore: -5 ]) } , self countingRules
]

{ #category : 'accessing' }
HTML5ArticleKind >> baseScore [
	"Answer the score that an element of this name starts with."

	^ baseScore
]

{ #category : 'initialization' }
HTML5ArticleKind >> baseScore: aNumber [

	baseScore := aNumber
]

{ #category : 'initialization' }
HTML5ArticleKind >> beBlock [

	isBlock := isTextual := true
]

{ #category : 'initialization' }
HTML5ArticleKind >> beEmbed [

	isEmbed := true
]

{ #category : 'initialization' }
HTML5ArticleKind >> beHeading [

	isHeading := true
]

{ #category : 'initialization' }
HTML5ArticleKind >> beLeftWhenEmpty [

	isLeftWhenEmpty := true
]

{ #category : 'initialization' }
HTML5ArticleKind >> beLink [

	isLink := true
]

{ #category : 'initialization' }
HTML5ArticleKind >> beList [

	isList := true
]

{ #category : 'initialization' }
HTML5ArticleKind >> bePhrasing [

	isPhrasing := true
]

{ #category : 'initialization' }
HTML5ArticleKind >> bePhrasingByContent [

	isPhrasingByContent := true
]

{ #category : 'initialization' }
HTML5ArticleKind >> beScored [

	isScored := true
]

{ #category : 'initialization' }
HTML5ArticleKind >> beTableHead [

	isTableHead := true
]

{ #category : 'initialization' }
HTML5ArticleKind >> beTextual [

	isTextual := true
]

{ #category : 'accessing' }
HTML5ArticleKind >> countIn: aMeasure [

	counter ifNotNil: [ aMeasure perform: counter ]
]

{ #category : 'initialization' }
HTML5ArticleKind >> counter: aSelector [

	counter := aSelector
]

{ #category : 'initialization' }
HTML5ArticleKind >> initialize [

	super initialize.
	isPhrasing := isPhrasingByContent := isBlock := isTextual := isHeading := isList := isLink := false.
	isEmbed := isScored := isLeftWhenEmpty := staysInArticle := isTableHead := false.
	baseScore := 0
]

{ #category : 'testing' }
HTML5ArticleKind >> isBlock [

	^ isBlock
]

{ #category : 'testing' }
HTML5ArticleKind >> isEmbed [

	^ isEmbed
]

{ #category : 'testing' }
HTML5ArticleKind >> isHeading [

	^ isHeading
]

{ #category : 'testing' }
HTML5ArticleKind >> isLeftWhenEmpty [

	^ isLeftWhenEmpty
]

{ #category : 'testing' }
HTML5ArticleKind >> isLink [

	^ isLink
]

{ #category : 'testing' }
HTML5ArticleKind >> isList [

	^ isList
]

{ #category : 'testing' }
HTML5ArticleKind >> isPhrasing [
	"Answer whether the element is a part of a line of text, whatever is in it."

	^ isPhrasing
]

{ #category : 'testing' }
HTML5ArticleKind >> isPhrasingByContent [
	"Answer whether the element is a part of a line of text when all that is in it is."

	^ isPhrasingByContent
]

{ #category : 'testing' }
HTML5ArticleKind >> isScored [
	"Answer whether the text of the element gives a score to the elements around it."

	^ isScored
]

{ #category : 'testing' }
HTML5ArticleKind >> isTableHead [
	"Answer whether a table with such an element is one of data, not of layout."

	^ isTableHead
]

{ #category : 'testing' }
HTML5ArticleKind >> isTextual [
	"Answer whether this is an element that usually has text in it."

	^ isTextual
]

{ #category : 'initialization' }
HTML5ArticleKind >> stayInArticle [

	staysInArticle := true
]

{ #category : 'testing' }
HTML5ArticleKind >> staysInArticle [
	"Answer whether the element keeps its name as a main part of the article. A cell of a table, for example, becomes a div."

	^ staysInArticle
]
