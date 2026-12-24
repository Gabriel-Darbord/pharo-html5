"
I read a selector, with the grammar of https://drafts.csswg.org/selectors-4/#grammar, and answer an HTML5Selector.

```smalltalk
(HTML5SelectorParser new parse: 'UL>li:NTH-CHILD( 2n + 1 )') printString. ""'UL > li:nth-child(2n+1)'""
```

An error in the text is an HTML5SelectorError. Only `:is()` and `:where()` forgive: they keep the part that they cannot read as an HTML5InvalidSelector, which matches nothing.

I keep where I am: the depth of the functions around me, the last pseudo-element of the compound, and whether I am in a `:has()` or in a function that takes no combinators.
"
Class {
	#name : 'HTML5SelectorParser',
	#superclass : 'Object',
	#instVars : [
		'source',
		'tokens',
		'index',
		'depth',
		'namespaces',
		'pseudoElement',
		'isInHas',
		'isCompoundOnly'
	],
	#pools : [
		'HTML5Characters'
	],
	#classInstVars : [
		'functions',
		'namespaces'
	],
	#category : 'HTML5-Selectors-Parsing',
	#package : 'HTML5-Selectors',
	#tag : 'Parsing'
}

{ #category : 'private' }
HTML5SelectorParser class >> functions [
	"Answer for each pseudo-class with an argument the message that reads it."

	^ functions ifNil: [
			  functions := Dictionary new.
			  #( parseMatches: #( 'is' 'where' ) parseNot: #( 'not' ) parseHas: #( 'has' ) parseNth: #( 'nth-child' 'nth-last-child'
			        'nth-of-type' 'nth-last-of-type' ) parseLanguage: #( 'lang' ) parseDirection: #( 'dir' ) parseHeading: #( 'heading' )
			     parseHost: #( 'host' 'host-context' ) parseName: #( 'state' ) parseNames: #( 'active-view-transition-type' ) ) pairsDo: [
				  :message
				  :names | names do: [ :each | functions at: each put: message ] ].
			  functions ]
]

{ #category : 'private' }
HTML5SelectorParser class >> namespaces [
	"Answer the names that this library has for the addresses of namespaces."

	^ namespaces ifNil: [
			  namespaces := Dictionary newFromPairs:
				                #( 'http://www.w3.org/1999/xhtml' html 'http://www.w3.org/2000/svg' svg 'http://www.w3.org/1998/Math/MathML'
				                   mathml 'http://www.w3.org/1999/xlink' xlink 'http://www.w3.org/XML/1998/namespace'
				                   xml 'http://www.w3.org/2000/xmlns/' xmlns ) ]
]

{ #category : 'class initialization' }
HTML5SelectorParser class >> reset [
	"After a change of the names."

	functions := namespaces := nil
]

{ #category : 'parsing' }
HTML5SelectorParser >> argumentsOf: aBlock [
	"I am after the opening parenthesis of a function. The end of the text also closes it."

	| result |
	depth := depth + 1.
	self skipWhitespace.
	result := aBlock value.
	self skipWhitespace.
	self atListEnd ifFalse: [ self expected: 'a closing parenthesis' ].
	self next.
	depth := depth - 1.
	^ result
]

{ #category : 'parsing - attributes' }
HTML5SelectorParser >> atAttributeEnd [

	^ self peek type == #end or: [ self peek isDelimiter: $] ]
]

{ #category : 'private - tokens' }
HTML5SelectorParser >> atItemEnd [

	^ self atListEnd or: [ self peek isDelimiter: $, ]
]

{ #category : 'private - tokens' }
HTML5SelectorParser >> atListEnd [

	^ self peek type == #end or: [ depth > 0 and: [ self peek isDelimiter: $) ] ]
]

{ #category : 'parsing - pseudo-classes' }
HTML5SelectorParser >> check: aName at: anInteger [
	"After a pseudo-element, only some pseudo-classes can stand."

	pseudoElement ifNil: [ ^ self ].
	(HTML5PseudoElementSelector doesElement: pseudoElement allow: aName) ifFalse: [
		self expected: 'a pseudo-class that a pseudo-element can have' at: anInteger ]
]

{ #category : 'parsing - names' }
HTML5SelectorParser >> defaultNamespace [

	^ namespaces at: '' ifPresent: [ :address | self namespaceNamed: address ] ifAbsent: [ #any ]
]

{ #category : 'parsing' }
HTML5SelectorParser >> elementArgumentsOf: aBlock [
	"The argument is about elements, also when the function stands after a pseudo-element."

	| outer |
	outer := pseudoElement.
	pseudoElement := nil.
	^ [ self argumentsOf: aBlock ] ensure: [ pseudoElement := outer ]
]

{ #category : 'private - tokens' }
HTML5SelectorParser >> expected: aString [

	^ self expected: aString at: self peek start
]

{ #category : 'private - tokens' }
HTML5SelectorParser >> expected: aString at: anInteger [

	^ HTML5SelectorError new
		  source: source position: anInteger expected: aString;
		  signal
]

{ #category : 'parsing - names' }
HTML5SelectorParser >> inDefaultNamespace: aCompound [

	(self defaultNamespace == #any or: [ aCompound hasType ]) ifTrue: [ ^ aCompound ].
	^ HTML5CompoundSelector parts: { (HTML5TypeSelector impliedIn: self defaultNamespace) } , aCompound parts
]

{ #category : 'initialization' }
HTML5SelectorParser >> initialize [

	super initialize.
	namespaces := Dictionary new.
	depth := 0.
	isInHas := isCompoundOnly := false
]

{ #category : 'testing' }
HTML5SelectorParser >> isNameOrAsterisk: aToken [

	^ aToken isIdentifier or: [ aToken isDelimiter: $* ]
]

{ #category : 'testing' }
HTML5SelectorParser >> isState: aName [

	^ (HTML5StateSelector named: aName) isNotNil or: [ HTML5BrowserStateSelector names includes: aName ]
]

{ #category : 'parsing - An+B' }
HTML5SelectorParser >> isStepUnit: aString [
	"n, n- or n with a negative number"

	(aString beginsWith: 'n') ifFalse: [ ^ false ].
	^ aString size = 1 or: [
		  aString second = $- and: [ (3 to: aString size) allSatisfy: [ :each | (aString at: each) between: $0 and: $9 ] ] ]
]

{ #category : 'parsing' }
HTML5SelectorParser >> listOf: aBlock [
	"Answer what the block answers for each item of a list with commas, up to the end of the list."

	| items |
	items := OrderedCollection new.
	[
		self skipWhitespace.
		items add: aBlock value.
		self skipWhitespace.
		self atItemEnd ifFalse: [ self expected: 'a comma or the end' ].
		self atListEnd ] whileFalse: [ self next ].
	^ items asArray
]

{ #category : 'parsing - names' }
HTML5SelectorParser >> namespaceNamed: anAddress [

	anAddress isEmpty ifTrue: [ ^ nil ].
	^ self class namespaces at: anAddress ifAbsent: [ anAddress asSymbol ]
]

{ #category : 'parsing - names' }
HTML5SelectorParser >> namespaceOf: aPrefix at: anInteger [
	"Answer the name that elements and attributes of this library have for the namespace, #any, or nil for no namespace."

	aPrefix isEmpty ifTrue: [ ^ nil ].
	aPrefix = '*' ifTrue: [ ^ #any ].
	^ self namespaceNamed: (namespaces at: aPrefix ifAbsent: [ self expected: 'a prefix that is declared' at: anInteger ])
]

{ #category : 'accessing' }
HTML5SelectorParser >> namespaces: aDictionary [
	"The keys are the prefixes that the selector may use, the values are the addresses of the namespaces. The key '' is for the names without a prefix."

	namespaces := aDictionary
]

{ #category : 'private - tokens' }
HTML5SelectorParser >> next [
	"Answer the token, and go on. The end stays the end."

	| token |
	token := self peek.
	index < tokens size ifTrue: [ index := index + 1 ].
	^ token
]

{ #category : 'private - tokens' }
HTML5SelectorParser >> nextIdentifier [

	self peek isIdentifier ifFalse: [ self expected: 'a name' ].
	^ self next value
]

{ #category : 'parsing - An+B' }
HTML5SelectorParser >> nextSign [
	"Answer 1, -1 or nil."

	(self peek isDelimiter: $+) ifTrue: [
			self next.
			^ 1 ].
	(self peek isDelimiter: $-) ifTrue: [
			self next.
			^ -1 ].
	^ nil
]

{ #category : 'parsing - An+B' }
HTML5SelectorParser >> offsetAfter: aString [
	"The text is what isStepUnit: allows."

	| before sign |
	aString size > 2 ifTrue: [ ^ aString allButFirst asInteger ].
	before := index.
	self skipWhitespace.
	sign := aString size = 2 ifTrue: [ -1 ].
	(sign isNil and: [ self peek isInteger and: [ self peek isMarked ] ]) ifTrue: [ ^ self next value ].
	sign ifNil: [ sign := self nextSign ].
	sign ifNil: [
			index := before.
			^ 0 ].
	self skipWhitespace.
	(self peek isInteger and: [ self peek isMarked not ]) ifFalse: [ self expected: 'a whole number without a sign' ].
	^ self next value * sign
]

{ #category : 'parsing' }
HTML5SelectorParser >> parse: aString [

	source := aString.
	tokens := (HTML5SelectorTokenizer on: aString) tokens.
	index := 1.
	^ HTML5Selector alternatives: (self listOf: [ self parseComplex ])
]

{ #category : 'parsing - An+B' }
HTML5SelectorParser >> parseAnPlusBFor: anNthSelector [
	"The tokens of a text such as 2n-1 depend on its spaces and signs: this is one token, and 2n + 1 has three."

	| step |
	self peek isInteger ifTrue: [ ^ anNthSelector step: 0 offset: self next value ].
	self peek isIdentifier ifTrue: [
			(#( 'even' 'odd' ) indexOf: (HTML5Characters lowercase: self peek value)) in: [ :found |
					found > 0 ifTrue: [
							self next.
							^ anNthSelector step: 2 offset: found - 1 ] ] ].
	step := self parseStep.
	(step isNotNil and: [ self isStepUnit: step value ]) ifFalse: [ self expected: 'a number, even, odd or a text such as 2n + 1' ].
	self next.
	anNthSelector step: step key offset: (self offsetAfter: step value)
]

{ #category : 'parsing - attributes' }
HTML5SelectorParser >> parseAttribute [
	"I am after the opening bracket."

	| start prefix attribute |
	self skipWhitespace.
	start := self peek start.
	prefix := self parsePrefix.
	attribute := HTML5AttributeSelector new.
	attribute
		name: self nextIdentifier
		prefix: (prefix = '' ifFalse: [ prefix ])
		namespace: (prefix ifNotNil: [ self namespaceOf: prefix at: start ]).
	self skipWhitespace.
	self atAttributeEnd ifFalse: [
			attribute operator: self parseOperator.
			self skipWhitespace.
			attribute value: self parseAttributeValue flag: self parseFlag ].
	self atAttributeEnd ifFalse: [ self expected: 'a closing bracket' ].
	self next.
	^ attribute
]

{ #category : 'parsing - attributes' }
HTML5SelectorParser >> parseAttributeValue [

	(self peek isIdentifier or: [ self peek type == #string ]) ifFalse: [ self expected: 'a name or a string' ].
	^ self next value
]

{ #category : 'parsing' }
HTML5SelectorParser >> parseCombinator [
	"Answer nil when no compound follows."

	| hasSpace |
	hasSpace := self skipWhitespace.
	self parseCombinatorSign ifNotNil: [ :combinator | ^ combinator ].
	(hasSpace and: [ self atItemEnd not ]) ifFalse: [ ^ nil ].
	^ HTML5DescendantCombinator new
]

{ #category : 'parsing' }
HTML5SelectorParser >> parseCombinatorSign [

	| combinator |
	self peek type == #delimiter ifFalse: [ ^ nil ].
	combinator := HTML5Combinator signed: self peek value.
	combinator ifNil: [ ^ nil ].
	self next.
	self skipWhitespace.
	^ combinator
]

{ #category : 'parsing' }
HTML5SelectorParser >> parseComplex [

	^ self parseComplexIsInner: false
]

{ #category : 'parsing' }
HTML5SelectorParser >> parseComplexIsInner: aBoolean [
	"The last compound says which elements match. When it has no name, it is in the default namespace, but not directly in :is(), :where() and :not(). The other compounds always are."

	| compounds combinators |
	compounds := OrderedCollection with: self parseCompound.
	combinators := OrderedCollection new.
	[
		| place |
		place := self peek start.
		self parseCombinator ifNil: [ false ] ifNotNil: [ :combinator |
				isCompoundOnly ifTrue: [ self expected: 'a selector without combinators' at: place ].
				(pseudoElement isNotNil or: [ compounds last hasPseudoElement ]) ifTrue: [
					self expected: 'the end after a pseudo-element' at: place ].
				combinators add: combinator.
				compounds add: self parseCompound.
				true ] ] whileTrue.
	^ HTML5ComplexSelector
		  compounds: (compounds collectWithIndex: [ :each :number |
					   (aBoolean and: [ number = compounds size ])
						   ifTrue: [ each ]
						   ifFalse: [ self inDefaultNamespace: each ] ]) asArray
		  combinators: combinators asArray
]

{ #category : 'parsing' }
HTML5SelectorParser >> parseCompound [

	| parts outer |
	outer := pseudoElement.
	parts := OrderedCollection new.
	pseudoElement ifNil: [ self parseType ifNotNil: [ :type | parts add: type ] ].
	[
		self parseSimple ifNil: [ false ] ifNotNil: [ :part |
				parts add: part.
				true ] ] whileTrue.
	pseudoElement := outer.
	parts isEmpty ifTrue: [ self expected: 'a selector' ].
	^ HTML5CompoundSelector parts: parts asArray
]

{ #category : 'parsing - pseudo-classes' }
HTML5SelectorParser >> parseDirection: aName [

	^ HTML5DirectionSelector direction: (self argumentsOf: [ self nextIdentifier ])
]

{ #category : 'parsing - pseudo-elements' }
HTML5SelectorParser >> parseElementArgument: aName [

	(#( 'slotted' 'cue' 'cue-region' ) includes: aName) ifTrue: [ ^ self parseOneCompound ].
	aName = 'part' ifTrue: [
			^ String streamContents: [ :stream |
					  [
						  HTML5SelectorPart printIdentifier: self nextIdentifier on: stream.
						  self skipWhitespace.
						  self atListEnd ] whileFalse: [ stream space ] ] ].
	(self peek isDelimiter: $*) ifTrue: [
			self next.
			^ '*' ].
	^ String streamContents: [ :stream | HTML5SelectorPart printIdentifier: self nextIdentifier on: stream ]
]

{ #category : 'parsing - attributes' }
HTML5SelectorParser >> parseFlag [
	"Answer 'i', 's' or nil."

	| flag |
	self skipWhitespace.
	self peek isIdentifier ifFalse: [ ^ nil ].
	flag := HTML5Characters lowercase: self peek value.
	(#( 'i' 's' ) includes: flag) ifFalse: [ self expected: 'i, s or a closing bracket' ].
	self next.
	self skipWhitespace.
	^ flag
]

{ #category : 'parsing - forgiving' }
HTML5SelectorParser >> parseForgiving [
	"Answer an HTML5InvalidSelector for an item that is no selector. The text that I leave out must still have pairs of parentheses."

	| before |
	before := {
		          index.
		          depth.
		          pseudoElement.
		          isInHas.
		          isCompoundOnly }.
	^ ([
		   | complex |
		   complex := self parseComplexIsInner: true.
		   self skipWhitespace.
		   self atItemEnd ifFalse: [ self expected: 'a comma or the end' ].
		   complex ]
		   on: HTML5SelectorError
		   do: [
				   index := before first.
				   depth := before second.
				   pseudoElement := before third.
				   isInHas := before fourth.
				   isCompoundOnly := before fifth.
				   nil ]) ifNil: [ self skipInvalid ]
]

{ #category : 'parsing' }
HTML5SelectorParser >> parseFunction: aName at: anInteger [

	| selector |
	self check: aName , '()' at: anInteger.
	(isInHas and: [ aName = 'has' ]) ifTrue: [ self expected: 'no :has() in another one' at: anInteger ].
	selector := self class functions at: aName ifAbsent: [
			            self
				            expected: ((self isState: aName)
						             ifTrue: [ 'no parentheses after this pseudo-class' ]
						             ifFalse: [ 'a pseudo-class of the standard' ])
				            at: anInteger ].
	^ self perform: selector with: aName
]

{ #category : 'parsing' }
HTML5SelectorParser >> parseHas: aName [

	| relatives |
	isInHas := true.
	relatives := [ self elementArgumentsOf: [ self listOf: [ self parseRelative ] ] ] ensure: [ isInHas := false ].
	^ HTML5HasSelector relatives: relatives
]

{ #category : 'parsing - pseudo-classes' }
HTML5SelectorParser >> parseHeading: aName [

	^ HTML5HeadingSelector levels: (self argumentsOf: [
				   self listOf: [
						   self peek isInteger ifFalse: [ self expected: 'a whole number' ].
						   self next value ] ])
]

{ #category : 'parsing - pseudo-classes' }
HTML5SelectorParser >> parseHost: aName [

	^ HTML5BrowserStateSelector named: aName argument: (self elementArgumentsOf: [ self parseOneCompound ])
]

{ #category : 'parsing' }
HTML5SelectorParser >> parseId [

	self refusePseudoElement.
	self peek isMarked ifFalse: [ self expected: 'an id that does not start with a digit' ].
	^ HTML5IdSelector id: self next value
]

{ #category : 'parsing - pseudo-classes' }
HTML5SelectorParser >> parseLanguage: aName [

	^ HTML5LanguageSelector ranges: (self elementArgumentsOf: [
				   self listOf: [
						   | isString |
						   isString := self peek type == #string.
						   (isString or: [ self peek isIdentifier ]) ifFalse: [ self expected: 'a language' ].
						   self next value -> isString ] ])
]

{ #category : 'parsing - pseudo-classes' }
HTML5SelectorParser >> parseMatches: aName [

	^ HTML5MatchesSelector
		  named: aName
		  selector: (self argumentsOf: [ HTML5Selector alternatives: (self listOf: [ self parseForgiving ]) ])
]

{ #category : 'parsing - pseudo-classes' }
HTML5SelectorParser >> parseName: aName [

	^ HTML5BrowserStateSelector named: aName argument: (self argumentsOf: [ { self nextIdentifier } ])
]

{ #category : 'parsing - pseudo-classes' }
HTML5SelectorParser >> parseNames: aName [

	^ HTML5BrowserStateSelector named: aName argument: (self argumentsOf: [ self listOf: [ self nextIdentifier ] ])
]

{ #category : 'parsing - pseudo-classes' }
HTML5SelectorParser >> parseNot: aName [

	^ HTML5NotSelector
		  named: aName
		  selector: (self argumentsOf: [ HTML5Selector alternatives: (self listOf: [ self parseComplexIsInner: true ]) ])
]

{ #category : 'parsing - pseudo-classes' }
HTML5SelectorParser >> parseNth: aName [

	| nth |
	nth := HTML5NthSelector named: aName.
	self elementArgumentsOf: [
			self parseAnPlusBFor: nth.
			self skipWhitespace.
			(self atListEnd or: [ nth isOfType ]) ifFalse: [ nth selector: self parseOfSelector ] ].
	^ nth
]

{ #category : 'parsing - pseudo-classes' }
HTML5SelectorParser >> parseOfSelector [

	(self peek isIdentifier and: [ (HTML5Characters lowercase: self peek value) = 'of' ]) ifFalse: [
		self expected: 'of or a closing parenthesis' ].
	self next.
	^ HTML5Selector alternatives: (self listOf: [ self parseComplex ])
]

{ #category : 'parsing - pseudo-classes' }
HTML5SelectorParser >> parseOneCompound [

	| outer |
	outer := isCompoundOnly.
	isCompoundOnly := true.
	^ [ self parseCompound ] ensure: [ isCompoundOnly := outer ]
]

{ #category : 'parsing - attributes' }
HTML5SelectorParser >> parseOperator [

	| sign |
	self peek type == #delimiter ifFalse: [ self expected: 'an operator such as =' ].
	(self peek isDelimiter: $=) ifTrue: [
			self next.
			^ #= ].
	(('~|^$*' includes: self peek value) and: [ self peekNext isDelimiter: $= ]) ifFalse: [ self expected: 'an operator such as =' ].
	sign := self next value.
	self next.
	^ (sign asString , '=') asSymbol
]

{ #category : 'parsing - names' }
HTML5SelectorParser >> parsePrefix [
	"Answer the prefix without its bar, '' for a bar without a prefix, or nil when there is no bar."

	| prefix |
	(self peek isDelimiter: $|) ifTrue: [
			self next.
			^ '' ].
	((self isNameOrAsterisk: self peek) and: [ self peekNext isDelimiter: $| ]) ifFalse: [ ^ nil ].
	"In [a|=b] the bar belongs to the operator."
	(self isNameOrAsterisk: (tokens at: index + 2)) ifFalse: [ ^ nil ].
	prefix := self next value asString.
	self next.
	^ prefix
]

{ #category : 'parsing - pseudo-classes' }
HTML5SelectorParser >> parsePseudo [

	| start isElement token name |
	start := self next start.
	isElement := self peek isDelimiter: $:.
	isElement ifTrue: [ self next ].
	token := self peek.
	(token isIdentifier or: [ token type == #function ]) ifFalse: [ self expected: 'a name' ].
	self next.
	name := HTML5Characters lowercase: token value.
	(isElement or: [ token isIdentifier and: [ #( 'before' 'after' 'first-line' 'first-letter' ) includes: name ] ]) ifTrue: [
		^ self parsePseudoElement: name isFunction: token type == #function at: start ].
	^ token isIdentifier
		  ifTrue: [ self stateNamed: name at: start ]
		  ifFalse: [ self parseFunction: name at: start ]
]

{ #category : 'parsing - pseudo-elements' }
HTML5SelectorParser >> parsePseudoElement: aName isFunction: aBoolean at: anInteger [

	| argument |
	depth > 0 ifTrue: [ self expected: 'no pseudo-element in a function' at: anInteger ].
	(HTML5PseudoElementSelector isElement: aName function: aBoolean after: pseudoElement) ifFalse: [
		self expected: 'a pseudo-element of the standard' at: anInteger ].
	argument := aBoolean ifTrue: [ self elementArgumentsOf: [ self parseElementArgument: aName ] ].
	pseudoElement := aName.
	^ HTML5PseudoElementSelector named: aName argument: argument
]

{ #category : 'parsing - pseudo-classes' }
HTML5SelectorParser >> parseRelative [

	| lead |
	lead := self parseCombinatorSign ifNil: [ HTML5DescendantCombinator new ].
	^ HTML5RelativeSelector lead: lead complex: self parseComplex
]

{ #category : 'parsing' }
HTML5SelectorParser >> parseSimple [
	"Answer the next part of a compound, or nil when it ends here."

	| token |
	token := self peek.
	token type == #hash ifTrue: [ ^ self parseId ].
	token type == #delimiter ifFalse: [ ^ nil ].
	token value = $: ifTrue: [ ^ self parsePseudo ].
	token value = $. ifTrue: [
			self refusePseudoElement.
			self next.
			^ HTML5ClassSelector named: self nextIdentifier ].
	token value = $[ ifTrue: [
			self refusePseudoElement.
			self next.
			^ self parseAttribute ].
	^ nil
]

{ #category : 'parsing - An+B' }
HTML5SelectorParser >> parseStep [
	"Answer the number before the n, with the text that starts with this n. Answer nil when there is no such text. The token stays the next one."

	| hasPlus token name |
	hasPlus := self peek isDelimiter: $+.
	(hasPlus and: [ self peekNext isIdentifier ]) ifTrue: [ self next ].
	token := self peek.
	token type == #dimension ifTrue: [
		^ token value key ifNotNil: [ :step | step -> (HTML5Characters lowercase: token value value) ] ].
	token isIdentifier ifFalse: [ ^ nil ].
	name := HTML5Characters lowercase: token value.
	^ (hasPlus not and: [ name beginsWith: '-' ])
		  ifTrue: [ -1 -> name allButFirst ]
		  ifFalse: [ 1 -> name ]
]

{ #category : 'parsing - names' }
HTML5SelectorParser >> parseType [
	"Answer nil when no name and no asterisk is here."

	| prefix start name |
	start := self peek.
	prefix := self parsePrefix.
	(prefix isNil and: [ (self isNameOrAsterisk: self peek) not ]) ifTrue: [ ^ nil ].
	name := (self peek isDelimiter: $*)
		        ifTrue: [
				        self next.
				        nil ]
		        ifFalse: [ self nextIdentifier ].
	^ self typeNamed: name prefix: prefix at: start start
]

{ #category : 'private - tokens' }
HTML5SelectorParser >> peek [

	^ tokens at: index
]

{ #category : 'private - tokens' }
HTML5SelectorParser >> peekNext [

	^ tokens at: (index + 1 min: tokens size)
]

{ #category : 'parsing' }
HTML5SelectorParser >> refusePseudoElement [

	pseudoElement ifNotNil: [ self expected: 'a pseudo-class or the end after a pseudo-element' ]
]

{ #category : 'parsing - forgiving' }
HTML5SelectorParser >> skipBlock [
	"Go over a token, with all up to the sign that closes it. Answer where that ends."

	| closers stop |
	closers := OrderedCollection new.
	[
		self skipTokenIn: closers.
		stop := (tokens at: index - 1) stop.
		closers isEmpty or: [ self peek type == #end ] ] whileFalse.
	^ stop
]

{ #category : 'parsing - forgiving' }
HTML5SelectorParser >> skipInvalid [

	| start stop |
	start := self peek start.
	stop := start - 1.
	[ self atItemEnd ] whileFalse: [
			self peek type == #whitespace
				ifTrue: [ self next ]
				ifFalse: [ stop := self skipBlock ] ].
	^ HTML5InvalidSelector text: (source copyFrom: start to: stop)
]

{ #category : 'parsing - forgiving' }
HTML5SelectorParser >> skipTokenIn: anOrderedCollection [
	"The collection has the signs that must still close what is open."

	| token |
	token := self peek.
	(token isBad or: [
		 token isClosing and: [ anOrderedCollection isEmpty or: [ (token isDelimiter: anOrderedCollection last) not ] ] ]) ifTrue: [
		self expected: 'pairs of parentheses and quotes' ].
	token isClosing ifTrue: [ anOrderedCollection removeLast ].
	token closingCharacter ifNotNil: [ :closer | anOrderedCollection addLast: closer ].
	self next
]

{ #category : 'private - tokens' }
HTML5SelectorParser >> skipWhitespace [
	"Answer whether there was some."

	| found |
	found := false.
	[ self peek type == #whitespace ] whileTrue: [
			found := true.
			self next ].
	^ found
]

{ #category : 'parsing - pseudo-classes' }
HTML5SelectorParser >> stateNamed: aName at: anInteger [
	"Those of a browser are right too, but they match nothing."

	self check: aName at: anInteger.
	(self isState: aName) ifFalse: [
			(self class functions includesKey: aName) ifTrue: [ self expected: 'an opening parenthesis' ].
			self expected: 'a pseudo-class of the standard' at: anInteger ].
	^ (HTML5StateSelector named: aName) ifNil: [ HTML5BrowserStateSelector named: aName ]
]

{ #category : 'parsing - names' }
HTML5SelectorParser >> typeNamed: aString prefix: aPrefix at: anInteger [

	| default namespace |
	default := self defaultNamespace.
	namespace := aPrefix ifNil: [ default ] ifNotNil: [ self namespaceOf: aPrefix at: anInteger ].
	^ HTML5TypeSelector new
		  name: aString prefix: (namespace == default ifFalse: [ aPrefix ]) namespace: namespace;
		  yourself
]
