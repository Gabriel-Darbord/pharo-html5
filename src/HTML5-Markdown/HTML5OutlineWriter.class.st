"
I write a page as text. My subclasses are `HTML5MarkdownWriter`, for programs that read Markdown, and `HTML5TextWriter`, for people.

A page goes through three steps. A builder walks the tree and makes blocks of it: paragraphs, headings, lists and so on. A speller writes the words of each of them. A printer writes the blocks under each other. No step calls itself for what is inside, so a page can be as deep as the parser makes it.

What a program chooses for both kinds of text is here: the `base` of relative addresses, and its rules.

```smalltalk
| writer page |
page := HTML5Parser parse: '<nav>Menu</nav><p>See <a href=""b.html"">b</a>'.
writer := HTML5TextWriter new.
writer base: 'https://example.org/a.html'; leaveOut: 'nav'.
(writer textOf: page) lines. ""#('See b [1]' '' '[1] https://example.org/b.html')""
```

After `textOf:`, my `losses` are the elements and attributes that the text does not show.
"
Class {
	#name : 'HTML5OutlineWriter',
	#superclass : 'Object',
	#instVars : [
		'base',
		'pageBase',
		'rules',
		'losses',
		'bullet',
		'linkStyle'
	],
	#category : 'HTML5-Markdown-Writing',
	#package : 'HTML5-Markdown',
	#tag : 'Writing'
}

{ #category : 'accessing' }
HTML5OutlineWriter >> addressOf: aString [
	"Answer the address as it stands in the text: absolute, when there is a base. A browser takes the ends of lines and the tabs out of an address."

	| address |
	address := self isFaithful
		           ifTrue: [ aString ]
		           ifFalse: [
		           (aString trimBoth: [ :each | each asInteger <= 32 ]) reject: [ :each | #( 9 10 13 ) includes: each asInteger ] ].
	^ pageBase ifNil: [ address ] ifNotNil: [ pageBase resolve: address ]
]

{ #category : 'accessing' }
HTML5OutlineWriter >> addressesOf: aString [
	"The same for the attribute srcset: addresses with a size after each, and commas between them."

	pageBase ifNil: [ ^ aString ].
	^ ', ' join: ((aString splitOn: ', ') collect: [ :each |
				   | parts |
				   parts := each substrings.
				   parts ifNotEmpty: [ parts at: 1 put: (self addressOf: parts first) ].
				   ' ' join: parts ])
]

{ #category : 'accessing' }
HTML5OutlineWriter >> base: aString [
	"Relative addresses in a page are relative to this one, which is absolute. Without it they stay as they are."

	base := aString
]

{ #category : 'private' }
HTML5OutlineWriter >> builderClass [

	^ HTML5OutlineBuilder
]

{ #category : 'accessing' }
HTML5OutlineWriter >> bullet [

	^ bullet
]

{ #category : 'private' }
HTML5OutlineWriter >> findBaseOf: aNode [
	"The element base of a page changes the address that others are relative to."

	| element address |
	pageBase := base ifNotNil: [ HTML5BaseAddress on: base ].
	aNode isDocument ifFalse: [ ^ self ].
	element := aNode querySelector: 'base[href]'.
	element ifNil: [ ^ self ].
	address := self addressOf: (element attributeAt: 'href').
	(HTML5BaseAddress on: address) in: [ :own | own isHierarchical ifTrue: [ pageBase := own ] ]
]

{ #category : 'private' }
HTML5OutlineWriter >> forgetLossesAfter: anInteger [
	"A part of the page is read once more."

	losses removeLast: losses size - anInteger
]

{ #category : 'testing' }
HTML5OutlineWriter >> indentsDescriptions [
	"Answer whether the description of a term stands more to the right than the term."

	^ false
]

{ #category : 'initialization' }
HTML5OutlineWriter >> initialize [

	super initialize.
	rules := OrderedCollection new.
	losses := OrderedCollection new
]

{ #category : 'testing' }
HTML5OutlineWriter >> isFaithful [
	"Answer whether each element and each attribute must be in the text."

	^ false
]

{ #category : 'testing' }
HTML5OutlineWriter >> isGitHub [
	"Answer whether the text can have tables and boxes of tasks."

	^ true
]

{ #category : 'testing' }
HTML5OutlineWriter >> keepsMarkup [
	"Answer whether HTML can stay in the text."

	^ false
]

{ #category : 'rules' }
HTML5OutlineWriter >> leaveOut: aSelector [
	"Write nothing for the elements that this CSS selector matches."

	self
		on: aSelector
		do: [ :element | '' ]
]

{ #category : 'accessing' }
HTML5OutlineWriter >> linkStyle [

	^ linkStyle
]

{ #category : 'private' }
HTML5OutlineWriter >> lose: anElement [

	self lose: anElement attribute: nil
]

{ #category : 'private' }
HTML5OutlineWriter >> lose: anElement attribute: aStringOrNil [

	losses add: (HTML5OutlineLoss element: anElement attribute: aStringOrNil)
]

{ #category : 'accessing' }
HTML5OutlineWriter >> losses [
	"Answer what the last text does not say, in the order of the page. An element that shows nothing because of what is in it or after it comes later than that."

	^ losses
]

{ #category : 'testing' }
HTML5OutlineWriter >> needsTextAfterBox [
	"Answer whether the box of a task means nothing when no text follows it in its line."

	^ false
]

{ #category : 'rules' }
HTML5OutlineWriter >> on: aSelector do: aBlock [
	"Write what the block answers for the elements that this CSS selector matches. It gets the element, and the text of what is in the element if it has two arguments. When it answers nil, the element is treated as if there were no rule. Of two rules for an element, the later one counts."

	rules add: (HTML5OutlineRule selector: aSelector asHTML5Selector action: aBlock)
]

{ #category : 'testing' }
HTML5OutlineWriter >> preservesSpacesInCode [

	^ false
]

{ #category : 'private' }
HTML5OutlineWriter >> printerClass [

	^ self subclassResponsibility
]

{ #category : 'private' }
HTML5OutlineWriter >> rules [

	^ rules
]

{ #category : 'testing' }
HTML5OutlineWriter >> showsImages [
	"Answer whether a reader of the text sees the images themselves, and not only the words that stand for them."

	^ true
]

{ #category : 'private' }
HTML5OutlineWriter >> spellerClass [

	^ self subclassResponsibility
]

{ #category : 'writing' }
HTML5OutlineWriter >> textOf: aNode [
	"Answer the text of the element, the fragment or the body of the document. There is no line feed at its end."

	| speller blocks |
	losses := OrderedCollection new.
	self findBaseOf: aNode.
	speller := self spellerClass for: self.
	blocks := (self builderClass for: self speller: speller) blocksOf: aNode.
	^ (self printerClass for: self) textOf: blocks and: speller definitions lines
]

{ #category : 'private' }
HTML5OutlineWriter >> textOfBlocks: aContainer [
	"Answer the text of a part of the page, for a rule."

	^ (self printerClass for: self) textOf: aContainer and: #(  )
]

{ #category : 'testing' }
HTML5OutlineWriter >> underlinesHeadings [
	"Answer whether the builder must keep the text of a heading for the form with a line under it."

	^ false
]
