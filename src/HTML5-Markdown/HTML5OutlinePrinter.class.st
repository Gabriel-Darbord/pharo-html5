"
I write blocks under each other, with the empty lines that must be between them. I keep the blocks that are open in a list, and do not call myself for a block inside another. My subclasses know how each kind of block looks.
"
Class {
	#name : 'HTML5OutlinePrinter',
	#superclass : 'Object',
	#instVars : [
		'writer',
		'lines',
		'openBlocks',
		'isAfterText',
		'isApart'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Markdown-Printing',
	#package : 'HTML5-Markdown',
	#tag : 'Printing'
}

{ #category : 'instance creation' }
HTML5OutlinePrinter class >> for: aWriter [

	^ self new
		  writer: aWriter;
		  yourself
]

{ #category : 'initialization' }
HTML5OutlinePrinter >> initialize [

	super initialize.
	openBlocks := OrderedCollection new.
	isApart := false.
	isAfterText := false
]

{ #category : 'testing' }
HTML5OutlinePrinter >> is: aBlock apartFrom: aPreviousBlock in: anOpenBlock [
	"Answer whether there is an empty line between the blocks."

	^ anOpenBlock isLoose or: [ (aBlock canFollow: aPreviousBlock) not ]
]

{ #category : 'private' }
HTML5OutlinePrinter >> open: aContainer isLoose: aBoolean ending: aBlock [

	openBlocks addLast: (HTML5OpenBlock block: aContainer isLoose: aBoolean ending: aBlock)
]

{ #category : 'private' }
HTML5OutlinePrinter >> printNext [

	| open block previous |
	open := openBlocks last.
	open isAtEnd ifTrue: [
			openBlocks removeLast.
			^ open end ].
	block := open next.
	previous := open previous.
	isApart := previous isNotNil and: [ self is: block apartFrom: previous in: open ].
	isApart ifTrue: [ lines line: '' ].
	isAfterText := previous isNotNil and: [ isApart not and: [ previous endState == #text ] ].
	block writeWith: self
]

{ #category : 'accessing' }
HTML5OutlinePrinter >> textOf: aContainer and: aCollection [
	"Answer the text of the blocks, with these lines after it."

	| text |
	text := String streamContents: [ :stream |
			        lines := HTML5PrefixedLines on: stream.
			        self open: aContainer isLoose: true ending: [ ].
			        [ openBlocks isEmpty ] whileFalse: [ self printNext ].
			        aCollection ifNotEmpty: [
					        aContainer isEmpty ifFalse: [ lines line: '' ].
					        aCollection do: [ :each | lines line: each ] ] ].
	^ text ifNotEmpty: [ text allButLast ]
]

{ #category : 'writing' }
HTML5OutlinePrinter >> writeCode: aBlock [

	self subclassResponsibility
]

{ #category : 'writing blocks' }
HTML5OutlinePrinter >> writeContainer: aContainer [

	self open: aContainer isLoose: true ending: [ ]
]

{ #category : 'writing' }
HTML5OutlinePrinter >> writeHeading: aHeading [

	self subclassResponsibility
]

{ #category : 'writing blocks' }
HTML5OutlinePrinter >> writeIndented: aContainer [

	self writeContainer: aContainer
]

{ #category : 'writing' }
HTML5OutlinePrinter >> writeItem: anItem [

	self subclassResponsibility
]

{ #category : 'writing' }
HTML5OutlinePrinter >> writeList: aList [

	self subclassResponsibility
]

{ #category : 'writing blocks' }
HTML5OutlinePrinter >> writeQuote: aQuote [

	| size |
	size := lines indent: '> ' then: '> '.
	aQuote isEmpty ifTrue: [ lines line: '' ].
	self open: aQuote isLoose: true ending: [ lines outdentTo: size ]
]

{ #category : 'writing blocks' }
HTML5OutlinePrinter >> writeRaw: aBlock [

	lines lines: aBlock contents
]

{ #category : 'writing' }
HTML5OutlinePrinter >> writeRule: aRule [

	self subclassResponsibility
]

{ #category : 'writing' }
HTML5OutlinePrinter >> writeTable: aTable [

	self subclassResponsibility
]

{ #category : 'writing blocks' }
HTML5OutlinePrinter >> writeText: aBlock [

	lines lines: aBlock contents
]

{ #category : 'initialization' }
HTML5OutlinePrinter >> writer: aWriter [

	writer := aWriter
]
