"
I leave what is inside the best element and does not belong to the text: forms and their controls, footers, asides, buttons to share the page, embedded pages, lists of links. Videos stay when they come from a place that the program allows. Footnotes stay wherever they are, also in an aside or a footer, because the text has links to them.

I keep tables of data and all that is in them. `HTML5ArticleTables` tells them from tables that only lay out the page. A cell of such a table goes when it holds a menu.

At the end I remove what the cleaning made empty, and make a paragraph or a `div` of a table with a single cell. An article has its title outside of its text, so an `h1` becomes an `h2`.

```smalltalk
| content |
content := HTML5ArticleElement copyOf: (HTML5Parser parse: '<h1>Part</h1><p>Text<footer>Us</footer><p style=color:red>') body.
(HTML5ArticleCleaner in: (HTML5ArticleAttempt new names: HTML5ArticleNames new)) clean: content.
content html. ""'<body><h2>Part</h2><p>Text</p></body>'""
```
"
Class {
	#name : 'HTML5ArticleCleaner',
	#superclass : 'HTML5ArticleStep',
	#instVars : [
		'content',
		'footnotes',
		'aroundFootnotes'
	],
	#category : 'HTML5-Article-Steps',
	#package : 'HTML5-Article',
	#tag : 'Steps'
}

{ #category : 'private' }
HTML5ArticleCleaner >> cellsWithoutTable [
	"When a table was there for the layout of the page, a part of it can be the best element, and is a div now. One of its cells can hold a menu."

	| cells waiting |
	cells := OrderedCollection new.
	waiting := content childElements asOrderedCollection.
	[ waiting isEmpty ] whileFalse: [
			waiting removeLast childElements do: [ :each |
					(each isHTMLNamed: #td) ifTrue: [ cells addLast: each ].
					((each isHTMLNamed: #tbody) or: [ each isHTMLNamed: #tr ]) ifTrue: [ waiting addLast: each ] ] ].
	^ cells
]

{ #category : 'running' }
HTML5ArticleCleaner >> clean: anElement [
	"The order matters: what goes early does not count any more for what comes later."

	content := anElement.
	self removeStyles.
	HTML5ArticleTables new markIn: content.
	HTML5ArticleImages new repairIn: content.
	self findFootnotes.
	self judgeNamed: #( form ).
	self judgeNamed: #( fieldset ).
	self dropEmbeds: #( object embed ).
	self dropNamed: #( link ) because: 'It is something beside the text.'.
	self dropBesideText.
	self dropSharing.
	self dropEmbeds: #( iframe ).
	self dropNamed: #( input textarea select button ) because: 'It is a control of a form.'.
	self dropHeadings.
	#( table ul div ) do: [ :each | self judgeNamed: { each } ].
	self judge: self cellsWithoutTable.
	(content elementsNamedAnyOf: #( h1 )) do: [ :each | each rename: 'h2' ].
	self removeEmptyParagraphs.
	self removeBreaksBeforeParagraphs.
	(content elementsNamedAnyOf: #( table )) do: [ :each | self unwrapSingleCellOf: each ]
]

{ #category : 'private' }
HTML5ArticleCleaner >> dropBesideText [
	"Some pages have their footnotes in an aside or in the footer of the article."

	(content elementsNamedAnyOf: #( footer aside )) do: [ :each |
			((footnotes includes: each) or: [ aroundFootnotes includes: each ]) ifFalse: [
				self drop: each because: 'It is something beside the text.' ] ]
]

{ #category : 'private' }
HTML5ArticleCleaner >> dropEmbeds: anArray [

	(content elementsNamedAnyOf: anArray) do: [ :each |
		each isVideo ifFalse: [ self drop: each because: 'It is embedded from a place that is not allowed.' ] ]
]

{ #category : 'private' }
HTML5ArticleCleaner >> dropHeadings [

	(content elementsNamedAnyOf: #( h1 h2 )) do: [ :each |
		(attempt weightOf: each) < 0 ifTrue: [ self drop: each because: 'Its class or its id is that of something beside an article.' ] ]
]

{ #category : 'private' }
HTML5ArticleCleaner >> dropNamed: anArray because: aString [

	self dropAll: (content elementsNamedAnyOf: anArray) because: aString
]

{ #category : 'private' }
HTML5ArticleCleaner >> dropSharing [
	"The elements that were taken stay whatever their names are, and so does one with a long text."

	content childElements do: [ :top |
			| element |
			element := top nextElementInside: top.
			[ element isNil ] whileFalse: [ element := self visitForSharing: element in: top ] ]
]

{ #category : 'private' }
HTML5ArticleCleaner >> findFootnotes [
	"The elements in a footnote belong to it."

	footnotes := IdentitySet new.
	aroundFootnotes := IdentitySet new.
	content elementsDo: [ :each |
			(footnotes includes: each parent)
				ifTrue: [ footnotes add: each ]
				ifFalse: [
						(attempt names isAboutFootnotes: each) ifTrue: [
								| node |
								footnotes add: each.
								node := each parent.
								[ node isNil or: [ aroundFootnotes includes: node ] ] whileFalse: [
										aroundFootnotes add: node.
										node := node parent ] ] ] ]
]

{ #category : 'private' }
HTML5ArticleCleaner >> judge: aCollection [
	"From the last to the first, so that an element is judged without what was left inside it. Footnotes stay, because the text has links to them."

	attempt cleansByCounts ifFalse: [ ^ self ].
	aCollection reverseDo: [ :each |
			(footnotes includes: each) ifFalse: [
				(HTML5ArticleSuspicion on: each weight: (attempt weightOf: each)) reason ifNotNil: [ :reason |
					self drop: each because: reason ] ] ]
]

{ #category : 'private' }
HTML5ArticleCleaner >> judgeNamed: anArray [

	self judge: (content elementsNamedAnyOf: anArray)
]

{ #category : 'private' }
HTML5ArticleCleaner >> removeBreaksBeforeParagraphs [

	(content elementsNamedAnyOf: #( br )) do: [ :each |
			| next |
			next := each nextSibling.
			[ next isNotNil and: [ next isText and: [ next isBlank ] ] ] whileTrue: [ next := next nextSibling ].
			(next isNotNil and: [ next isElement and: [ next isHTMLNamed: #p ] ]) ifTrue: [ each remove ] ]
]

{ #category : 'private' }
HTML5ArticleCleaner >> removeEmptyParagraphs [

	(content elementsNamedAnyOf: #( p )) reverseDo: [ :each | each measure isEmptyLine ifTrue: [ each remove ] ]
]

{ #category : 'private' }
HTML5ArticleCleaner >> removeStyles [
	"The colors in a drawing are a part of it."

	| element |
	element := content.
	[ element isNil ] whileFalse: [
			element := element isSVG
				           ifTrue: [ element nextElementAfterMyTreeInside: content ]
				           ifFalse: [
						           self removeStylesOf: element.
						           element nextElementInside: content ] ]
]

{ #category : 'private' }
HTML5ArticleCleaner >> removeStylesOf: anElement [

	anElement attributes isEmpty ifTrue: [ ^ self ].
	#( 'align' 'background' 'bgcolor' 'border' 'cellpadding' 'cellspacing' 'frame' 'hspace' 'rules' 'style' 'valign' 'vspace' ) do: [
		:each | anElement removeAttribute: each ].
	(anElement isHTML and: [ #( table th td hr pre ) includes: anElement name ]) ifTrue: [
			anElement
				removeAttribute: 'width';
				removeAttribute: 'height' ]
]

{ #category : 'private' }
HTML5ArticleCleaner >> unwrapSingleCellOf: aTable [

	| row cell |
	row := ((aTable onlyChildNamed: #tbody) ifNil: [ aTable ]) onlyChildNamed: #tr.
	cell := row ifNotNil: [ row onlyChildNamed: #td ].
	cell ifNil: [ ^ self ].
	cell rename: (cell measure isPhrasing
			 ifTrue: [ 'p' ]
			 ifFalse: [ 'div' ]).
	aTable replaceWith: cell
]

{ #category : 'private' }
HTML5ArticleCleaner >> visitForSharing: anElement in: aTop [
	"Answer the next element to visit."

	| next |
	((attempt names isAboutSharing: anElement) and: [ anElement measure fullLength < 500 ]) ifFalse: [
		^ anElement nextElementInside: aTop ].
	next := anElement nextElementAfterMyTreeInside: aTop.
	self drop: anElement because: 'It is there to share the page.'.
	^ next
]
