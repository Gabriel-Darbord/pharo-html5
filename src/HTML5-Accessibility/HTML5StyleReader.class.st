"
I read a style sheet, or the text of a `style` attribute, as far as a check of accessibility needs it. I follow https://www.w3.org/TR/css-syntax-3/, with the tokens of HTML5SelectorTokenizer.

```smalltalk
(HTML5StyleReader new readSheet: 'p { top: 0 } @font-face { src: url(a) } a, b { display: none; color: red }') size. ""3""
```

I read rules, rules in rules, `@media`, `@supports` and `@layer`. I skip the other rules with an at sign, and the properties that no check asks for. What is wrong in a sheet I skip, as a browser does.

I read the condition of an `@supports`, and also that of an `@import`. I know the values of `display`, `visibility`, `opacity`, `content`, `letter-spacing` and `word-spacing`. I take it that a browser supports the other properties, with every value.

```smalltalk
HTML5StyleReader new isSupported: '(display: grid) and (not (display: bogus))'. ""true""
```

I load nothing. The rules of a sheet that an `@import` names stand in the place of the `@import`, when somebody gave me its text with `sheets:`. The addresses of the others are in `unread`.

My stage says what I have read of a sheet: 0 when nothing counts yet, 1 after an `@import`, and 2 after a rule. An `@import` after a rule has no meaning.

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
		'layer',
		'closers',
		'unread',
		'declarations',
		'given',
		'opened',
		'stage',
		'top',
		'dropped'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'private' }
HTML5StyleReader >> addDeclaration: aDeclaration [

	aDeclaration isUsed ifFalse: [ ^ self ].
	aDeclaration longhands do: [ :each | each isRight ifTrue: [ declarations add: each ] ]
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
HTML5StyleReader >> declarationTo: anInteger [
	"Answer nil when there is none between me and this place. The name of a variable has a difference between capital and small letters, and the other names have none."

	| name colon mark |
	name := tokens at: index.
	name isIdentifier ifFalse: [ ^ nil ].
	colon := index + 1.
	(tokens at: colon) type == #whitespace ifTrue: [ colon := colon + 1 ].
	(colon < anInteger and: [ (tokens at: colon) isDelimiter: $: ]) ifFalse: [ ^ nil ].
	mark := self importantMarkBefore: anInteger.
	^ HTML5StyleDeclaration new
		  property: ((name value beginsWith: '--')
				   ifTrue: [ name value ]
				   ifFalse: [ HTML5Characters lowercase: name value ])
		  value: (self textFrom: colon + 1 to: (mark ifNil: [ anInteger ]) - 1) isImportant: mark isNotNil;
		  yourself
]

{ #category : 'testing' }
HTML5StyleReader >> hasDroppedRules [
	"Did I leave out a rule in other rules, because its whole selector is too long for me?"

	^ dropped isNotEmpty
]

{ #category : 'reading - imports' }
HTML5StyleReader >> import: anAddress conditions: anArray layer: aLayer [
	"The rules of the other sheet come before those that I read next. My copy adds to the same rules, layers and addresses as I do. Two sheets can name each other, so nobody reads a sheet inside itself."

	given
		at: anAddress
		ifPresent: [ :text |
				(opened includes: anAddress) ifFalse: [
						self copy
							readImported: text
							from: anAddress
							conditions: anArray
							layer: aLayer ] ]
		ifAbsent: [ unread add: anAddress -> anArray ]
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
	dropped := OrderedCollection new.
	layer := top := HTML5StyleLayer new.
	conditions := #(  ).
	given := Dictionary new.
	opened := #(  ).
	stage := 2
]

{ #category : 'testing' }
HTML5StyleReader >> isCommentStart: aToken [
	"Old pages have the signs of an HTML comment around a sheet. They mean nothing."

	^ (aToken isDelimiter: $<) and: [
		  source size >= (aToken start + 3) and: [ (source copyFrom: aToken start to: aToken start + 3) = '<!--' ] ]
]

{ #category : 'reading - imports' }
HTML5StyleReader >> isNamed: aString [
	"Is the next token this word, with or without a bracket behind it?"

	| token |
	self skipSpaces.
	token := tokens at: index.
	^ (token isIdentifier or: [ token type == #function ]) and: [ (HTML5Characters lowercase: token value) = aString ]
]

{ #category : 'testing' }
HTML5StyleReader >> isSupported: aString [
	"Is the condition of an @supports true? I read it with a reader of its own."

	^ self class new
		  read: aString;
		  readCondition
]

{ #category : 'private' }
HTML5StyleReader >> nested: aString [
	"An ampersand stands for the selector around. Without one, it is in front. A bad page could make the text longer and longer, so there is a limit. I remember that I left the rule out. A selector without text is wrong, so nobody reads the rule."

	| outer |
	outer := ':is(<1p>)' expandMacrosWith: selectors.
	aString size + (outer size * ((aString occurrencesOf: $&) max: 1)) > 10000 ifTrue: [
			dropped add: aString.
			^ '' ].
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

{ #category : 'reading' }
HTML5StyleReader >> numberLayersOn: aScreen [
	"Give each layer its place, after I read all sheets."

	top numberFrom: 1 on: aScreen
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

{ #category : 'reading - imports' }
HTML5StyleReader >> readAddressInQuotes [
	"I am before a url whose text is in quotes."

	| end token |
	end := (closers at: index) + 1.
	index := index + 1.
	self skipSpaces.
	token := tokens at: index.
	index := end min: tokens size.
	^ token type == #string
		  ifTrue: [ token value ]
		  ifFalse: [ '' ]
]

{ #category : 'reading - imports' }
HTML5StyleReader >> readArgument [
	"Answer the text in the brackets of the next word, or an empty text when it has none."

	| start |
	start := index.
	(tokens at: start) type == #function ifFalse: [
			index := start + 1.
			^ '' ].
	index := (closers at: start) + 1 min: tokens size.
	^ self textFrom: start + 1 to: (closers at: start) - 1
]

{ #category : 'reading - at rules' }
HTML5StyleReader >> readAtRule: aName text: aString at: anInteger to: anotherInteger [
	"The integers are the place of the semicolon or of the block, and the end of the block around. A block has one layer, not a list of them."

	(anInteger = anotherInteger or: [ (tokens at: anInteger) isDelimiter: $; ]) ifTrue: [
			self readStatement: aName text: aString to: anInteger.
			^ index := anInteger + 1 ].
	stage := 2.
	aName = 'media' ifTrue: [ ^ self readBlockAt: anInteger conditions: (conditions copyWith: aString) layer: layer ].
	(aName = 'layer' and: [ (aString includes: $,) not ]) ifTrue: [
		^ self readBlockAt: anInteger conditions: conditions layer: (layer layerNamed: aString conditions: conditions) ].
	(aName = 'supports' and: [ self isSupported: aString ]) ifTrue: [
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

	| outerConditions outerLayer close |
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

{ #category : 'reading - conditions' }
HTML5StyleReader >> readCondition [
	"Answer whether the condition that is my whole text is true. What a browser cannot read is false."

	^ self readConditionTo: tokens size
]

{ #category : 'reading - conditions' }
HTML5StyleReader >> readConditionPart [
	"Answer whether the next part in brackets is true, or nil when no such part is there. In the brackets there is a declaration or another condition."

	| start close answer |
	self skipSpaces.
	start := index.
	close := (closers at: start) ifNil: [ ^ nil ].
	index := start + 1.
	self skipSpaces.
	answer := (tokens at: start) type == #function
		          ifTrue: [
		          self
			          supportsFunction: (HTML5Characters lowercase: (tokens at: start) value)
			          of: (self textFrom: start + 1 to: close - 1) ]
		          ifFalse: [
				          ((tokens at: start) isDelimiter: $() and: [
					          (self declarationTo: close)
						          ifNil: [ self readConditionTo: close ]
						          ifNotNil: [ :declaration | declaration isSupported ] ] ].
	index := close + 1 min: tokens size.
	^ answer
]

{ #category : 'reading - conditions' }
HTML5StyleReader >> readConditionTo: anInteger [
	"The word not stands before one part only. Another word before the first part is wrong."

	self skipSpaces.
	(tokens at: index) isIdentifier ifFalse: [ ^ self readJoinedPartsTo: anInteger ].
	self readWord = 'not' ifFalse: [ ^ false ].
	^ self readConditionPart ifNil: [ false ] ifNotNil: [ :answer |
			  self skipSpaces.
			  index >= anInteger and: [ answer not ] ]
]

{ #category : 'reading - values' }
HTML5StyleReader >> readContent: aString [
	"Answer an HTML5StyleContent. It says itself whether it is right."

	self read: aString.
	^ HTML5StyleContent new
		  tokens: tokens closers: closers;
		  yourself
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

	(self declarationTo: anInteger) ifNotNil: [ :declaration | self addDeclaration: declaration ]
]

{ #category : 'reading' }
HTML5StyleReader >> readDeclarations: aString [
	"Answer the declarations of a style attribute."

	self read: aString.
	declarations := OrderedCollection new.
	self readBlockTo: tokens size.
	^ declarations asArray
]

{ #category : 'reading - imports' }
HTML5StyleReader >> readImportAddress [
	"Answer an empty text when there is none. It is a text, or a url with or without quotes. The token of a url without quotes does not have its text."

	| token text |
	self skipSpaces.
	token := tokens at: index.
	token type == #string ifTrue: [
			index := index + 1.
			^ token value ].
	(token type == #function and: [ self isNamed: 'url' ]) ifTrue: [ ^ self readAddressInQuotes ].
	token type == #url ifFalse: [ ^ '' ].
	text := (self textFrom: index to: index) allButFirst: 4.
	index := index + 1.
	^ (text copyUpTo: $)) trimBoth
]

{ #category : 'reading - imports' }
HTML5StyleReader >> readImportTo: anInteger [
	"I am after the name of the rule. Then there can be an address, a layer, a condition and a media query, as in url(a.css) layer(base) supports(display: grid) print. Without an address the rule has no meaning."

	| address name query |
	address := self readImportAddress.
	address isEmpty ifTrue: [ ^ self ].
	stage := 1.
	(self isNamed: 'layer') ifTrue: [ name := self readArgument ].
	((self isNamed: 'supports') and: [ (self isSupported: '(' , self readArgument , ')') not ]) ifTrue: [ ^ self ].
	query := self textFrom: index to: anInteger - 1.
	query := query isEmpty
		         ifTrue: [ conditions ]
		         ifFalse: [ conditions copyWith: query ].
	self import: address conditions: query layer: (name ifNil: [ layer ] ifNotNil: [ layer layerNamed: name conditions: query ])
]

{ #category : 'reading - imports' }
HTML5StyleReader >> readImported: aString from: anAddress conditions: anArray layer: aLayer [

	opened := opened copyWith: anAddress.
	self readSheet: aString conditions: anArray layer: aLayer
]

{ #category : 'reading - conditions' }
HTML5StyleReader >> readJoinedPartsTo: anInteger [
	"The words between the parts are all the same, as in (display: grid) and (gap: 1px) and (color: red)."

	| parts words |
	parts := OrderedCollection with: (self readConditionPart ifNil: [ ^ false ]).
	words := Set new.
	[
		self skipSpaces.
		index < anInteger ] whileTrue: [
			words add: self readWord.
			parts add: (self readConditionPart ifNil: [ ^ false ]) ].
	words ifEmpty: [ ^ parts first ].
	words size = 1 ifFalse: [ ^ false ].
	(words includes: 'and') ifTrue: [ ^ (parts includes: false) not ].
	^ (words includes: 'or') and: [ parts includes: true ]
]

{ #category : 'reading' }
HTML5StyleReader >> readRuleTo: anInteger [
	"A rule without a block goes to the end."

	| start open selector |
	start := index.
	open := self placeOf: '{' before: anInteger.
	open = anInteger ifTrue: [ ^ index := anInteger ].
	selector := self selectorsIn: (self textFrom: start to: open - 1).
	selector ifNotNil: [ stage := 2 ].
	self readBlockAt: open with: selector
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

{ #category : 'private' }
HTML5StyleReader >> readSheet: aString conditions: anArray layer: aLayer [

	self read: aString.
	conditions := anArray.
	layer := aLayer.
	selectors := declarations := nil.
	stage := 0.
	self readRulesTo: tokens size
]

{ #category : 'reading' }
HTML5StyleReader >> readSheet: aString media: aQuery [
	"Answer the rules of this sheet after those of the sheets that I read before."

	self
		readSheet: aString
		conditions: (aQuery isEmpty
				 ifTrue: [ #(  ) ]
				 ifFalse: [ { aQuery } ])
		layer: top.
	^ rules asArray
]

{ #category : 'reading - at rules' }
HTML5StyleReader >> readStatement: aName text: aString to: anInteger [
	"It has no block. In @import(...) the word is no name of a rule. A list of layers after an @import ends the place for the others."

	aName = 'import' ifTrue: [ ^ (stage < 2 and: [ (aString beginsWith: '(') not ]) ifTrue: [ self readImportTo: anInteger ] ].
	aName = 'charset' ifTrue: [ ^ self ].
	aName = 'layer' ifFalse: [ ^ stage := 2 ].
	stage = 1 ifTrue: [ stage := 2 ].
	(aString splitOn: $,) do: [ :each | layer layerNamed: each trimBoth conditions: conditions ]
]

{ #category : 'reading - values' }
HTML5StyleReader >> readValue: aString [
	"Answer an HTML5StyleValue, or nil when a var() in the text is wrong."

	self read: aString.
	^ self valueFrom: 1 to: tokens size - 1
]

{ #category : 'reading - conditions' }
HTML5StyleReader >> readWord [
	"Answer the next word in lowercase, or an empty text when there is none, and then I stay."

	| token |
	self skipSpaces.
	token := tokens at: index.
	token isIdentifier ifFalse: [ ^ '' ].
	index := index + 1.
	^ HTML5Characters lowercase: token value
]

{ #category : 'reading - values' }
HTML5StyleReader >> referenceAt: anInteger [
	"At this place is a var(). Answer the name of the variable with the value after the comma. The name must start with two signs. Answer nil when something is wrong."

	| name close |
	close := closers at: anInteger.
	index := anInteger + 1.
	self skipSpaces.
	name := tokens at: index.
	(name isIdentifier and: [ (name value beginsWith: '--') and: [ name value size > 2 ] ]) ifFalse: [ ^ nil ].
	index := index + 1.
	self skipSpaces.
	index = close ifTrue: [ ^ name value -> nil ].
	((tokens at: index) isDelimiter: $,) ifFalse: [ ^ nil ].
	^ (self valueFrom: index + 1 to: close - 1) ifNotNil: [ :value | name value -> value ]
]

{ #category : 'private' }
HTML5StyleReader >> selectorsIn: aString [
	"Answer nil for a selector that is wrong: the rule falls away."

	^ [ HTML5Selector on: aString ]
		  on: HTML5SelectorError
		  do: [ :error | error return: nil ]
]

{ #category : 'initialization' }
HTML5StyleReader >> sheets: aDictionary [
	"The texts of the sheets that an @import can name, by their addresses."

	given := aDictionary
]

{ #category : 'reading' }
HTML5StyleReader >> skipCommentStart [

	| start |
	start := (tokens at: index) start.
	[ (tokens at: index) start < (start + 4) and: [ index < tokens size ] ] whileTrue: [ index := index + 1 ]
]

{ #category : 'reading - imports' }
HTML5StyleReader >> skipSpaces [
	"The last token is the end, so I stop."

	[ (tokens at: index) type == #whitespace ] whileTrue: [ index := index + 1 ]
]

{ #category : 'reading - conditions' }
HTML5StyleReader >> supportsFunction: aName of: aString [
	"A browser knows the kinds of fonts. I take it that it knows the selectors that I know."

	aName = 'selector' ifTrue: [ ^ (self selectorsIn: aString) isNotNil ].
	^ #( 'font-tech' 'font-format' ) includes: aName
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
	"Answer the addresses of the sheets that this one imports, and that nobody gave me."

	^ unread collect: [ :each | each key ] as: Array
]

{ #category : 'accessing' }
HTML5StyleReader >> unreadDo: aBlock [
	"Evaluate the block with the address of each sheet that nobody gave me, and with the media queries around it."

	unread do: [ :each | aBlock value: each key value: each value ]
]

{ #category : 'reading - values' }
HTML5StyleReader >> valueFrom: anInteger to: anotherInteger [

	| texts references start place |
	texts := OrderedCollection new.
	references := OrderedCollection new.
	start := place := anInteger.
	[ place <= anotherInteger ] whileTrue: [
			| token |
			token := tokens at: place.
			(token type == #function and: [ (HTML5Characters lowercase: token value) = 'var' ]) ifTrue: [
					texts add: (self textFrom: start to: place - 1).
					references add: ((self referenceAt: place) ifNil: [ ^ nil ]).
					place := closers at: place.
					start := place + 1 ].
			place := place + 1 ].
	texts add: (self textFrom: start to: anotherInteger).
	^ HTML5StyleValue new
		  texts: texts references: references;
		  yourself
]
