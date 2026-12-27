"
I am an element that `HTML5InnerText` is inside of. I know how the element is shown, whether its white space stays as it is, and whether only the options in it are shown, as in a `select`.

For a table I also know its last row, and for a row its last cell: there is no line break after the one and no tab after the other.
"
Class {
	#name : 'HTML5InnerTextFrame',
	#superclass : 'Object',
	#instVars : [
		'element',
		'kind',
		'preservesSpace',
		'showsOnlyOptions',
		'lastPart'
	],
	#category : 'HTML5-Markdown-Text',
	#package : 'HTML5-Markdown',
	#tag : 'Text'
}

{ #category : 'accessing' }
HTML5InnerTextFrame >> element [

	^ element
]

{ #category : 'initialization' }
HTML5InnerTextFrame >> element: anElement kind: aSymbol [

	element := anElement.
	kind := aSymbol
]

{ #category : 'accessing' }
HTML5InnerTextFrame >> firstNode [
	"Of a details element that is closed, only the first summary is shown."

	self isClosedDetails ifFalse: [ ^ element firstChild ].
	^ element childElements detect: [ :each | each isHTMLNamed: #summary ] ifNone: [ nil ]
]

{ #category : 'initialization' }
HTML5InnerTextFrame >> initialize [

	super initialize.
	preservesSpace := false.
	showsOnlyOptions := false
]

{ #category : 'testing' }
HTML5InnerTextFrame >> isClosedDetails [

	^ element isElement and: [ (element isHTMLNamed: #details) and: [ (element includesAttribute: 'open') not ] ]
]

{ #category : 'testing' }
HTML5InnerTextFrame >> isTableFrame [
	"Answer whether white space directly in me has no box."

	^ kind == #table or: [ kind == #rowGroup or: [ kind == #row ] ]
]

{ #category : 'accessing' }
HTML5InnerTextFrame >> kind [

	^ kind
]

{ #category : 'accessing' }
HTML5InnerTextFrame >> lastPart [

	^ lastPart
]

{ #category : 'accessing' }
HTML5InnerTextFrame >> lastPart: anElement [

	lastPart := anElement
]

{ #category : 'accessing' }
HTML5InnerTextFrame >> nodeAfter: aNode [

	^ self isClosedDetails ifFalse: [ aNode nextSibling ]
]

{ #category : 'testing' }
HTML5InnerTextFrame >> preservesSpace [

	^ preservesSpace
]

{ #category : 'testing' }
HTML5InnerTextFrame >> preservesSpace: aBoolean [

	preservesSpace := aBoolean
]

{ #category : 'testing' }
HTML5InnerTextFrame >> showsOnlyOptions [

	^ showsOnlyOptions
]

{ #category : 'testing' }
HTML5InnerTextFrame >> showsOnlyOptions: aBoolean [

	showsOnlyOptions := aBoolean
]
