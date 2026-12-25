"
I write blocks as text for people, in lines that are not longer than the `width` of my writer. Only a word that is longer, code and what a rule wrote go over it.

A table stands in columns when these fit:

```smalltalk
(HTML5Parser parse: '<table><tr><th>City<th>People<tr><td>Oslo<td align=""right"">700 000</table>') readableText lines. ""#('City   People' '----  -------' 'Oslo  700 000')""
```

If they do not, each row is some lines, and each line has the header before the cell.
"
Class {
	#name : 'HTML5TextPrinter',
	#superclass : 'HTML5OutlinePrinter',
	#category : 'HTML5-Markdown-Printing',
	#package : 'HTML5-Markdown',
	#tag : 'Printing'
}

{ #category : 'testing' }
HTML5TextPrinter >> is: aBlock apartFrom: aPreviousBlock in: anOpenBlock [
	"A description is directly under its term. In a list without empty lines, only texts and lists are so near to each other."

	(aBlock isIndented and: [ aPreviousBlock isTextBlock ]) ifTrue: [ ^ false ].
	^ anOpenBlock isLoose or: [ ((self isNear: aBlock) and: [ self isNear: aPreviousBlock ]) not ]
]

{ #category : 'testing' }
HTML5TextPrinter >> isNear: aBlock [

	^ aBlock isTextBlock or: [ aBlock isList or: [ aBlock isItem ] ]
]

{ #category : 'private' }
HTML5TextPrinter >> room [
	"Answer how many characters a line can still have. Deep in lists and quotes a line goes over the width, as no word would fit."

	^ writer width ifNil: [ SmallInteger maxVal ] ifNotNil: [ :width | width - lines prefixSize max: (width min: 20) ]
]

{ #category : 'private' }
HTML5TextPrinter >> wrap: aString to: anInteger [
	"Answer the lines of the text, none longer than so many characters if its words allow it."

	| result |
	result := OrderedCollection new.
	(aString splitOn: LineFeed) do: [ :line |
			line size <= anInteger
				ifTrue: [ result add: line ]
				ifFalse: [ self wrapLine: line to: anInteger into: result ] ].
	^ result
]

{ #category : 'private' }
HTML5TextPrinter >> wrapLine: aString to: anInteger into: aCollection [

	| start |
	start := 1.
	[ aString size - start >= anInteger ] whileTrue: [
			| stop |
			stop := start + anInteger.
			[ stop > start and: [ (aString at: stop) ~~ Space ] ] whileTrue: [ stop := stop - 1 ].
			stop = start ifTrue: [ stop := aString indexOf: Space startingAt: start ].
			stop = 0 ifTrue: [ ^ aCollection add: (aString copyFrom: start to: aString size) ].
			aCollection add: (aString copyFrom: start to: stop - 1).
			start := stop + 1 ].
	start <= aString size ifTrue: [ aCollection add: (aString copyFrom: start to: aString size) ]
]

{ #category : 'writing blocks' }
HTML5TextPrinter >> writeCode: aCode [

	aCode lines do: [ :each | lines line: each ]
]

{ #category : 'writing blocks' }
HTML5TextPrinter >> writeHeading: aHeading [
	"The two first levels have a line under them."

	| texts size |
	texts := self wrap: aHeading contents to: self room.
	texts do: [ :each | lines line: each ].
	aHeading level > 2 ifTrue: [ ^ self ].
	size := texts inject: 0 into: [ :most :each | most max: each size ].
	lines line: (String new: size withAll: (aHeading level = 1
				  ifTrue: [ $= ]
				  ifFalse: [ $- ]))
]

{ #category : 'writing blocks' }
HTML5TextPrinter >> writeIndented: aBlock [

	| size |
	size := lines indent: '    ' then: '    '.
	self open: aBlock isLoose: true ending: [ lines outdentTo: size ]
]

{ #category : 'writing blocks' }
HTML5TextPrinter >> writeItem: anItem [

	| list isLoose mark size |
	list := openBlocks last block.
	isLoose := openBlocks last isLoose.
	mark := list isOrdered
		        ifTrue: [ (list numberAt: openBlocks last index) printString , '. ' ]
		        ifFalse: [ writer bullet ].
	size := lines indent: mark then: (String new: mark size withAll: Space).
	anItem isEmpty ifTrue: [ lines line: '' ].
	self open: anItem isLoose: isLoose ending: [ lines outdentTo: size ]
]

{ #category : 'writing blocks' }
HTML5TextPrinter >> writeList: aList [

	self open: aList isLoose: aList showsParagraphs ending: [ ]
]

{ #category : 'writing tables' }
HTML5TextPrinter >> writeRow: aRow header: aHeader [
	"Each cell has a line of its own, with its header before it."

	aRow withIndexDo: [ :cell :index |
			| name |
			name := index <= aHeader size
				        ifTrue: [ (aHeader at: index) contents ]
				        ifFalse: [ '' ].
			name ifNotEmpty: [ name := name , ': ' ].
			cell contents ifNotEmpty: [ :contents | (self wrap: name , contents to: self room) do: [ :each | lines line: each ] ] ]
]

{ #category : 'writing tables' }
HTML5TextPrinter >> writeRowsOf: aTable [

	| isFirst |
	isFirst := true.
	aTable rows do: [ :row |
			(row anySatisfy: [ :each | each contents isNotEmpty ]) ifTrue: [
					isFirst ifFalse: [ lines line: '' ].
					isFirst := false.
					self writeRow: row header: aTable header ] ]
]

{ #category : 'writing blocks' }
HTML5TextPrinter >> writeRule: aRule [

	lines line: (String new: (self room min: 72) withAll: $-)
]

{ #category : 'writing tables' }
HTML5TextPrinter >> writeTable: aTable [

	| grid |
	grid := HTML5TextGrid on: aTable.
	grid width <= self room ifTrue: [ ^ grid linesDo: [ :each | lines line: each ] ].
	aTable rows ifEmpty: [ ^ self writeRow: aTable header header: #(  ) ].
	self writeRowsOf: aTable
]

{ #category : 'writing blocks' }
HTML5TextPrinter >> writeText: aBlock [

	(self wrap: aBlock contents to: self room) do: [ :each | lines line: each ]
]
