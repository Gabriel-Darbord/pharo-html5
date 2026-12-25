"
I go once through the body, before the points are given, and leave what cannot be a part of an article: hidden elements, dialogs, elements with unlikely names or roles, empty boxes, the heading that repeats the title of the page, and the element with the name of the author, which I remember.

I also give the page the paragraphs that it should have. Many pages put their text in `div` elements. A line of text in a `div` that has other things becomes a paragraph of its own, and a `div` with nothing but text becomes a paragraph.

`scored` has at the end the elements whose text gives points to the elements around them.

```smalltalk
| page attempt sifter |
page := HTML5Parser parse: '<div hidden>Secret</div><div>Some <b>text</b><ul><li>Item</ul>More</div>'.
attempt := HTML5ArticleAttempt in: (HTML5ArticleSearch in: page for: HTML5ArticleReader new).
attempt prepare.
sifter := HTML5ArticleSifter in: attempt.
sifter sift: attempt body.
attempt body html. ""'<body><div><p>Some <b>text</b></p><ul><li>Item</li></ul><p>More</p></div></body>'""
```
"
Class {
	#name : 'HTML5ArticleSifter',
	#superclass : 'HTML5ArticleStep',
	#instVars : [
		'body',
		'scored',
		'looksForTitle',
		'visibility',
		'comparedAround'
	],
	#category : 'HTML5-Article-Steps',
	#package : 'HTML5-Article',
	#tag : 'Steps'
}

{ #category : 'private - leaving' }
HTML5ArticleSifter >> hasUnlikelyName: anElement [
	"A cell of a table and a word of a program can have any name, and a link is judged with the text around it."

	^ (attempt names isUnlikely: anElement) and: [
		  ((anElement isHTMLNamed: #a) or: [ (anElement isCloselyInside: #table) or: [ anElement isCloselyInside: #code ] ]) not ]
]

{ #category : 'private - leaving' }
HTML5ArticleSifter >> hasUnlikelyRole: anElement [

	^ #( 'menu' 'menubar' 'complementary' 'navigation' 'alert' 'alertdialog' 'dialog' ) includes: (anElement attributeAt: 'role')
]

{ #category : 'initialization' }
HTML5ArticleSifter >> initialize [

	super initialize.
	visibility := HTML5ArticleVisibility new.
	scored := OrderedCollection new.
	comparedAround := IdentityDictionary new.
	looksForTitle := true
]

{ #category : 'private - leaving' }
HTML5ArticleSifter >> isDialog: anElement [

	^ (anElement attributeAt: 'aria-modal') = 'true' and: [ (anElement attributeAt: 'role') = 'dialog' ]
]

{ #category : 'private - leaving' }
HTML5ArticleSifter >> isTopHeading: anElement [

	^ (anElement isHTMLNamed: #h1) or: [ anElement isHTMLNamed: #h2 ]
]

{ #category : 'private - paragraphs' }
HTML5ArticleSifter >> makeParagraphFrom: aNode in: aDiv [
	"Put the node and those after it that can be in the same line of text into a paragraph. Answer the node after them."

	| paragraph node next |
	paragraph := HTML5ArticleElement named: 'p'.
	node := aNode.
	[ node isNotNil and: [ node isPhrasing ] ] whileTrue: [
			next := node nextSibling.
			paragraph moveNode: node before: nil.
			node := next ].
	[ paragraph hasChildren and: [ paragraph firstChild isSpace ] ] whileTrue: [ paragraph firstChild remove ].
	[ paragraph hasChildren and: [ paragraph lastChild isSpace ] ] whileTrue: [ paragraph lastChild remove ].
	paragraph hasChildren ifTrue: [ aDiv link: paragraph before: node ].
	^ node
]

{ #category : 'private - leaving' }
HTML5ArticleSifter >> mostHeadingsAround [
	"The text of a heading is a part of that of each heading around it. With a limit it is read only so many times. No page needs headings that deep in each other."

	^ 5
]

{ #category : 'private - leaving' }
HTML5ArticleSifter >> noteCompared: aHeading [
	"Count for each heading in this one how many headings around it were compared with the title."

	aHeading elementsDo: [ :each |
		(self isTopHeading: each) ifTrue: [ comparedAround at: each put: (comparedAround at: each ifAbsent: [ 0 ]) + 1 ] ]
]

{ #category : 'private - leaving' }
HTML5ArticleSifter >> reasonToLeave: anElement [
	"Answer nil for an element that stays."

	(visibility isHidden: anElement) ifTrue: [ ^ 'It is hidden.' ].
	(self isDialog: anElement) ifTrue: [ ^ 'It is a dialog over the page.' ].
	(self takesAuthorFrom: anElement) ifTrue: [ ^ 'It has the name of the author.' ].
	(self repeatsTitle: anElement) ifTrue: [ ^ 'It repeats the title.' ].
	(attempt leavesUnlikelyNames and: [ (attempt names isAboutFootnotes: anElement) not ]) ifTrue: [
			(self hasUnlikelyName: anElement) ifTrue: [ ^ 'Its class or its id is that of something beside an article.' ].
			(self hasUnlikelyRole: anElement) ifTrue: [ ^ 'Its role is that of something beside an article.' ] ].
	(anElement kind isLeftWhenEmpty and: [ anElement isWithoutContent ]) ifTrue: [ ^ 'It is empty.' ].
	^ nil
]

{ #category : 'private - leaving' }
HTML5ArticleSifter >> repeatsTitle: anElement [
	"The page can have the title again later, as the heading of a section. So only the first such heading is left. A heading much longer than the title does not repeat it."

	looksForTitle ifFalse: [ ^ false ].
	(self isTopHeading: anElement) ifFalse: [ ^ false ].
	(anElement measure textLength between: 1 and: attempt title size * 4) ifFalse: [ ^ false ].
	(comparedAround at: anElement ifAbsent: [ 0 ]) >= self mostHeadingsAround ifTrue: [ ^ false ].
	(attempt titleWords areRepeatedIn: anElement text) ifFalse: [
			self noteCompared: anElement.
			^ false ].
	looksForTitle := false.
	^ true
]

{ #category : 'accessing' }
HTML5ArticleSifter >> scored [

	^ scored
]

{ #category : 'private - paragraphs' }
HTML5ArticleSifter >> settle: aDiv [
	"Answer the element that takes the place of the div, which is mostly the div. One with footnotes stays, because its name says what it is."

	| node only |
	node := aDiv firstChild.
	[ node isNil ] whileFalse: [
			node := node isPhrasing
				        ifTrue: [ self makeParagraphFrom: node in: aDiv ]
				        ifFalse: [ node nextSibling ] ].
	only := aDiv onlyChildNamed: #p.
	(only isNotNil and: [ aDiv linkDensity < (1 / 4) and: [ (attempt names isAboutFootnotes: aDiv) not ] ]) ifTrue: [
			aDiv replaceWith: only.
			only original ifNil: [ only original: aDiv original ].
			^ scored addLast: only ].
	aDiv measure hasBlock ifFalse: [
			aDiv rename: 'p'.
			scored addLast: aDiv ].
	^ aDiv
]

{ #category : 'running' }
HTML5ArticleSifter >> sift: anElement [

	| element |
	body := anElement.
	element := body nextElementInside: body.
	[ element isNil ] whileFalse: [ element := self visit: element ]
]

{ #category : 'private - leaving' }
HTML5ArticleSifter >> takesAuthorFrom: anElement [
	"Answer whether the element is the line with the author, when the page has not said who it is. The search remembers the name and the line, for the next attempts."

	(attempt isAuthorLine: anElement) ifTrue: [ ^ true ].
	attempt needsAuthor ifFalse: [ ^ false ].
	(attempt names isAboutAuthor: anElement) ifFalse: [ ^ false ].
	(anElement measure trimmedLength between: 1 and: 99) ifFalse: [ ^ false ].
	attempt
		author: ((anElement firstElementSelect: [ :each |
				  ((each attributeAt: 'itemprop') ifNil: [ '' ] ifNotNil: [ :property | property ]) includesSubstring: 'name' ]) ifNil: [
				 anElement ]) lineOfText
		in: anElement.
	^ true
]

{ #category : 'private' }
HTML5ArticleSifter >> visit: anElement [
	"Answer the next element to visit."

	| next element |
	(self reasonToLeave: anElement) ifNotNil: [ :reason |
			next := anElement nextElementAfterMyTreeInside: body.
			self drop: anElement because: reason.
			^ next ].
	anElement kind isScored ifTrue: [ scored addLast: anElement ].
	element := (anElement isHTMLNamed: #div)
		           ifTrue: [ self settle: anElement ]
		           ifFalse: [ anElement ].
	^ element nextElementInside: body
]
