"
I answer the text of an element as a browser shows it, by the algorithm of the HTML Standard for `innerText`. Most programs send `innerText` to a node instead of using me.

```smalltalk
| page |
page := HTML5Parser parse: '<p>One   <b>two</b><br>three</p><p>four<table><tr><td>5<td>6</table><script>no</script>'.
page innerText lines. ""#('One two' 'three' '' 'four' '5	6')""
page text lines size. ""1""
```

There is no style sheet, so each element is shown as `HTML5Display` says. Two things wait in me until some text comes after them: the line breaks that a block asks for, where the larger number of two neighbours counts, and one space for any white space. So nothing is written that would have to be taken back.

I keep the open elements in a collection and do not call myself for a child, so a tree can be deeper than the stack of Pharo.
"
Class {
	#name : 'HTML5InnerText',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'frames',
		'isScripting',
		'isStarted',
		'breaks',
		'hasSpace',
		'isLineOpen',
		'start'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Markdown-Text',
	#package : 'HTML5-Markdown',
	#tag : 'Text'
}

{ #category : 'accessing' }
HTML5InnerText class >> of: anElement [
	"Answer the text of the element as a browser shows it. An element that is not shown answers all the text in it, as the standard asks."

	^ self new textOf: anElement
]

{ #category : 'writing' }
HTML5InnerText >> endLine [
	"A space at the end of a line is not shown, nor one at the start of the next."

	hasSpace := false.
	isLineOpen := false
]

{ #category : 'private' }
HTML5InnerText >> enter: aNode [
	"Answer whether the children of the node come next."

	aNode isText ifTrue: [
			self enterText: aNode.
			^ false ].
	^ aNode isElement and: [ self enterElement: aNode ]
]

{ #category : 'private' }
HTML5InnerText >> enterElement: anElement [

	| kind parent |
	parent := frames last.
	kind := HTML5Display of: anElement scripting: isScripting.
	kind == #none ifTrue: [ ^ false ].
	parent showsOnlyOptions ifTrue: [ (anElement isHTMLNamed: #option) ifFalse: [ ^ self enterPartOfSelect: anElement ] ].
	kind == #break ifTrue: [
			self lineFeed.
			^ false ].
	kind == #replaced ifTrue: [
			self putReplaced.
			^ false ].
	frames addLast: (HTML5InnerTextFrame new
			 element: anElement kind: kind;
			 preservesSpace: (self preservesSpaceIn: anElement inside: parent);
			 yourself).
	self prepare: frames last.
	self startBox: kind of: anElement.
	^ (self isCollapsedRow: anElement kind: kind) not or: [
			  self leave: frames removeLast.
			  false ]
]

{ #category : 'private' }
HTML5InnerText >> enterPartOfSelect: anElement [
	"Of what is in a select, only the options and their groups have a box."

	| kind |
	kind := (anElement isHTMLNamed: #optgroup)
		        ifTrue: [ #block ]
		        ifFalse: [ #inline ].
	frames addLast: (HTML5InnerTextFrame new
			 element: anElement kind: kind;
			 showsOnlyOptions: true;
			 yourself).
	self startBox: kind of: anElement.
	^ true
]

{ #category : 'private' }
HTML5InnerText >> enterText: aText [

	| frame |
	frame := frames last.
	frame showsOnlyOptions ifTrue: [ ^ self ].
	(frame element isElement and: [ frame element isSVG and: [ (self isPictureText: frame element) not ] ]) ifTrue: [ ^ self ].
	(frame isTableFrame and: [ aText isBlank ]) ifTrue: [ ^ self ].
	frame preservesSpace
		ifTrue: [ self putPreserved: aText data ]
		ifFalse: [ self putCollapsed: aText data ]
]

{ #category : 'writing' }
HTML5InnerText >> flush [
	"Write what waits, as some text comes now."

	breaks > 0 ifTrue: [
			isStarted ifTrue: [ breaks timesRepeat: [ stream nextPut: LineFeed ] ].
			breaks := 0 ].
	hasSpace ifTrue: [
			stream nextPut: Space.
			hasSpace := false ].
	isStarted := true
]

{ #category : 'initialization' }
HTML5InnerText >> initialize [

	super initialize.
	frames := OrderedCollection new.
	isScripting := true.
	isStarted := false.
	breaks := 0.
	hasSpace := false.
	isLineOpen := false
]

{ #category : 'private' }
HTML5InnerText >> isCollapsedRow: anElement kind: aSymbol [
	"A hidden row or group of rows shows nothing, but keeps its place in the table."

	^ (aSymbol == #row or: [ aSymbol == #rowGroup ]) and: [ anElement includesAttribute: 'hidden' ]
]

{ #category : 'testing' }
HTML5InnerText >> isPictureText: anElement [
	"Answer whether the text directly in this element of SVG is shown."

	^ (#( 'text' 'tspan' 'textPath' ) includes: anElement name) or: [
			  (anElement isNamed: 'a') and: [
				  frames anySatisfy: [ :each | each element isElement and: [ each element isSVG and: [ each element isNamed: 'text' ] ] ] ] ]
]

{ #category : 'testing' }
HTML5InnerText >> isShown: aNode [
	"Answer whether a browser shows the element. A tree that is in no document counts as shown."

	| node |
	node := aNode.
	[ node isNil or: [ node isElement not ] ] whileFalse: [
			(HTML5Display of: node scripting: isScripting) == #none ifTrue: [ ^ false ].
			(node ~~ aNode and: [ (HTML5Display of: node scripting: isScripting) == #replaced ]) ifTrue: [ ^ false ].
			node := node parent ].
	^ true
]

{ #category : 'private' }
HTML5InnerText >> lastElementIn: aNode of: aSymbol [
	"Answer the last child that is shown in this way, or nil."

	| node |
	node := aNode lastChild.
	[ node isNil or: [ node isElement and: [ (HTML5Display of: node scripting: isScripting) == aSymbol ] ] ] whileFalse: [
		node := node previousSibling ].
	^ node
]

{ #category : 'private' }
HTML5InnerText >> lastRow [
	"Answer the last row of the nearest table around. That is often outside the element that I was asked for."

	frames reverseDo: [ :each | each kind == #table ifTrue: [ ^ each lastPart ] ].
	^ start ancestors
		  detect: [ :each | each isElement and: [ each isHTMLNamed: #table ] ]
		  ifFound: [ :table | self lastRowOf: table ]
		  ifNone: [ self lastRowOf: start ]
]

{ #category : 'private' }
HTML5InnerText >> lastRowOf: aNode [
	"Answer the last row of the table, which may be in one of its row groups, or nil."

	| node |
	node := aNode lastChild.
	[ node isNil ] whileFalse: [
			node isElement ifTrue: [
					| kind |
					kind := HTML5Display of: node scripting: isScripting.
					kind == #row ifTrue: [ ^ node ].
					kind == #rowGroup ifTrue: [ (self lastElementIn: node of: #row) ifNotNil: [ :row | ^ row ] ] ].
			node := node previousSibling ].
	^ nil
]

{ #category : 'private' }
HTML5InnerText >> leave: aFrame [

	| kind |
	kind := aFrame kind.
	(kind == #block or: [ kind == #table or: [ kind == #caption ] ]) ifTrue: [ ^ self requireBreaksAround: aFrame element ].
	(kind == #inlineBlock or: [ kind == #select ]) ifTrue: [
			hasSpace := false.
			^ isLineOpen := true ].
	kind == #cell ifTrue: [
			self endLine.
			aFrame element == frames last lastPart ifFalse: [ self put: Tab ] ].
	kind == #row ifTrue: [ aFrame element == self lastRow ifFalse: [ self lineFeed ] ]
]

{ #category : 'writing' }
HTML5InnerText >> lineFeed [

	self endLine.
	self put: LineFeed
]

{ #category : 'private' }
HTML5InnerText >> prepare: aFrame [
	"Set what only some kinds of elements need."

	aFrame kind == #select ifTrue: [ aFrame showsOnlyOptions: true ].
	aFrame kind == #table ifTrue: [ aFrame lastPart: (self lastRowOf: aFrame element) ].
	aFrame kind == #row ifTrue: [ aFrame lastPart: (self lastElementIn: aFrame element of: #cell) ]
]

{ #category : 'private' }
HTML5InnerText >> preservesSpaceAround: aNode [

	| node |
	node := aNode.
	[ node isNil or: [ node isElement not ] ] whileFalse: [
			(HTML5Display preservesSpace: node) ifTrue: [ ^ true ].
			(self resetsSpace: node) ifTrue: [ ^ false ].
			node := node parent ].
	^ false
]

{ #category : 'private' }
HTML5InnerText >> preservesSpaceIn: anElement inside: aFrame [

	(HTML5Display preservesSpace: anElement) ifTrue: [ ^ true ].
	^ aFrame preservesSpace and: [ (self resetsSpace: anElement) not ]
]

{ #category : 'writing' }
HTML5InnerText >> put: aCharacter [

	self flush.
	stream nextPut: aCharacter
]

{ #category : 'writing' }
HTML5InnerText >> putCollapsed: aString [
	"Any white space is one space, and none next to the end of a line."

	| start |
	1 to: aString size do: [ :index |
			| character |
			character := aString at: index.
			(character == Space or: [ character == LineFeed or: [ character == Tab or: [ character == CarriageReturn ] ] ])
				ifTrue: [
						start ifNotNil: [ self putWord: aString from: start to: index - 1 ].
						start := nil.
						hasSpace := isLineOpen ]
				ifFalse: [ start ifNil: [ start := index ] ] ].
	start ifNotNil: [ self putWord: aString from: start to: aString size ]
]

{ #category : 'writing' }
HTML5InnerText >> putPreserved: aString [

	aString ifEmpty: [ ^ self ].
	aString first == LineFeed ifTrue: [ hasSpace := false ].
	self flush.
	stream nextPutAll: aString.
	isLineOpen := aString last ~~ LineFeed
]

{ #category : 'writing' }
HTML5InnerText >> putReplaced [
	"A picture or a control has no text, but white space around it stays."

	hasSpace ifTrue: [ self flush ].
	isLineOpen := true
]

{ #category : 'writing' }
HTML5InnerText >> putWord: aString from: start to: stop [

	self flush.
	stream next: stop - start + 1 putAll: aString startingAt: start.
	isLineOpen := true
]

{ #category : 'private' }
HTML5InnerText >> requireBreaksAround: anElement [

	self endLine.
	breaks := breaks max: ((anElement isHTMLNamed: #p)
			           ifTrue: [ 2 ]
			           ifFalse: [ 1 ])
]

{ #category : 'private' }
HTML5InnerText >> resetsSpace: anElement [
	"In quirks mode a table does not take the white space rule from outside."

	| document |
	^ (anElement isHTMLNamed: #table) and: [
			  document := anElement document.
			  document isNotNil and: [ document quirksMode == #quirks ] ]
]

{ #category : 'private' }
HTML5InnerText >> rootFrameFor: aNode [

	| frame |
	frame := HTML5InnerTextFrame new.
	frame element: aNode kind: (aNode isElement
			 ifTrue: [ HTML5Display of: aNode scripting: isScripting ]
			 ifFalse: [ #block ]).
	frame preservesSpace: (self preservesSpaceAround: aNode).
	self prepare: frame.
	^ frame
]

{ #category : 'private' }
HTML5InnerText >> startBox: aSymbol of: anElement [

	(aSymbol == #inlineBlock or: [ aSymbol == #select ]) ifTrue: [
			hasSpace ifTrue: [ self flush ].
			isLineOpen := false ].
	aSymbol == #cell ifTrue: [ self endLine ].
	(aSymbol == #block or: [ aSymbol == #table or: [ aSymbol == #caption ] ]) ifTrue: [ self requireBreaksAround: anElement ]
]

{ #category : 'accessing' }
HTML5InnerText >> textInside: aNode [
	"The same for a node that is shown."

	start := aNode.
	^ String streamContents: [ :aStream |
			  stream := aStream.
			  self walk: aNode ]
]

{ #category : 'accessing' }
HTML5InnerText >> textOf: aNode [
	"The node is an element or a fragment."

	isScripting := aNode root isScripting.
	^ (self isShown: aNode)
		  ifTrue: [ self textInside: aNode ]
		  ifFalse: [ aNode text ]
]

{ #category : 'private' }
HTML5InnerText >> walk: aNode [
	"The tags of the node itself write nothing."

	| node |
	frames addLast: (self rootFrameFor: aNode).
	node := frames last kind == #replaced ifFalse: [ frames last firstNode ].
	[
		[ node isNil ] whileTrue: [
				| frame |
				frames size = 1 ifTrue: [ ^ self ].
				frame := frames removeLast.
				self leave: frame.
				node := frames last nodeAfter: frame element ].
		node := (self enter: node)
			        ifTrue: [ frames last firstNode ]
			        ifFalse: [ frames last nodeAfter: node ] ] repeat
]
