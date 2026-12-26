"
I read a style sheet, or the text of a `style` attribute, as far as a check of accessibility needs it. I follow https://www.w3.org/TR/css-syntax-3/, with the tokens of HTML5SelectorTokenizer.

```smalltalk
(HTML5StyleReader new readSheet: 'p { top: 0 } @font-face { src: url(a) } a, b { display: none; color: red }') size. ""3""
```

I read rules, rules in rules, `@media`, `@supports` and `@layer`. I take each `@supports` for true, unless it starts with `not`. I skip the other rules with an at sign, and the properties that no check asks for. What is wrong in a sheet I skip, as a browser does. I do not load what an `@import` names: see `unread`.

The class CSSParser of the project https://github.com/pharo-contributions/CSSParser also reads style sheets. It has a tree of nodes and selectors of its own, it takes a media query for a list of words, and it drops what follows an `@layer`. So I do not use it.
"
Class {
	#name : 'HTML5StyleReader',
	#superclass : 'Object',
	#instVars : [
		'source',
		'tokens',
		'index',
		'rules',
		'conditions',
		'selectors',
		'layers',
		'layer',
		'closers',
		'unread',
		'declarations'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'private' }
HTML5StyleReader >> addDeclaration: aName value: aValue isImportant: aBoolean [

	| declaration |
	declaration := HTML5StyleDeclaration new
		               property: aName value: aValue isImportant: aBoolean;
		               yourself.
	declaration isUsed ifFalse: [ ^ self ].
	declaration longhands do: [ :each | each isRight ifTrue: [ declarations add: each ] ]
]

{ #category : 'reading - at rules' }
HTML5StyleReader >> addImport: anInteger [
	"The address is a text, or a url, whose text the token does not have."

	| place token |
	place := index.
	[ place < anInteger and: [ (tokens at: place) type == #whitespace ] ] whileTrue: [ place := place + 1 ].
	token := tokens at: place.
	unread add: (token type == #string
			 ifTrue: [ token value ]
			 ifFalse: [ self textFrom: place to: anInteger - 1 ])
]

{ #category : 'private' }
HTML5StyleReader >> addRules [

	(selectors isNil or: [ declarations isEmpty ]) ifTrue: [ ^ self ].
	selectors alternatives do: [ :each |
			rules add: (HTML5StyleRule new
					 selector: each declarations: declarations asArray;
					 conditions: conditions layer: layer order: rules size + 1;
					 yourself) ]
]

{ #category : 'private' }
HTML5StyleReader >> importantMarkBefore: anInteger [
	"Answer the place of the exclamation mark, or nil. Spaces can be around the word."

	| place |
	place := anInteger - 1.
	[ (tokens at: place) type == #whitespace ] whileTrue: [ place := place - 1 ].
	((tokens at: place) isIdentifier and: [ (HTML5Characters lowercase: (tokens at: place) value) = 'important' ]) ifFalse: [ ^ nil ].
	place := place - 1.
	(tokens at: place) type == #whitespace ifTrue: [ place := place - 1 ].
	^ ((tokens at: place) isDelimiter: $!) ifTrue: [ place ]
]

{ #category : 'initialization' }
HTML5StyleReader >> initialize [

	super initialize.
	rules := OrderedCollection new.
	unread := OrderedCollection new.
	layers := OrderedCollection new.
	conditions := #(  )
]

{ #category : 'testing' }
HTML5StyleReader >> isCommentStart: aToken [
	"Old pages have the signs of an HTML comment around a sheet. They mean nothing."

	^ (aToken isDelimiter: $<) and: [
		  source size >= (aToken start + 3) and: [ (source copyFrom: aToken start to: aToken start + 3) = '<!--' ] ]
]

{ #category : 'reading - at rules' }
HTML5StyleReader >> layerNamed: aString [
	"Answer the number of the layer. A later one is stronger. A layer without a name is new each time."

	aString isEmpty ifFalse: [ (layers indexOf: aString) in: [ :found | found > 0 ifTrue: [ ^ found ] ] ].
	layers add: aString.
	^ layers size
]

{ #category : 'private' }
HTML5StyleReader >> nested: aString [
	"An ampersand stands for the selector around. Without one, it is in front. A bad page could make the text longer and longer, so there is a limit."

	| outer |
	outer := ':is(<1p>)' expandMacrosWith: selectors.
	aString size + (outer size * ((aString occurrencesOf: $&) max: 1)) > 10000 ifTrue: [ ^ '' ].
	(aString includes: $&) ifTrue: [ ^ aString copyReplaceAll: '&' with: outer ].
	^ String streamContents: [ :stream |
			  (self partsOf: aString)
				  do: [ :each |
						  stream
							  nextPutAll: outer;
							  space;
							  nextPutAll: each ]
				  separatedBy: [ stream nextPutAll: ', ' ] ]
]

{ #category : 'private' }
HTML5StyleReader >> nextPartFrom: anInteger do: aBlock [
	"Answer where the next part starts, or nil."

	| comma |
	index := anInteger.
	comma := self placeOf: ',' before: tokens size.
	aBlock value: (self textFrom: anInteger to: comma - 1).
	^ comma < tokens size ifTrue: [ comma + 1 ]
]

{ #category : 'private' }
HTML5StyleReader >> partsOf: aString [
	"Answer the selectors between the commas that are in no brackets."

	| reader parts start |
	reader := self class new.
	reader read: aString.
	parts := OrderedCollection new.
	start := 1.
	[
		start := reader nextPartFrom: start do: [ :part | parts add: part ].
		start isNil ] whileFalse.
	^ parts
]

{ #category : 'private' }
HTML5StyleReader >> placeOf: aCollection before: anInteger [
	"Answer the place of the next of these signs that is in no brackets, or the integer."

	| place |
	place := index.
	[ place < anInteger ] whileTrue: [
			| token |
			token := tokens at: place.
			(token type == #delimiter and: [ aCollection includes: token value ]) ifTrue: [ ^ place ].
			place := ((closers at: place) ifNil: [ place ]) + 1 ].
	^ anInteger
]

{ #category : 'private' }
HTML5StyleReader >> read: aString [
	"I look once for the token that closes each bracket. A sign that closes nothing has no meaning."

	| open |
	source := aString.
	tokens := (HTML5SelectorTokenizer on: aString) tokens.
	index := 1.
	closers := Array new: tokens size.
	open := OrderedCollection new.
	tokens withIndexDo: [ :each :place |
			each closingCharacter ifNotNil: [ open addLast: place ] ifNil: [
					(open isNotEmpty and: [ each isDelimiter: (tokens at: open last) closingCharacter ]) ifTrue: [
						closers at: open removeLast put: place ] ] ].
	open do: [ :each | closers at: each put: tokens size ]
]

{ #category : 'reading - at rules' }
HTML5StyleReader >> readAtRule: aName text: aString at: anInteger to: anotherInteger [
	"The integers are the place of the semicolon or of the block, and the end of the block around."

	(anInteger = anotherInteger or: [ (tokens at: anInteger) isDelimiter: $; ]) ifTrue: [
			aName = 'import' ifTrue: [ self addImport: anInteger ].
			aName = 'layer' ifTrue: [ (aString splitOn: $,) do: [ :each | self layerNamed: each trimBoth ] ].
			^ index := anInteger + 1 ].
	aName = 'media' ifTrue: [ ^ self readBlockAt: anInteger conditions: (conditions copyWith: aString) layer: layer ].
	aName = 'layer' ifTrue: [ ^ self readBlockAt: anInteger conditions: conditions layer: (self layerNamed: aString) ].
	(aName = 'supports' and: [ ((HTML5Characters lowercase: aString) beginsWith: 'not') not ]) ifTrue: [
		^ self readBlockAt: anInteger conditions: conditions layer: layer ].
	index := (closers at: anInteger) + 1
]

{ #category : 'reading - at rules' }
HTML5StyleReader >> readAtRuleTo: anInteger [

	| name start place |
	name := tokens at: index + 1.
	start := index + 2.
	(name isIdentifier or: [ name type == #function ]) ifFalse: [ ^ index := index + 1 ].
	"In @media(...) the name is a function, and the text starts with its bracket."
	index := name type == #function
		         ifTrue: [ (closers at: index + 1) + 1 ]
		         ifFalse: [ start ].
	place := self placeOf: ';{' before: anInteger.
	self
		readAtRule: (HTML5Characters lowercase: name value)
		text: (name type == #function
				 ifTrue: [ '(' ]
				 ifFalse: [ '' ]) , (self textFrom: start to: place - 1)
		at: place
		to: anInteger
]

{ #category : 'reading - at rules' }
HTML5StyleReader >> readBlockAt: anInteger conditions: anArray layer: aLayer [
	"In a rule the block has declarations, elsewhere it has rules."

	| outerConditions outerLayer outerDeclarations close |
	self addRules.
	close := closers at: anInteger.
	index := anInteger + 1.
	outerConditions := conditions.
	outerLayer := layer.
	conditions := anArray.
	layer := aLayer.
	declarations := OrderedCollection new.
	selectors ifNil: [ self readRulesTo: close ] ifNotNil: [
			self
				readBlockTo: close;
				addRules ].
	conditions := outerConditions.
	layer := outerLayer.
	declarations := OrderedCollection new.
	index := close + 1
]

{ #category : 'reading' }
HTML5StyleReader >> readBlockAt: anInteger with: aSelector [
	"Nobody needs the rules in a rule whose selector is wrong."

	| outer outerDeclarations close |
	close := closers at: anInteger.
	index := anInteger + 1.
	aSelector ifNotNil: [
			outer := selectors.
			outerDeclarations := declarations.
			selectors := aSelector.
			declarations := OrderedCollection new.
			self
				readBlockTo: close;
				addRules.
			selectors := outer.
			declarations := outerDeclarations ].
	index := close + 1
]

{ #category : 'reading' }
HTML5StyleReader >> readBlockTo: anInteger [
	"In a block there are declarations, and rules in the rule."

	[ index < anInteger ] whileTrue: [
			| token |
			token := tokens at: index.
			(token type == #whitespace or: [ token isDelimiter: $; ])
				ifTrue: [ index := index + 1 ]
				ifFalse: [
						(token isDelimiter: $@)
							ifTrue: [ self readAtRuleTo: anInteger ]
							ifFalse: [ self readDeclarationOrRuleTo: anInteger ] ] ]
]

{ #category : 'reading' }
HTML5StyleReader >> readDeclarationOrRuleTo: anInteger [
	"What comes first says which it is: a semicolon or a block. The value of a variable can have a block."

	| place isVariable |
	isVariable := (tokens at: index) isIdentifier and: [ (tokens at: index) value beginsWith: '--' ].
	place := self
		         placeOf: (isVariable
				          ifTrue: [ ';' ]
				          ifFalse: [ ';{' ])
		         before: anInteger.
	(place < anInteger and: [ (tokens at: place) isDelimiter: ${ ]) ifTrue: [
			self addRules.
			declarations := OrderedCollection new.
			^ self readBlockAt: place with: (selectors ifNotNil: [ self selectorsIn: (self nested: (self textFrom: index to: place - 1)) ]) ].
	self readDeclarationTo: place.
	index := place + 1
]

{ #category : 'reading' }
HTML5StyleReader >> readDeclarationTo: anInteger [

	| name colon mark |
	name := tokens at: index.
	name isIdentifier ifFalse: [ ^ self ].
	colon := index + 1.
	(tokens at: colon) type == #whitespace ifTrue: [ colon := colon + 1 ].
	(colon < anInteger and: [ (tokens at: colon) isDelimiter: $: ]) ifFalse: [ ^ self ].
	mark := self importantMarkBefore: anInteger.
	self
		addDeclaration: (HTML5Characters lowercase: name value)
		value: (self textFrom: colon + 1 to: (mark ifNil: [ anInteger ]) - 1)
		isImportant: mark isNotNil
]

{ #category : 'reading' }
HTML5StyleReader >> readDeclarations: aString [
	"Answer the declarations of a style attribute."

	self read: aString.
	declarations := OrderedCollection new.
	self readBlockTo: tokens size.
	^ declarations asArray
]

{ #category : 'reading' }
HTML5StyleReader >> readRuleTo: anInteger [
	"A rule without a block goes to the end."

	| start open |
	start := index.
	open := self placeOf: '{' before: anInteger.
	open = anInteger ifTrue: [ ^ index := anInteger ].
	self readBlockAt: open with: (self selectorsIn: (self textFrom: start to: open - 1))
]

{ #category : 'reading' }
HTML5StyleReader >> readRulesTo: anInteger [
	"The end is the token that closes my block, or the end of the text."

	[ index < anInteger ] whileTrue: [
			| token |
			token := tokens at: index.
			(token type == #whitespace or: [ token type == #commentEnd ])
				ifTrue: [ index := index + 1 ]
				ifFalse: [
						(self isCommentStart: token)
							ifTrue: [ self skipCommentStart ]
							ifFalse: [
									(token isDelimiter: $@)
										ifTrue: [ self readAtRuleTo: anInteger ]
										ifFalse: [ self readRuleTo: anInteger ] ] ] ]
]

{ #category : 'reading' }
HTML5StyleReader >> readSheet: aString [
	"Answer the rules, in their order."

	^ self readSheet: aString media: ''
]

{ #category : 'reading' }
HTML5StyleReader >> readSheet: aString media: aQuery [
	"Answer the rules of this sheet after those of the sheets that I read before."

	self read: aString.
	conditions := aQuery isEmpty
		              ifTrue: [ #(  ) ]
		              ifFalse: [ { aQuery } ].
	selectors := layer := declarations := nil.
	self readRulesTo: tokens size.
	^ rules asArray
]

{ #category : 'private' }
HTML5StyleReader >> selectorsIn: aString [
	"Answer nil for a selector that is wrong: the rule falls away."

	^ [ HTML5Selector on: aString ]
		  on: HTML5SelectorError
		  do: [ :error | error return: nil ]
]

{ #category : 'reading' }
HTML5StyleReader >> skipCommentStart [

	| start |
	start := (tokens at: index) start.
	[ (tokens at: index) start < (start + 4) and: [ index < tokens size ] ] whileTrue: [ index := index + 1 ]
]

{ #category : 'private' }
HTML5StyleReader >> textFrom: anInteger to: anotherInteger [
	"The text of these tokens has no comments."

	^ (String streamContents: [ :stream |
			   anInteger to: anotherInteger do: [ :each |
					   | token |
					   token := tokens at: each.
					   stream nextPutAll: (source copyFrom: token start to: (token stop min: source size)) ] ]) trimBoth
]

{ #category : 'accessing' }
HTML5StyleReader >> unread [
	"Answer the addresses of the sheets that this one imports."

	^ unread asArray
]
