"
I am a cell of an `HTML5TableBlock`: my text, whether I am a `th` element, and my alignment, which is `#left`, `#center`, `#right` or nil.
"
Class {
	#name : 'HTML5TableCell',
	#superclass : 'Object',
	#instVars : [
		'contents',
		'isHeader',
		'alignment',
		'element'
	],
	#category : 'HTML5-Markdown-Blocks',
	#package : 'HTML5-Markdown',
	#tag : 'Blocks'
}

{ #category : 'accessing' }
HTML5TableCell >> alignment [

	^ alignment
]

{ #category : 'accessing' }
HTML5TableCell >> contents [

	^ contents
]

{ #category : 'initialization' }
HTML5TableCell >> contents: aString isHeader: aBoolean alignment: aSymbolOrNil [

	contents := aString.
	isHeader := aBoolean.
	alignment := aSymbolOrNil
]

{ #category : 'accessing' }
HTML5TableCell >> element [
	"Answer the cell of the page, or nil for a place that another cell covers."

	^ element
]

{ #category : 'accessing' }
HTML5TableCell >> element: anElement [

	element := anElement
]

{ #category : 'initialization' }
HTML5TableCell >> initialize [

	super initialize.
	contents := ''.
	isHeader := false
]

{ #category : 'testing' }
HTML5TableCell >> isHeader [

	^ isHeader
]
