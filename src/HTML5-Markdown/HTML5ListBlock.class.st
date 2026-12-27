"
I am a list with bullets or numbers. My blocks are `HTML5ItemBlock`s: a block of another kind goes into the last item.

I am loose when there are empty lines between my items and their blocks, and tight otherwise. Markdown has this for the whole list: in a loose list each text is a paragraph, in a tight one none is. So I am tight when no item has a `p` element, and when the blocks can stand under each other without an empty line.

My sign is the character that the writer chose: `-`, `*` or `+`, or the one after the number. Two lists in a row have different ones, or they would be one list.
"
Class {
	#name : 'HTML5ListBlock',
	#superclass : 'HTML5ContainerBlock',
	#instVars : [
		'isOrdered',
		'start',
		'isImplicit',
		'isLoose',
		'sign'
	],
	#category : 'HTML5-Markdown-Blocks',
	#package : 'HTML5-Markdown',
	#tag : 'Blocks'
}

{ #category : 'instance creation' }
HTML5ListBlock class >> implicit [
	"Answer a list for items that are in no list."

	^ self new
		  isImplicit: true;
		  yourself
]

{ #category : 'instance creation' }
HTML5ListBlock class >> orderedFrom: anInteger [

	^ self new
		  orderedFrom: anInteger;
		  yourself
]

{ #category : 'adding' }
HTML5ListBlock >> add: aBlock [
	"Only an item can be directly in me."

	blocks ifEmpty: [ blocks add: HTML5ItemBlock new ].
	blocks last add: aBlock
]

{ #category : 'adding' }
HTML5ListBlock >> addItem: anItem [

	blocks add: anItem
]

{ #category : 'testing' }
HTML5ListBlock >> canFollow: aBlock [

	^ (super canFollow: aBlock) and: [ aBlock endState ~~ #text or: [ self canInterruptText ] ]
]

{ #category : 'private' }
HTML5ListBlock >> canShowParagraphs [
	"Answer whether there is a place for an empty line in me. A single text has none around it."

	^ blocks size > 1 or: [ blocks anySatisfy: [ :each | each blocks size > 1 ] ]
]

{ #category : 'initialization' }
HTML5ListBlock >> finish [

	blocks do: [ :each | each finish ].
	super finish.
	needsEmptyLines := blocks anySatisfy: [ :each | each needsEmptyLines ].
	isLoose := needsEmptyLines or: [ self showsParagraphs ]
]

{ #category : 'testing' }
HTML5ListBlock >> hasClearStart [
	"In the line after a text, a reader takes only an item with something in it for the start of a list, and only the number 1."

	^ blocks isNotEmpty and: [ blocks first isEmpty not and: [ isOrdered not or: [ start = 1 ] ] ]
]

{ #category : 'testing' }
HTML5ListBlock >> hasParagraphs [

	^ blocks anySatisfy: [ :item | item blocks anySatisfy: [ :each | each isParagraph ] ]
]

{ #category : 'testing' }
HTML5ListBlock >> hasPlainTexts [

	^ blocks anySatisfy: [ :item | item blocks anySatisfy: [ :each | each isPlainText ] ]
]

{ #category : 'initialization' }
HTML5ListBlock >> initialize [

	super initialize.
	isOrdered := false.
	isImplicit := false.
	isLoose := false.
	start := 1
]

{ #category : 'testing' }
HTML5ListBlock >> isExact [
	"Answer whether a reader of Markdown gets the same elements back from me: a p element around each text, or around none."

	blocks ifEmpty: [ ^ false ].
	self hasPlainTexts ifTrue: [ ^ isLoose not and: [ self hasParagraphs not ] ].
	^ self hasParagraphs not or: [ isLoose ]
]

{ #category : 'testing' }
HTML5ListBlock >> isImplicit [

	^ isImplicit
]

{ #category : 'testing' }
HTML5ListBlock >> isImplicit: aBoolean [

	isImplicit := aBoolean
]

{ #category : 'testing' }
HTML5ListBlock >> isList [

	^ true
]

{ #category : 'testing' }
HTML5ListBlock >> isLoose [

	^ isLoose
]

{ #category : 'testing' }
HTML5ListBlock >> isOrdered [

	^ isOrdered
]

{ #category : 'accessing' }
HTML5ListBlock >> numberAt: anInteger [
	"Markdown has no numbers with more than nine digits. Only the first number of a list counts."

	^ start + anInteger - 1 min: 999999999
]

{ #category : 'initialization' }
HTML5ListBlock >> orderedFrom: anInteger [

	isOrdered := true.
	start := anInteger
]

{ #category : 'testing' }
HTML5ListBlock >> showsParagraphs [
	"Answer whether the page has empty lines in me."

	^ self hasParagraphs and: [ self canShowParagraphs ]
]

{ #category : 'accessing' }
HTML5ListBlock >> sign [

	^ sign
]

{ #category : 'accessing' }
HTML5ListBlock >> sign: aCharacter [

	sign := aCharacter
]

{ #category : 'accessing' }
HTML5ListBlock >> start [

	^ start
]

{ #category : 'testing' }
HTML5ListBlock >> takesIndentedLines [

	^ true
]

{ #category : 'writing' }
HTML5ListBlock >> writeWith: aWriter [

	aWriter writeList: self
]
