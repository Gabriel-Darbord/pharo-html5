"
I write the tokens of a run as plain text. A line feed in my answer is a line break of the page. The printer finds the others, when it knows how wide a line can be.

After the text of a link comes the number of a note, or its address, as the writer chooses. A link whose text is its address needs neither.
"
Class {
	#name : 'HTML5TextSpeller',
	#superclass : 'Object',
	#instVars : [
		'writer',
		'notes',
		'stream',
		'tokens'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Markdown-Spelling',
	#package : 'HTML5-Markdown',
	#tag : 'Spelling'
}

{ #category : 'instance creation' }
HTML5TextSpeller class >> for: aWriter [

	^ self new
		  writer: aWriter;
		  yourself
]

{ #category : 'accessing' }
HTML5TextSpeller >> cellOf: aRun [

	^ self textOf: aRun
]

{ #category : 'accessing' }
HTML5TextSpeller >> definitions [
	"Answer the notes for the end of the text."

	^ notes
]

{ #category : 'testing' }
HTML5TextSpeller >> is: anAddress shownFrom: anInteger [
	"Answer whether the text of the link is its address, or that of a mailbox. Only the text of the link is copied: a paragraph can have many of them."

	| size start |
	size := stream position - anInteger.
	start := (anAddress beginsWith: 'mailto:')
		         ifTrue: [ 8 ]
		         ifFalse: [ 1 ].
	(size = anAddress size or: [ size = (anAddress size - start + 1) ]) ifFalse: [ ^ false ].
	^ anAddress endsWith: (stream originalContents copyFrom: anInteger + 1 to: stream position)
]

{ #category : 'accessing' }
HTML5TextSpeller >> lineOf: aRun [

	^ self textOf: aRun
]

{ #category : 'spelling' }
HTML5TextSpeller >> spellBreak [

	stream nextPut: LineFeed
]

{ #category : 'spelling' }
HTML5TextSpeller >> spellCode: aCode [

	stream nextPutAll: aCode text
]

{ #category : 'spelling' }
HTML5TextSpeller >> spellEnd: aStart [

	| address |
	(aStart span isLink and: [ writer linkStyle ~~ #none ]) ifFalse: [ ^ self ].
	address := aStart span address.
	(address isEmpty or: [ self is: address shownFrom: aStart index ]) ifTrue: [ ^ self ].
	stream space.
	writer linkStyle == #notes ifTrue: [ ^ stream nextPutAll: (notes markFor: address) ].
	stream
		nextPut: $<;
		nextPutAll: address;
		nextPut: $>
]

{ #category : 'spelling' }
HTML5TextSpeller >> spellImage: anImage [

	stream
		nextPut: $[;
		nextPutAll: anImage alternative;
		nextPut: $]
]

{ #category : 'spelling' }
HTML5TextSpeller >> spellRaw: aString [

	stream nextPutAll: aString
]

{ #category : 'spelling' }
HTML5TextSpeller >> spellStart: aStart [
	"The place in the text is where the link starts."

	aStart index: stream position.
	aStart span kind == #strike ifTrue: [ writer lose: aStart span element ]
]

{ #category : 'spelling' }
HTML5TextSpeller >> spellText: aText [

	stream nextPutAll: aText text
]

{ #category : 'accessing' }
HTML5TextSpeller >> textOf: aRun [

	tokens := aRun tokens.
	^ String streamContents: [ :output |
			  stream := output.
			  tokens do: [ :each | each spellWith: self ] ]
]

{ #category : 'accessing' }
HTML5TextSpeller >> textOf: aRun startsItem: aBoolean followsBox: anotherBoolean [
	"No sign of a text means something else in another place."

	^ self textOf: aRun
]

{ #category : 'initialization' }
HTML5TextSpeller >> writer: aWriter [

	writer := aWriter.
	notes := HTML5LinkNotes new
]
