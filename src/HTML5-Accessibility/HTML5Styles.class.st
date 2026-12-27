"
I know the styles of the elements of a page, as far as they decide what a person sees and what a screen reader says. I read the `style` elements and the `style` attributes, and I know the style sheet that a browser starts with.

```smalltalk
| page styles |
page := HTML5Parser parse: '<style>.x { display: none }</style><p class=x>One</p><p>Two</p>'.
styles := HTML5Styles on: page.
styles isRendered: (page firstElementNamed: 'p'). ""false""
styles isRendered: (page elementsNamed: 'p') last. ""true""
```

I load nothing. A sheet that a `link` element or an `@import` names is among my `unreadSheets`, unless somebody gives me its text with `at:putSheet:`.

I do no layout, so I do not know sizes and places. `isVisible:` knows the usual ways to hide a text from the eyes only: a place far outside of the page, a clip to nothing, no opacity.
"
Class {
	#name : 'HTML5Styles',
	#superclass : 'Object',
	#instVars : [
		'screen',
		'buckets',
		'flat',
		'winners',
		'given',
		'searches',
		'roots',
		'unread',
		'orientationRules',
		'isAllRead',
		'ignoresUnread'
	],
	#classInstVars : [
		'browserRules'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'accessing' }
HTML5Styles class >> browserRules [

	^ browserRules ifNil: [ browserRules := HTML5StyleReader new readSheet: self browserSheet ]
]

{ #category : 'accessing' }
HTML5Styles class >> browserSheet [
	"What the chapter Rendering of the HTML standard says, as far as a check asks for it: https://html.spec.whatwg.org/multipage/rendering.html An area element is not here: it has no box, but a person can use it."

	^ 'base, basefont, datalist, head, link, meta, noembed, noframes, noscript, param, rp, script, style, template, title, audio > *, video > *,
	   iframe > *, [hidden]:not([hidden=until-found i], svg, math, svg *:not(foreignObject *), math *), dialog:not([open]), [popover]:not(dialog[open]), audio:not([controls]) { display: none }
	   input[type=hidden i] { display: none !important }
	   [hidden=until-found i] { content-visibility: hidden }
	   clipPath, defs, desc, filter, linearGradient, marker, mask, metadata, pattern, radialGradient, symbol { display: none }
	   html, body, address, blockquote, center, dialog, div, figure, figcaption, footer, form, header, hr, legend, listing, main, p, plaintext,
	   pre, search, xmp, article, aside, h1, h2, h3, h4, h5, h6, hgroup, nav, section, dir, dd, dl, dt, menu, ol, ul, details, fieldset,
	   optgroup, option { display: block }
	   summary, li { display: list-item }
	   input, select, button, textarea, marquee, meter, progress { display: inline-block }
	   slot { display: contents }
	   ruby { display: ruby }
	   rt { display: ruby-text }
	   table { display: table }
	   caption { display: table-caption }
	   colgroup { display: table-column-group }
	   col { display: table-column }
	   thead { display: table-header-group }
	   tbody { display: table-row-group }
	   tfoot { display: table-footer-group }
	   tr { display: table-row }
	   td, th { display: table-cell }
	   h1 { font-size: 2em }
	   h2 { font-size: 1.5em }
	   h3 { font-size: 1.17em }
	   h5 { font-size: 0.83em }
	   h6 { font-size: 0.67em }
	   big { font-size: larger }
	   small, sub, sup { font-size: smaller }
	   rt { font-size: 50% }
	   button, input, select, textarea { font-size: 13.333px; letter-spacing: normal; word-spacing: normal }'
]

{ #category : 'instance creation' }
HTML5Styles class >> on: aNode [
	"The node is a document, a fragment or an element."

	^ self onTree: (HTML5FlatTree on: aNode)
]

{ #category : 'instance creation' }
HTML5Styles class >> onTree: aFlatTree [

	^ self new
		  flat: aFlatTree;
		  yourself
]

{ #category : 'class initialization' }
HTML5Styles class >> reset [
	"After a change of browserSheet."

	browserRules := nil
]

{ #category : 'private - cascade' }
HTML5Styles >> add: aDeclaration at: aKey rank: anArray to: aDictionary [
	"With the same rank, the last declaration of the rule wins."

	| pair |
	pair := aDictionary at: aKey ifAbsent: [ nil ].
	(pair isNotNil and: [ self is: anArray below: pair key ]) ifFalse: [ aDictionary at: aKey put: anArray -> aDeclaration ]
]

{ #category : 'private - rules' }
HTML5Styles >> addRule: aRule strength: anInteger to: aDictionary [

	aRule isOrientationRule ifTrue: [ orientationRules add: aRule ].
	(screen holdsAll: aRule conditions) ifFalse: [ ^ self ].
	(aDictionary at: aRule key ifAbsentPut: [ OrderedCollection new ]) add: anInteger -> aRule
]

{ #category : 'accessing' }
HTML5Styles >> allUnreadSheets [
	"Answer also the addresses of those that count only after a person turns the screen, when the page has styles for that."

	self hasOrientationRules ifFalse: [ ^ self unreadSheets ].
	^ (self unreadSheets , (self unreadSheetsOn: screen turned)) copyWithoutDuplicates asArray
]

{ #category : 'initialization' }
HTML5Styles >> at: anAddress putSheet: aString [
	"Give me the text of a sheet that the page names, with the address as the page writes it."

	given at: anAddress put: aString.
	self forget
]

{ #category : 'private' }
HTML5Styles >> attributeNamedIn: tokens from: anInteger of: anElement [

	| place |
	place := anInteger.
	[ (tokens at: place) type == #whitespace ] whileTrue: [ place := place + 1 ].
	^ (tokens at: place) isIdentifier
		  ifTrue: [ anElement attributeAt: (HTML5Characters lowercase: (tokens at: place) value) ifAbsent: [ '' ] ]
		  ifFalse: [ '' ]
]

{ #category : 'private - rules' }
HTML5Styles >> authorRulesOf: aRoot [

	| reader rules |
	reader := HTML5StyleReader new
		          sheets: given;
		          yourself.
	rules := #(  ).
	(aRoot isElement
		 ifTrue: [ { aRoot } ]
		 ifFalse: [ #(  ) ]) , (aRoot elementsSelect: [ :each | true ]) do: [ :each |
		(self sheetOf: each) ifNotNil: [ :text | rules := reader readSheet: text media: (self mediaOf: each) ] ].
	reader
		numberLayersOn: screen;
		unreadDo: [ :address :queries | unread add: address -> queries ].
	^ rules
]

{ #category : 'private - cascade' }
HTML5Styles >> cascadeFor: anElement [

	| search all |
	search := self searchFor: anElement.
	all := Dictionary new.
	self rulesFor: anElement do: [ :strength :rule |
			(rule selector matches: anElement in: search) ifTrue: [
					rule declarations do: [ :each |
							self
								add: each
								at: (rule pseudoElement ifNil: [ '' ]) , each property
								rank: (self rankOf: each in: rule strength: strength)
								to: all ] ] ].
	(self drawingDeclarationsOf: anElement) do: [ :each |
			self
				add: each
				at: each property
				rank: #( 1 0 0 0 )
				to: all ].
	(self inlineDeclarationsOf: anElement) withIndexDo: [ :each :index |
			self
				add: each
				at: each property
				rank: {
						(each isImportant
							 ifTrue: [ 5 ]
							 ifFalse: [ 2 ]).
						0.
						0.
						index }
				to: all ].
	^ all
]

{ #category : 'accessing' }
HTML5Styles >> contentOf: anElement pseudo: aName [
	"Answer the text before or after the element that a sheet adds, or nil. The name is before, after or marker. A text for screen readers can follow after a slash."

	| found |
	found := self winnersFor: anElement.
	(#( 'display' 'visibility' ) anySatisfy: [ :each |
			 (found at: aName , each ifAbsent: [ nil ]) in: [ :pair |
				 pair isNotNil and: [ #( 'none' 'hidden' ) includes: (self wordIn: pair value for: anElement) ] ] ]) ifTrue: [ ^ nil ].
	^ found at: aName , 'content' ifPresent: [ :pair | self textOfContent: pair value value for: anElement ]
]

{ #category : 'accessing' }
HTML5Styles >> declarationOf: aProperty for: anElement [
	"Answer the declaration that wins, or nil."

	^ (self winnersFor: anElement) at: aProperty ifPresent: [ :pair | pair value ] ifAbsent: [ nil ]
]

{ #category : 'private' }
HTML5Styles >> degrees: aNumber around: threeNumbers [
	"Only a turn around the line to the eye keeps the element flat on the screen."

	| depth |
	threeNumbers size = 3 ifFalse: [ ^ nil ].
	depth := threeNumbers third.
	((threeNumbers first: 2) allSatisfy: [ :each | each = 0 ]) ifFalse: [ ^ 0 ].
	^ aNumber ifNotNil: [ aNumber * depth sign ]
]

{ #category : 'accessing' }
HTML5Styles >> degreesOf: anElement [
	"Answer by how much the properties transform and rotate turn the element, clockwise. Answer nil when I cannot read them."

	| degrees |
	degrees := 0.
	((self valueOf: 'transform' for: anElement) ifNil: [ '' ]) asLowercase splitOn: $) do: [ :each |
			(each includes: $() ifTrue: [
					(self degreesOfFunction: (each copyUpTo: $() trimBoth with: each , ')')
						ifNil: [ ^ nil ]
						ifNotNil: [ :turn | degrees := degrees + turn ] ] ].
	^ (self degreesOfRotate: ((self valueOf: 'rotate' for: anElement) ifNil: [ 'none' ])) ifNotNil: [ :turn | degrees + turn ]
]

{ #category : 'private' }
HTML5Styles >> degreesOfFunction: aName with: aString [
	"The other functions of transform move the element, or change its size."

	| numbers angle |
	(#( 'rotate' 'rotatez' 'rotate3d' 'matrix' 'matrix3d' ) includes: aName) ifFalse: [ ^ 0 ].
	numbers := self numbersIn: aString.
	(aName beginsWith: 'matrix') ifTrue: [
			^ numbers size < 6
				  ifTrue: [ nil ]
				  ifFalse: [ (numbers second arcTan: numbers first) radiansToDegrees ] ].
	angle := (HTML5StyleLength on: (((aString copyAfter: $() copyUpTo: $)) splitOn: $,) last) ifNil: [ ^ nil ].
	aName = 'rotate3d' ifFalse: [ ^ angle degrees ].
	numbers size = 4 ifFalse: [ ^ nil ].
	^ self degrees: angle degrees around: (numbers first: 3)
]

{ #category : 'private' }
HTML5Styles >> degreesOfRotate: aString [
	"It is one angle, and before it there can be the line to turn around, as a letter or as three numbers."

	| words angle |
	words := aString asLowercase substrings.
	(words isEmpty or: [ words first = 'none' ]) ifTrue: [ ^ 0 ].
	angle := ((HTML5StyleLength on: words last) ifNil: [ ^ nil ]) degrees.
	words size = 1 ifTrue: [ ^ angle ].
	words size = 2 ifTrue: [
			^ words first = 'z'
				  ifTrue: [ angle ]
				  ifFalse: [ 0 ] ].
	^ self degrees: angle around: (self numbersIn: ('({1})' format: { (' ' join: words allButLast) }))
]

{ #category : 'accessing' }
HTML5Styles >> displayOf: anElement [
	"Answer the words of the property display."

	^ (self valueOf: 'display' for: anElement) ifNil: [ 'inline' ] ifNotNil: [ :word |
			  word = 'inherit'
				  ifTrue: [ (flat parentOf: anElement) ifNil: [ 'inline' ] ifNotNil: [ :parent | self displayOf: parent ] ]
				  ifFalse: [ word ] ]
]

{ #category : 'private - cascade' }
HTML5Styles >> drawingDeclarationsOf: anElement [
	"In SVG some properties are attributes too. They are weaker than all rules of the page."

	| found |
	anElement isSVG ifFalse: [ ^ #(  ) ].
	found := OrderedCollection new.
	#( 'display' 'visibility' 'opacity' 'clip-path' 'font-size' 'font-family' 'letter-spacing' 'word-spacing' ) do: [ :each |
			(anElement attributeAt: each) ifNotNil: [ :text |
					| declaration |
					declaration := HTML5StyleDeclaration new
						               property: each value: text trimBoth isImportant: false;
						               yourself.
					declaration isRight ifTrue: [ found add: declaration ] ] ].
	^ found
]

{ #category : 'private' }
HTML5Styles >> elementNeededFor: aString of: anElement [
	"The string is the size of the font. A size such as 2em needs that of the parent, and 2rem that of the root. Answer nil when it needs no other."

	| length parent |
	(aString = 'initial' or: [ HTML5StyleLength fontSizes includesKey: aString ]) ifTrue: [ ^ nil ].
	parent := flat parentOf: anElement.
	parent ifNil: [ ^ nil ].
	length := HTML5StyleLength on: aString.
	length ifNil: [ ^ parent ].
	length unit = 'rem' ifTrue: [ ^ self topOf: anElement ].
	^ (#( 'em' '%' ) includes: length unit) ifTrue: [ parent ]
]

{ #category : 'accessing' }
HTML5Styles >> flat [

	^ flat
]

{ #category : 'initialization' }
HTML5Styles >> flat: aFlatTree [

	flat := aFlatTree
]

{ #category : 'accessing' }
HTML5Styles >> fontFamilyOf: aNode [
	"Answer the names of the fonts in lowercase, or an empty text."

	^ flat
		  inherited: #fontFamily
		  of: aNode
		  default: ''
		  do: [ :each |
			  each isElement ifTrue: [ (self valueOf: 'font-family' for: each) ifNotNil: [ :value | value = 'inherit' ifFalse: [ value ] ] ] ]
]

{ #category : 'accessing' }
HTML5Styles >> fontSizeOf: anElement [
	"Answer pixels, or nil when I do not know them. A page can be very deep, so I go down in a loop."

	| path size |
	path := OrderedCollection with: anElement.
	flat ancestorsOf: anElement do: [ :each | path addFirst: each ].
	size := 16.
	path do: [ :each | size := flat memoAt: #fontSize for: each ifAbsentPut: [ self fontSizeOf: each in: size root: path first ] ].
	^ size
]

{ #category : 'private' }
HTML5Styles >> fontSizeOf: anElement in: aNumber root: aRoot [
	"The number is the size of the parent."

	| value length |
	value := self wordOf: 'font-size' for: anElement.
	(value isNil or: [ #( 'inherit' 'unset' 'revert' 'revert-layer' ) includes: value ]) ifTrue: [ ^ aNumber ].
	value = 'initial' ifTrue: [ ^ 16 ].
	HTML5StyleLength fontSizes at: value ifPresent: [ :pixels | ^ pixels ].
	value = 'larger' ifTrue: [ ^ aNumber ifNotNil: [ aNumber * 1.2 ] ].
	value = 'smaller' ifTrue: [ ^ aNumber ifNotNil: [ aNumber / 1.2 ] ].
	length := HTML5StyleLength on: value.
	length ifNil: [ ^ nil ].
	length unit = '%' ifTrue: [ ^ aNumber ifNotNil: [ aNumber * length number / 100 ] ].
	^ length pixelsWithFont: aNumber rootFont: (anElement == aRoot
			   ifTrue: [ 16 ]
			   ifFalse: [ flat memoAt: #fontSize for: aRoot ifAbsentPut: [ 16 ] ])
]

{ #category : 'private' }
HTML5Styles >> forget [

	buckets := IdentityDictionary new.
	searches := IdentityDictionary new.
	unread := OrderedCollection new.
	orientationRules := OrderedCollection new.
	winners := IdentityDictionary new.
	roots := IdentityDictionary new.
	isAllRead := false.
	flat ifNotNil: [ flat forget ]
]

{ #category : 'testing' }
HTML5Styles >> hasAllSheets [
	"Do I have each style sheet that the page names?"

	^ self unreadSheets isEmpty
]

{ #category : 'testing' }
HTML5Styles >> hasFixedFontSize: anElement [
	"Is the size of the font the same with every style sheet? Then a style attribute fixes it."

	| element |
	element := anElement.
	[ element isNil ] whileFalse: [
			| declaration |
			declaration := self declarationOf: 'font-size' for: element.
			(declaration isNotNil and: [ self isFixed: declaration for: element ]) ifFalse: [ ^ false ].
			element := self elementNeededFor: declaration keyword of: element ].
	^ true
]

{ #category : 'private' }
HTML5Styles >> hasNoBox: aNode [
	"I look at the node and its parent, not further."

	| parent |
	(aNode isElement and: [ (self displayOf: aNode) = 'none' ]) ifTrue: [ ^ true ].
	(flat isShown: aNode) ifFalse: [ ^ true ].
	parent := flat parentOf: aNode.
	parent ifNil: [ ^ false ].
	(self isInClosedDetails: aNode) ifTrue: [ ^ true ].
	^ (self valueOf: 'content-visibility' for: parent) = 'hidden'
]

{ #category : 'testing' }
HTML5Styles >> hasOrientationRules [
	"Does the page have styles that depend on how a person holds the screen? They can be in a sheet that nobody gave me."

	self readAll.
	^ orientationRules isNotEmpty or: [ unread anySatisfy: [ :each | HTML5StyleScreen isAboutOrientation: each value ] ]
]

{ #category : 'initialization' }
HTML5Styles >> ignoreUnreadSheets [
	"Take it that the sheets that nobody gives me hide nothing, show nothing and add no text."

	ignoresUnread := true
]

{ #category : 'initialization' }
HTML5Styles >> initialize [

	super initialize.
	screen := HTML5StyleScreen new.
	given := Dictionary new.
	ignoresUnread := false.
	self forget
]

{ #category : 'accessing' }
HTML5Styles >> inlineDeclarationsOf: anElement [
	"Answer those of the style attribute."

	^ (anElement attributeAt: 'style')
		  ifNil: [ #(  ) ]
		  ifNotNil: [ :text | flat memoAt: #inline for: anElement ifAbsentPut: [ HTML5StyleReader new readDeclarations: text ] ]
]

{ #category : 'private - cascade' }
HTML5Styles >> is: anArray below: anotherArray [

	anArray with: anotherArray do: [ :one :other | one = other ifFalse: [ ^ one < other ] ].
	^ false
]

{ #category : 'private' }
HTML5Styles >> isClipped: anElement [
	"The property clip works only on an element that is out of the flow."

	| path |
	path := (self valueOf: 'clip-path' for: anElement) ifNil: [ '' ].
	((path beginsWith: 'inset(') and: [
		 (self numbersIn: path) ifEmpty: [ false ] ifNotEmpty: [ :all | (path includes: $%) and: [ all first >= 50 ] ] ]) ifTrue: [
		^ true ].
	((path beginsWith: 'circle(') and: [ (self numbersIn: path) ifEmpty: [ false ] ifNotEmpty: [ :all | all first = 0 ] ]) ifTrue: [
		^ true ].
	(#( 'absolute' 'fixed' ) includes: (self valueOf: 'position' for: anElement)) ifFalse: [ ^ false ].
	path := (self valueOf: 'clip' for: anElement) ifNil: [ '' ].
	^ (path beginsWith: 'rect(') and: [
		  (self numbersIn: path) in: [ :all | all size = 4 and: [ all first >= all third or: [ all fourth >= all second ] ] ] ]
]

{ #category : 'testing' }
HTML5Styles >> isComplete [
	"Do I know what is hidden and which text the sheets add, from the sheets or because somebody told me that the others do not matter? The font and its size can still be in the others."

	^ ignoresUnread or: [ self hasAllSheets ]
]

{ #category : 'private' }
HTML5Styles >> isFarAway: anElement [
	"Is it moved out of the page to the left or to the top?"

	| properties |
	properties := #( 'margin-left' 'margin-top' 'text-indent' ).
	(self isPositioned: anElement) ifTrue: [ properties := properties , #( 'left' 'top' 'right' 'bottom' ) ].
	^ properties anySatisfy: [ :each |
		  (self pixelsOf: each for: anElement) in: [ :pixels | pixels isNotNil and: [ pixels <= -999 ] ] ]
]

{ #category : 'testing' }
HTML5Styles >> isFixed: aDeclaration for: anElement [
	"No style sheet is stronger than a style attribute with !important."

	^ aDeclaration isImportant and: [ (self inlineDeclarationsOf: anElement) identityIncludes: aDeclaration ]
]

{ #category : 'testing' }
HTML5Styles >> isForOrientation: aDeclaration [
	"Does the declaration count only on an upright screen, or only on one that lies?"

	^ orientationRules anySatisfy: [ :each | each declarations identityIncludes: aDeclaration ]
]

{ #category : 'testing' }
HTML5Styles >> isInCircle: aName of: anElement [
	"Does the variable need its own value? It needs those of all variables in its declaration, also after a comma. Only declarations for the same element can make a circle. When it needs more than 1000 others, I take it for a circle too."

	| seen waiting |
	seen := Set new.
	waiting := OrderedCollection with: aName.
	[ waiting isEmpty ] whileFalse: [
			(self declarationOf: waiting removeLast for: anElement) ifNotNil: [ :declaration |
					declaration variableNames do: [ :each |
							(each = aName or: [ seen size > 1000 ]) ifTrue: [ ^ true ].
							(seen includes: each) ifFalse: [
									seen add: each.
									waiting addLast: each ] ] ] ].
	^ false
]

{ #category : 'testing' }
HTML5Styles >> isInClosedDetails: aNode [
	"Is the node a child of a details element that is closed, and not the summary?"

	| parent |
	parent := aNode parent.
	(parent isNotNil and: [
		 parent isElement and: [ (parent isHTMLNamed: 'details') and: [ (parent includesAttribute: 'open') not ] ] ]) ifFalse: [
		^ false ].
	^ (parent childElements detect: [ :each | each isHTMLNamed: 'summary' ] ifNone: [ nil ]) ~~ aNode
]

{ #category : 'testing' }
HTML5Styles >> isInline: anElement [
	"Is the element in a line with the text around it, so that its first letter can be in the word before?"

	| display |
	display := self displayOf: anElement.
	^ #( 'inline' 'contents' 'none' 'math' ) includes: display
]

{ #category : 'testing' }
HTML5Styles >> isOnScreen: aNode [
	"Authors have some ways to write text that only a screen reader finds. Answer false when I recognise one."

	^ flat
		  inherited: #isOnScreen
		  of: aNode
		  default: true
		  do: [ :each |
				  (each isElement and: [
					   (self isTransparent: each) or: [ (self isFarAway: each) or: [ (self isClipped: each) or: [ self isTiny: each ] ] ] ])
					  ifTrue: [ false ] ]
]

{ #category : 'private' }
HTML5Styles >> isPositioned: anElement [

	^ #( 'absolute' 'fixed' 'relative' 'sticky' ) includes: (self valueOf: 'position' for: anElement)
]

{ #category : 'testing' }
HTML5Styles >> isRendered: aNode [
	"Has the node a box? It has none in an element with display: none, in a closed details element, and in a host without a slot for it. The property visibility is another question."

	^ flat
		  inherited: #isRendered
		  of: aNode
		  default: true
		  do: [ :each | (self hasNoBox: each) ifTrue: [ false ] ]
]

{ #category : 'testing' }
HTML5Styles >> isSheetLink: anElement [
	"A sheet that is turned off, and one that a person must choose change nothing."

	| words |
	((anElement isHTMLNamed: 'link') and: [ (anElement attributeAt: 'href' ifAbsent: [ '' ]) isNotEmpty ]) ifFalse: [ ^ false ].
	words := (HTML5Characters lowercase: (anElement attributeAt: 'rel' ifAbsent: [ '' ])) substrings: HTML5Characters whitespace.
	^ (words includes: 'stylesheet') and: [ (words includes: 'alternate') not and: [ (anElement includesAttribute: 'disabled') not ] ]
]

{ #category : 'private' }
HTML5Styles >> isTiny: anElement [
	"Is it a box of one pixel or less, that shows nothing of what is too much for it?"

	| overflow |
	overflow := (self valueOf: 'overflow' for: anElement) ifNil: [ '' ].
	((overflow beginsWith: 'hidden') or: [ overflow beginsWith: 'clip' ]) ifFalse: [ ^ false ].
	^ #( 'width' 'height' ) anySatisfy: [ :each |
		  (self pixelsOf: each for: anElement) in: [ :pixels | pixels isNotNil and: [ pixels <= 1 ] ] ]
]

{ #category : 'private' }
HTML5Styles >> isTransparent: anElement [

	| value length |
	value := self valueOf: 'opacity' for: anElement.
	value ifNil: [ ^ false ].
	length := HTML5StyleLength on: value.
	^ length isNotNil and: [ length number <= 0 ]
]

{ #category : 'testing' }
HTML5Styles >> isVisible: aNode [
	"Can a person see the node, if it has something to see? This is no question of colours, and I do not know what lies over what."

	^ (self isRendered: aNode) and: [ (self visibilityOf: aNode) = 'visible' and: [ self isOnScreen: aNode ] ]
]

{ #category : 'private - rules' }
HTML5Styles >> mediaOf: anElement [

	^ anElement attributeAt: 'media' ifAbsent: [ '' ]
]

{ #category : 'private' }
HTML5Styles >> numbersIn: aString [
	"Answer those in the brackets of a function, without their units."

	| numbers |
	numbers := OrderedCollection new.
	(((aString copyAfter: $() copyUpTo: $)) substrings: ' ,') do: [ :each |
		(HTML5StyleLength on: each) ifNotNil: [ :length | numbers add: length number ] ].
	^ numbers asArray
]

{ #category : 'private' }
HTML5Styles >> ownVariable: aName of: anElement [
	"Answer nil when the variable has the value of the element around, and #none when it has no value."

	| declaration text word |
	declaration := self declarationOf: aName for: anElement.
	declaration ifNil: [ ^ nil ].
	(self isInCircle: aName of: anElement) ifTrue: [ ^ #none ].
	text := (self textIn: declaration for: anElement) ifNil: [ ^ #none ].
	word := HTML5Characters lowercase: text.
	word = 'initial' ifTrue: [ ^ #none ].
	^ (HTML5StyleDeclaration wordsForAll includes: word) ifFalse: [ text ]
]

{ #category : 'private' }
HTML5Styles >> ownVisibilityOf: anElement [
	"Answer nil when the element has that of its parent."

	| word |
	word := self wordOf: 'visibility' for: anElement.
	word = 'initial' ifTrue: [ ^ 'visible' ].
	^ (#( 'inherit' 'unset' 'revert' 'revert-layer' ) includes: word) ifFalse: [ word ]
]

{ #category : 'accessing' }
HTML5Styles >> pixelsIn: aLength for: anElement [
	"Most lengths do not need the size of a font, and to find it takes time."

	| unit |
	unit := aLength unit.
	^ aLength
		  pixelsWithFont: (unit = 'em' ifTrue: [ self fontSizeOf: anElement ])
		  rootFont: (unit = 'rem' ifTrue: [ self fontSizeOf: (self topOf: anElement) ])
]

{ #category : 'accessing' }
HTML5Styles >> pixelsOf: aProperty for: anElement [
	"Answer nil without a declaration, and when I do not know the pixels."

	^ (self valueOf: aProperty for: anElement) ifNotNil: [ :value |
		  (HTML5StyleLength on: value) ifNotNil: [ :length | self pixelsIn: length for: anElement ] ]
]

{ #category : 'private - cascade' }
HTML5Styles >> rankOf: aDeclaration in: aRule strength: anInteger [
	"Answer four numbers. The first that differs decides. The strength is 0 for the browser and 1 for the page. Rules outside of all layers are stronger than those in a layer, but the mark turns this around."

	| place |
	place := aRule layer place.
	^ aDeclaration isImportant
		  ifTrue: [
				  {
					  (anInteger = 0
						   ifTrue: [ 6 ]
						   ifFalse: [ 4 ]).
					  place negated.
					  aRule weight.
					  aRule order } ]
		  ifFalse: [
				  {
					  anInteger.
					  place.
					  aRule weight.
					  aRule order } ]
]

{ #category : 'private' }
HTML5Styles >> readAll [

	isAllRead ifTrue: [ ^ self ].
	self rulesOf: flat root.
	flat elementsDo: [ :each | each shadowRoot ifNotNil: [ :shadow | self rulesOf: shadow ] ].
	isAllRead := true
]

{ #category : 'private - cascade' }
HTML5Styles >> rootOf: anElement [
	"A page can be very deep, so I remember the root for all elements on the way."

	| node path root |
	path := OrderedCollection new.
	node := anElement.
	[ (root := roots at: node ifAbsent: [ nil ]) isNil and: [ node parent isNotNil ] ] whileTrue: [
			path addLast: node.
			node := node parent ].
	root ifNil: [ root := node ].
	path do: [ :each | roots at: each put: root ].
	^ root
]

{ #category : 'private - cascade' }
HTML5Styles >> rulesFor: anElement do: aBlock [
	"In quirks mode, ids and classes have no difference between capital and small letters, so I look at all of them."

	| rules keys |
	rules := self rulesOf: (self rootOf: anElement).
	(self searchFor: anElement) foldsCase ifTrue: [
		^ rules do: [ :each | each do: [ :pair | aBlock value: pair key value: pair value ] ] ].
	keys := OrderedCollection with: '' with: (HTML5Characters lowercase: anElement name).
	anElement id ifNotNil: [ :id | keys add: '#' , id ].
	anElement classes asSet do: [ :each | keys add: '.' , each ].
	keys do: [ :key | rules at: key ifPresent: [ :found | found do: [ :pair | aBlock value: pair key value: pair value ] ] ]
]

{ #category : 'private - rules' }
HTML5Styles >> rulesOf: aRoot [
	"Answer the rules for the elements of one tree, by what the elements must have. The styles of a page do not reach into its shadow trees."

	^ buckets at: aRoot ifAbsentPut: [
			  | found |
			  found := Dictionary new.
			  self class browserRules do: [ :each | self addRule: each strength: 0 to: found ].
			  (self authorRulesOf: aRoot) do: [ :each | self addRule: each strength: 1 to: found ].
			  found ]
]

{ #category : 'accessing' }
HTML5Styles >> screen [

	^ screen
]

{ #category : 'initialization' }
HTML5Styles >> screen: aScreen [

	screen := aScreen.
	self forget
]

{ #category : 'private - cascade' }
HTML5Styles >> searchFor: anElement [

	^ searches at: (self rootOf: anElement) ifAbsentPut: [ HTML5SelectorSearch on: (self rootOf: anElement) ]
]

{ #category : 'private - rules' }
HTML5Styles >> sheetOf: anElement [
	"Answer the text of a style element, or of a sheet that somebody gave me, or nil."

	| type address |
	((anElement isNamed: 'style') and: [ anElement isMathML not ]) ifTrue: [
			type := HTML5Characters lowercase: (anElement attributeAt: 'type' ifAbsent: [ '' ]).
			^ (type isEmpty or: [ type = 'text/css' ]) ifTrue: [ anElement text ] ].
	(self isSheetLink: anElement) ifFalse: [ ^ nil ].
	address := anElement attributeAt: 'href'.
	^ given at: address ifAbsent: [
			  unread add: address -> { (self mediaOf: anElement) }.
			  nil ]
]

{ #category : 'private' }
HTML5Styles >> textIn: aDeclaration for: anElement [
	"Answer its value with the values of the variables for the element, or nil when one is missing."

	^ aDeclaration textWith: [ :name | self variable: name of: anElement ]
]

{ #category : 'private' }
HTML5Styles >> textOfContent: aString for: anElement [
	"Answer nil when there is no text, and nothing for a picture or a counter."

	| text tokens found |
	tokens := (HTML5SelectorTokenizer on: aString) tokens.
	text := WriteStream on: ''.
	found := false.
	tokens withIndexDo: [ :each :index |
			each type == #string ifTrue: [
					found := true.
					text nextPutAll: each value ].
			(each type == #function and: [ (HTML5Characters lowercase: each value) = 'attr' ]) ifTrue: [
					found := true.
					text nextPutAll: (self attributeNamedIn: tokens from: index + 1 of: anElement) ].
			(each isDelimiter: $/) ifTrue: [
					found := true.
					text := WriteStream on: '' ] ].
	^ found ifTrue: [ text contents ]
]

{ #category : 'private' }
HTML5Styles >> topOf: anElement [

	| top |
	top := anElement.
	flat ancestorsOf: anElement do: [ :each | top := each ].
	^ top
]

{ #category : 'converting' }
HTML5Styles >> turned [
	"Answer the styles of the same page on a screen that is turned by a quarter."

	| copy |
	copy := self class onTree: (HTML5FlatTree on: flat root).
	given keysAndValuesDo: [ :address :text | copy at: address putSheet: text ].
	ignoresUnread ifTrue: [ copy ignoreUnreadSheets ].
	^ copy
		  screen: screen turned;
		  yourself
]

{ #category : 'accessing' }
HTML5Styles >> unreadSheets [
	"Answer the addresses of the style sheets that the page names for my screen and that I do not have."

	^ self unreadSheetsOn: screen
]

{ #category : 'accessing' }
HTML5Styles >> unreadSheetsOn: aScreen [

	self readAll.
	^ (unread select: [ :each | aScreen holdsAll: each value ] thenCollect: [ :each | each key ]) copyWithoutDuplicates asArray
]

{ #category : 'accessing' }
HTML5Styles >> valueOf: aProperty for: anElement [
	"Answer the text of the declaration that wins, or nil without one. For revert, it is nil too: what the browser says is not far from it."

	| word |
	word := self wordOf: aProperty for: anElement.
	^ (#( 'initial' 'unset' 'revert' 'revert-layer' ) includes: word) ifFalse: [ word ]
]

{ #category : 'accessing' }
HTML5Styles >> variable: aName of: anElement [
	"Answer the value of the variable, or nil when it has none. An element without a declaration of its own has the value of the element around. A var() in the declaration is one of the element with the declaration, not of the elements in it."

	| found |
	found := flat
		         inherited: aName asSymbol
		         of: anElement
		         default: #none
		         do: [ :each | each isElement ifTrue: [ self ownVariable: aName of: each ] ].
	^ found == #none ifFalse: [ found ]
]

{ #category : 'accessing' }
HTML5Styles >> visibilityOf: aNode [
	"Answer visible, hidden or collapse."

	^ flat
		  inherited: #visibility
		  of: aNode
		  default: 'visible'
		  do: [ :each | each isElement ifTrue: [ self ownVisibilityOf: each ] ]
]

{ #category : 'private - cascade' }
HTML5Styles >> winnersFor: anElement [
	"Answer the declarations that win for the element, by the name of the property, with that of the pseudo-element before it."

	^ winners at: anElement ifAbsentPut: [ self cascadeFor: anElement ]
]

{ #category : 'private' }
HTML5Styles >> wordIn: aDeclaration for: anElement [
	"Answer the value in lowercase. Answer nil when a variable in it has no value, or one that makes the declaration wrong."

	| declaration |
	aDeclaration usesVariable ifFalse: [ ^ aDeclaration keyword ].
	declaration := HTML5StyleDeclaration new
		               property: aDeclaration property
		               value: ((self textIn: aDeclaration for: anElement) ifNil: [ ^ nil ])
		               isImportant: false;
		               yourself.
	^ declaration isRight ifTrue: [ declaration keyword ]
]

{ #category : 'private' }
HTML5Styles >> wordOf: aProperty for: anElement [
	"Answer nil without a declaration."

	^ (self declarationOf: aProperty for: anElement) ifNotNil: [ :declaration | self wordIn: declaration for: anElement ]
]
