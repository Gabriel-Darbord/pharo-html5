"
I count what is in an element: its text, its commas, its links, its pictures and so on. The rules that look for an article ask only for such numbers.

I am the sum of the measures of the children. So the measures of a whole page need one visit of its elements, however deep they are inside each other.

```smalltalk
| measure |
measure := HTML5ArticleMeasure new.
measure addText: (HTML5ArticleText with: '  One,  two ').
measure textLength. ""8""
measure fullLength. ""12""
measure commas. ""1""
measure shortText. ""'One, two'""
measure isBlank. ""false""
```

`textLength` is that of the text with no space at its ends and with one character for each other run of white space. `shortText` is this text itself, or nil when it is longer than 20 characters.
"
Class {
	#name : 'HTML5ArticleMeasure',
	#superclass : 'Object',
	#instVars : [
		'textLength',
		'spaceBefore',
		'spaceAfter',
		'fullLength',
		'commas',
		'plainCommas',
		'linkLength',
		'headingLength',
		'listLength',
		'textualLength',
		'paragraphs',
		'images',
		'pictures',
		'items',
		'inputs',
		'breaks',
		'tables',
		'tableHeads',
		'dataTables',
		'videos',
		'otherEmbeds',
		'hasBlock',
		'isPhrasing',
		'shortText'
	],
	#category : 'HTML5-Article-Tree',
	#package : 'HTML5-Article',
	#tag : 'Tree'
}

{ #category : 'constants' }
HTML5ArticleMeasure class >> longestShortText [

	^ 20
]

{ #category : 'adding' }
HTML5ArticleMeasure >> addElement: anElement [
	"The next child is an element, with its own measure."

	| inner kind length |
	inner := anElement measure.
	kind := anElement kind.
	length := inner textLength.
	self
		addSumsOf: inner;
		addLengthOf: inner.
	kind countIn: self.
	kind isLink ifTrue: [ linkLength := linkLength + (length * anElement linkWeight) ].
	kind isHeading ifTrue: [ headingLength := headingLength + length ].
	kind isList ifTrue: [ listLength := listLength + length ].
	kind isTextual ifTrue: [ textualLength := textualLength + length ].
	kind isTableHead ifTrue: [ tableHeads := tableHeads + 1 ].
	kind isBlock ifTrue: [ hasBlock := true ].
	kind isEmbed ifTrue: [
			anElement isVideo
				ifTrue: [ videos := videos + 1 ]
				ifFalse: [ otherEmbeds := otherEmbeds + 1 ] ].
	anElement countAsTableIn: self.
	anElement isPhrasing ifFalse: [ isPhrasing := false ]
]

{ #category : 'private' }
HTML5ArticleMeasure >> addLengthOf: aPart [
	"The part is a text or a measure. The white space at the end of what I have, and that at the start of what comes, are one run."

	| space |
	space := spaceAfter + aPart spaceBefore.
	aPart textLength = 0 ifTrue: [
			textLength = 0
				ifTrue: [ spaceBefore := spaceBefore + aPart spaceBefore ]
				ifFalse: [ spaceAfter := space ].
			^ self ].
	textLength = 0
		ifTrue: [ spaceBefore := spaceBefore + aPart spaceBefore ]
		ifFalse: [ textLength := textLength + (space min: 1) ].
	textLength := textLength + aPart textLength.
	spaceAfter := aPart spaceAfter.
	self addShortTextOf: aPart after: space
]

{ #category : 'private' }
HTML5ArticleMeasure >> addShortTextOf: aPart after: aNumber [
	"The number is that of the white space between what I have and the part."

	textLength > self class longestShortText ifTrue: [ ^ shortText := nil ].
	shortText := shortText isEmpty
		             ifTrue: [ aPart shortText ]
		             ifFalse: [
				             (aNumber > 0
					              ifTrue: [ shortText , ' ' ]
					              ifFalse: [ shortText ]) , aPart shortText ]
]

{ #category : 'private' }
HTML5ArticleMeasure >> addSumsOf: aMeasure [

	fullLength := fullLength + aMeasure fullLength.
	commas := commas + aMeasure commas.
	plainCommas := plainCommas + aMeasure plainCommas.
	linkLength := linkLength + aMeasure linkLength.
	headingLength := headingLength + aMeasure headingLength.
	listLength := listLength + aMeasure listLength.
	textualLength := textualLength + aMeasure textualLength.
	paragraphs := paragraphs + aMeasure paragraphs.
	images := images + aMeasure images.
	pictures := pictures + aMeasure pictures.
	items := items + aMeasure items.
	inputs := inputs + aMeasure inputs.
	breaks := breaks + aMeasure breaks.
	tables := tables + aMeasure tables.
	tableHeads := tableHeads + aMeasure tableHeads.
	dataTables := dataTables + aMeasure dataTables.
	videos := videos + aMeasure videos.
	otherEmbeds := otherEmbeds + aMeasure otherEmbeds.
	hasBlock := hasBlock or: [ aMeasure hasBlock ]
]

{ #category : 'adding' }
HTML5ArticleMeasure >> addText: aText [
	"The next child is a text."

	fullLength := fullLength + aText data size.
	commas := commas + aText commas.
	plainCommas := plainCommas + aText plainCommas.
	self addLengthOf: aText
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> breaks [
	"Answer the number of elements br and hr."

	^ breaks
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> commas [
	"Answer the number of commas of all scripts."

	^ commas
]

{ #category : 'counting' }
HTML5ArticleMeasure >> countBreak [

	breaks := breaks + 1
]

{ #category : 'counting' }
HTML5ArticleMeasure >> countDataTable [

	dataTables := dataTables + 1
]

{ #category : 'counting' }
HTML5ArticleMeasure >> countImage [

	images := images + 1
]

{ #category : 'counting' }
HTML5ArticleMeasure >> countInput [

	inputs := inputs + 1
]

{ #category : 'counting' }
HTML5ArticleMeasure >> countItem [

	items := items + 1
]

{ #category : 'counting' }
HTML5ArticleMeasure >> countParagraph [

	paragraphs := paragraphs + 1
]

{ #category : 'counting' }
HTML5ArticleMeasure >> countPicture [

	pictures := pictures + 1
]

{ #category : 'counting' }
HTML5ArticleMeasure >> countTable [

	tables := tables + 1
]

{ #category : 'counting' }
HTML5ArticleMeasure >> countTableHead [

	tableHeads := tableHeads + 1
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> dataTables [

	^ dataTables
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> fullLength [
	"Answer the length with all the white space."

	^ fullLength
]

{ #category : 'testing' }
HTML5ArticleMeasure >> hasBlock [

	^ hasBlock
]

{ #category : 'testing' }
HTML5ArticleMeasure >> hasPictures [

	^ images + pictures > 0
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> headingLength [

	^ headingLength
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> images [

	^ images
]

{ #category : 'initialization' }
HTML5ArticleMeasure >> initialize [

	super initialize.
	textLength := spaceBefore := spaceAfter := fullLength := commas := plainCommas := 0.
	linkLength := headingLength := listLength := textualLength := 0.
	paragraphs := images := pictures := items := inputs := breaks := 0.
	tables := tableHeads := dataTables := videos := otherEmbeds := 0.
	shortText := ''.
	hasBlock := false.
	isPhrasing := true
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> inputs [

	^ inputs
]

{ #category : 'testing' }
HTML5ArticleMeasure >> isBlank [

	^ textLength = 0
]

{ #category : 'testing' }
HTML5ArticleMeasure >> isEmptyLine [
	"Answer whether there is no text, no image and nothing embedded."

	^ textLength = 0 and: [ images + videos + otherEmbeds = 0 ]
]

{ #category : 'testing' }
HTML5ArticleMeasure >> isPhrasing [
	"Answer whether all that is in the element can stand in a line of text."

	^ isPhrasing
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> items [

	^ items
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> linkLength [
	"Answer the length of the text in links. Text in a link to a place of the same page counts less."

	^ linkLength
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> listLength [
	"Answer the length of the text in lists. Text in a list in a list counts twice."

	^ listLength
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> otherEmbeds [

	^ otherEmbeds
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> paragraphs [

	^ paragraphs
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> pictures [

	^ pictures
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> plainCommas [
	"Answer the number of commas of ASCII."

	^ plainCommas
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> shortText [
	"Answer the text on one line, or nil when it is long. Elements deep in each other can have the same few words, and to read them again for each one would take long."

	^ shortText
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> spaceAfter [

	^ spaceAfter
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> spaceBefore [

	^ spaceBefore
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> tableHeads [
	"Answer the number of things that only a table of data has: a head, a foot, columns, a caption."

	^ tableHeads
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> tables [

	^ tables
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> textLength [

	^ textLength
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> textualLength [
	"Answer the length of the text in elements such as p, li and span. It counts once for each of them around it."

	^ textualLength
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> trimmedLength [
	"Answer the length without the white space at the ends."

	^ fullLength - spaceBefore - spaceAfter
]

{ #category : 'accessing' }
HTML5ArticleMeasure >> videos [
	"Answer the number of embedded videos that the program allows."

	^ videos
]
