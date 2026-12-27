"
I am an element that is a part of a line. My kind is `#emphasis`, `#strong`, `#strike`, `#link`, or `#html` for one that stays as HTML.

The first three are written with signs that Markdown reads only next to a letter. So no white space may stay at their edges: see `isDelimited`.
"
Class {
	#name : 'HTML5InlineSpan',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'element',
		'address',
		'title',
		'staysEmpty',
		'isWritten'
	],
	#category : 'HTML5-Markdown-Inlines',
	#package : 'HTML5-Markdown',
	#tag : 'Inlines'
}

{ #category : 'instance creation' }
HTML5InlineSpan class >> kind: aSymbol element: anElement [

	^ self new
		  kind: aSymbol element: anElement;
		  yourself
]

{ #category : 'accessing' }
HTML5InlineSpan >> address [
	"Answer the address of a link."

	^ address
]

{ #category : 'accessing' }
HTML5InlineSpan >> address: aString title: aStringOrNil [

	address := aString.
	title := aStringOrNil
]

{ #category : 'accessing' }
HTML5InlineSpan >> element [

	^ element
]

{ #category : 'initialization' }
HTML5InlineSpan >> initialize [

	super initialize.
	staysEmpty := false.
	isWritten := false
]

{ #category : 'testing' }
HTML5InlineSpan >> isDelimited [
	"Answer whether I am written with signs that need a letter next to them."

	^ kind == #emphasis or: [ kind == #strong or: [ kind == #strike ] ]
]

{ #category : 'testing' }
HTML5InlineSpan >> isLink [

	^ kind == #link
]

{ #category : 'testing' }
HTML5InlineSpan >> isWritten [
	"Answer whether something visible was in me, so that I am in a text."

	^ isWritten
]

{ #category : 'testing' }
HTML5InlineSpan >> isWritten: aBoolean [

	isWritten := aBoolean
]

{ #category : 'accessing' }
HTML5InlineSpan >> kind [

	^ kind
]

{ #category : 'initialization' }
HTML5InlineSpan >> kind: aSymbol element: anElement [

	kind := aSymbol.
	element := anElement
]

{ #category : 'testing' }
HTML5InlineSpan >> staysEmpty [
	"Answer whether I am written although nothing is in me."

	^ staysEmpty
]

{ #category : 'testing' }
HTML5InlineSpan >> staysEmpty: aBoolean [

	staysEmpty := aBoolean
]

{ #category : 'accessing' }
HTML5InlineSpan >> title [

	^ title
]
