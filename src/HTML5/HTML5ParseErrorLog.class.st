"
I record the parse errors of a page while it is parsed. A page can have an error at each of its characters, so I keep a code and an index for each, and make an HTML5ParseError only when somebody asks.

When the page ends, `locateIn:` turns the indexes into lines and columns, in one pass over the page, and puts the errors in the order of their places. The page itself is then no longer needed.
"
Class {
	#name : 'HTML5ParseErrorLog',
	#superclass : 'Object',
	#instVars : [
		'codes',
		'indexes',
		'lines',
		'columns'
	],
	#category : 'HTML5-Parsing',
	#package : 'HTML5',
	#tag : 'Parsing'
}

{ #category : 'adding' }
HTML5ParseErrorLog >> add: aSymbol at: anIndex [

	codes addLast: aSymbol.
	indexes addLast: anIndex
]

{ #category : 'accessing' }
HTML5ParseErrorLog >> errors [

	^ (1 to: codes size) collect: [ :each |
		  HTML5ParseError new code: (codes at: each) line: (lines at: each) column: (columns at: each) ]
]

{ #category : 'initialization' }
HTML5ParseErrorLog >> initialize [

	super initialize.
	codes := OrderedCollection new.
	indexes := OrderedCollection new.
	lines := #(  ).
	columns := #(  )
]

{ #category : 'testing' }
HTML5ParseErrorLog >> isEmpty [

	^ codes isEmpty
]

{ #category : 'locating' }
HTML5ParseErrorLog >> locateIn: aString [
	"An index after the end stands for the end of the page."

	| line lineStart position |
	self sortByIndex.
	lines := Array new: indexes size.
	columns := Array new: indexes size.
	line := 1.
	lineStart := 1.
	position := 1.
	indexes doWithIndex: [ :index :each |
			[ position < index ] whileTrue: [
					(aString at: position) == Character lf ifTrue: [
							line := line + 1.
							lineStart := position + 1 ].
					position := position + 1 ].
			lines at: each put: line.
			columns at: each put: index - lineStart + 1 ].
	indexes := nil
]

{ #category : 'accessing' }
HTML5ParseErrorLog >> size [

	^ codes size
]

{ #category : 'locating' }
HTML5ParseErrorLog >> sortByIndex [
	"The errors are almost in order. Those at one index stay as they came."

	| order |
	(indexes isSortedBy: [ :a :b | a <= b ]) ifTrue: [ ^ self ].
	order := (1 to: indexes size) asArray sort: [ :a :b |
			         | first second |
			         first := indexes at: a.
			         second := indexes at: b.
			         first < second or: [ first = second and: [ a <= b ] ] ].
	codes := order collect: [ :each | codes at: each ].
	indexes := order collect: [ :each | indexes at: each ]
]
