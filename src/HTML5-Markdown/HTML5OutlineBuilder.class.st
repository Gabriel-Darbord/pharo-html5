"
I make blocks of a page: I walk its tree and send the text to the paragraph, the heading or the cell that is open.

A method that handles some elements names them in a pragma, `<elements:>`. An element without such a method gives what is in it, as a block or in the line, and is a loss.

My `mode` is nil where blocks can stand, the level of a heading inside one, and #cell in a cell. The two last ones have no place for blocks: there a paragraph that ends is a space or a line break.

I do not call myself for the children of an element. I keep the next node of each open element in a list, with a block to evaluate after the last one.
"
Class {
	#name : 'HTML5OutlineBuilder',
	#superclass : 'Object',
	#instVars : [
		'writer',
		'speller',
		'blockMarkup',
		'inlineMarkup',
		'survey',
		'results',
		'isScripting',
		'nodes',
		'ends',
		'container',
		'mode',
		'isParagraph',
		'run',
		'spans',
		'openKinds',
		'table',
		'isInEmptyCode'
	],
	#pools : [
		'HTML5Characters'
	],
	#classInstVars : [
		'handlers'
	],
	#category : 'HTML5-Markdown-Building',
	#package : 'HTML5-Markdown',
	#tag : 'Building'
}

{ #category : 'instance creation' }
HTML5OutlineBuilder class >> for: aWriter speller: aSpeller [

	^ self new
		  writer: aWriter speller: aSpeller;
		  yourself
]

{ #category : 'accessing' }
HTML5OutlineBuilder class >> handlers [
	"Answer the selector for each name of an element."

	^ handlers ifNil: [ handlers := self newHandlers ]
]

{ #category : 'private' }
HTML5OutlineBuilder class >> newHandlers [
	"A subclass names all the elements that it handles, so I do not look at the methods it inherits."

	| selectors |
	selectors := IdentityDictionary new.
	self methods do: [ :method |
			method pragmas do: [ :pragma |
				pragma selector == #elements: ifTrue: [ (pragma argumentAt: 1) do: [ :each | selectors at: each put: method selector ] ] ] ].
	^ selectors
]

{ #category : 'class initialization' }
HTML5OutlineBuilder class >> reset [

	<script>
	self withAllSubclassesDo: [ :each | each resetHandlers ]
]

{ #category : 'class initialization' }
HTML5OutlineBuilder class >> resetHandlers [

	handlers := nil
]

{ #category : 'building' }
HTML5OutlineBuilder >> add: aContainer [
	"A quote or a list with nothing in it is not there. An empty item still shows its bullet."

	aContainer isItem ifTrue: [ ^ container addItem: aContainer ].
	(aContainer isEmpty and: [ aContainer isElementBlock not ]) ifFalse: [ container add: aContainer ]
]

{ #category : 'private - rules' }
HTML5OutlineBuilder >> add: aString for: anElement [
	"An li element stays an item of its list."

	| block |
	block := HTML5RawBlock new
		         element: anElement;
		         ruled: aString;
		         yourself.
	(HTML5Display isBlock: anElement) ifFalse: [ ^ aString ifNotEmpty: [ self openRun addRaw: (self inLine: aString) ] ].
	self blockBoundary.
	aString ifEmpty: [ ^ self ].
	(mode isNil and: [ table isNil ]) ifFalse: [
			self openRun addRaw: (self inLine: aString).
			^ self blockBoundary ].
	(container isList and: [ anElement name == #li ])
		ifTrue: [
				container addItem: (HTML5ItemBlock new
						 add: block;
						 yourself) ]
		ifFalse: [ container add: block ]
]

{ #category : 'visiting - tables' }
HTML5OutlineBuilder >> addCell: anElement contents: aString [

	| cell |
	cell := HTML5TableCell new.
	cell element: anElement.
	cell contents: aString isHeader: anElement name == #th alignment: (self alignmentOf: anElement).
	#( 'colspan' 'rowspan' ) do: [ :each | (survey spans: anElement by: each) ifTrue: [ writer lose: anElement attribute: each ] ].
	table addCell: cell columns: (survey spanOf: anElement by: 'colspan') rows: (survey spanOf: anElement by: 'rowspan')
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> addCode: aString of: anElement [

	container add: (HTML5CodeBlock new
			 element: anElement;
			 contents: aString language: (self languageOf: anElement);
			 yourself)
]

{ #category : 'building' }
HTML5OutlineBuilder >> addHeading: aRun [

	| heading |
	heading := HTML5HeadingBlock new
		           contents: (speller lineOf: aRun) level: mode;
		           yourself.
	(mode < 3 and: [ writer underlinesHeadings or: [ aRun hasBreaks ] ]) ifTrue: [ heading underlined: (speller textOf: aRun) ].
	container add: heading
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> addInlineCode: aString [
	"White space at the edges goes out of the code, as it does with an emphasis."

	| text |
	text := writer preservesSpacesInCode
		        ifTrue: [
				        aString collect: [ :each |
						        (Whitespace includes: each)
							        ifTrue: [ Space ]
							        ifFalse: [ each ] ] ]
		        ifFalse: [ self collapsed: aString ].
	text ifEmpty: [ ^ self visitText: (HTML5Text with: aString) ].
	writer preservesSpacesInCode ifTrue: [ ^ self openRun addCode: text ].
	(Whitespace includes: aString first) ifTrue: [ self openRun addText: ' ' ].
	self openRun addCode: text.
	(Whitespace includes: aString last) ifTrue: [ run addText: ' ' ]
]

{ #category : 'visiting - tables' }
HTML5OutlineBuilder >> addMarkupOf: anElement [
	"The element stays as HTML with all that is in it."

	self blockBoundary.
	mode == #cell ifTrue: [ ^ self openRun addRaw: (inlineMarkup markupOf: anElement) ].
	container add: (HTML5RawBlock new
			 node: anElement markup: blockMarkup;
			 yourself)
]

{ #category : 'building' }
HTML5OutlineBuilder >> addText: aRun [
	"A text that a reader would take for a block of HTML is written as one."

	| isFirst text |
	isFirst := container isItem and: [ container isEmpty ].
	text := speller textOf: aRun startsItem: isFirst followsBox: (isFirst and: [ container task isNotNil ]).
	text ifNil: [ ^ self addTextAsMarkup: aRun ].
	container add: (HTML5TextBlock new
			 contents: text;
			 isParagraph: isParagraph;
			 yourself)
]

{ #category : 'building' }
HTML5OutlineBuilder >> addTextAsMarkup: aRun [

	| text |
	text := (HTML5MarkupSpeller for: writer) markupOf: aRun.
	(isParagraph or: [ (text beginsWith: '<') not or: [ (HTML5MarkupStart is: text afterText: false) not ] ]) ifTrue: [
		text := '<p>' , text , '</p>' ].
	container add: (HTML5RawBlock new
			 contents: text startState: ((HTML5MarkupStart is: text afterText: true)
					  ifTrue: [ #block ]
					  ifFalse: [ #text ])
			 endState: #raw;
			 yourself)
]

{ #category : 'visiting - tables' }
HTML5OutlineBuilder >> alignmentOf: anElement [
	"Answer how the text of the cell is aligned, or nil. The attribute is old, and what GitHub writes."

	| value style start |
	value := anElement attributeAt: 'align' ifAbsent: [ '' ].
	style := anElement attributeAt: 'style' ifAbsent: [ '' ].
	start := style findString: 'text-align:' startingAt: 1 caseSensitive: false.
	start > 0 ifTrue: [ value := (style allButFirst: start + 10) copyUpTo: $; ].
	value := HTML5Characters lowercase: value trim.
	^ (#( 'left' 'right' 'center' ) includes: value) ifTrue: [ value asSymbol ]
]

{ #category : 'building' }
HTML5OutlineBuilder >> blockBoundary [
	"A block that cannot stand in a heading ends it, when the heading has some text already."

	(mode isNil or: [ mode == #cell or: [ run isNil or: [ run isEmpty ] ] ]) ifTrue: [ ^ self plainBoundary ].
	self endRun.
	mode := nil
]

{ #category : 'accessing' }
HTML5OutlineBuilder >> blocksOf: aNode [
	"Answer a container with the blocks of the node. Of a document that is what its body has."

	| node |
	node := aNode isDocument
		        ifTrue: [ aNode body ]
		        ifFalse: [ aNode ].
	node ifNil: [ ^ HTML5ContainerBlock new ].
	isScripting := node root isScripting.
	survey := HTML5OutlineSurvey of: node rules: writer rules.
	aNode isDocument
		ifTrue: [ self visitChildrenOf: node then: [ ] ]
		ifFalse: [ self visit: node ].
	[ nodes isEmpty ] whileFalse: [ self visitNext ].
	self endRun.
	container finish.
	^ container
]

{ #category : 'building' }
HTML5OutlineBuilder >> checkTaskOf: anItem [
	"GitHub takes [ ] for a box only when some text follows in the same line. Without it the box is an element as any other."

	| following |
	(anItem task isNotNil and: [ writer needsTextAfterBox ]) ifFalse: [ ^ self ].
	(anItem blocks isNotEmpty and: [ anItem firstBlock isTextBlock ]) ifTrue: [ ^ self ].
	anItem removeTask.
	writer keepsMarkup ifFalse: [ ^ writer lose: anItem box ].
	following := anItem removeBlocks.
	self openRun addRaw: (inlineMarkup markupOf: anItem box).
	self endRun.
	following do: [ :each | anItem add: each ]
]

{ #category : 'building' }
HTML5OutlineBuilder >> closeSpan [

	| span |
	span := spans removeLast.
	openKinds remove: span kind.
	run ifNotNil: [ run end: span ].
	(span isLink and: [ span isWritten not ]) ifTrue: [ writer lose: span element ]
]

{ #category : 'building' }
HTML5OutlineBuilder >> closedRun [
	"Answer the text that was open, or nil when there is nothing to see."

	| ended |
	run ifNil: [ ^ nil ].
	ended := run.
	run := nil.
	ended finishWith: spans.
	^ (self isVisible: ended) ifTrue: [ ended ]
]

{ #category : 'private' }
HTML5OutlineBuilder >> collapsed: aString [
	"Answer the string with one space for any white space, and none at its edges."

	^ ' ' join: (aString findTokens: Whitespace)
]

{ #category : 'private - rules' }
HTML5OutlineBuilder >> collect: anElement for: aRule [

	| part count |
	part := self part.
	count := writer losses size.
	self startPart.
	self visitChildrenOf: anElement then: [
			| text |
			self endRun.
			container finish.
			text := aRule textFor: anElement content: (writer textOfBlocks: container).
			results at: anElement put: text.
			text ifNil: [ writer forgetLossesAfter: count ].
			self part: part.
			self visitElement: anElement ]
]

{ #category : 'building' }
HTML5OutlineBuilder >> endContainer: aBlock [
	"A part of an element with only one line of text stays in one line."

	(aBlock isElementBlock and: [ aBlock isPart and: [ aBlock isEmpty ] ]) ifTrue: [
		self closedRun ifNotNil: [ :ended | aBlock line: ((HTML5MarkupSpeller for: writer) markupOf: ended) ] ].
	self endRun.
	aBlock isItem
		ifTrue: [ self checkTaskOf: aBlock ]
		ifFalse: [ aBlock finish ]
]

{ #category : 'building' }
HTML5OutlineBuilder >> endRun [
	"The text that is open becomes a block, if a reader can see something of it."

	| ended |
	run ifNil: [ ^ self ].
	ended := self closedRun.
	ended ifNil: [ ^ self ].
	mode ifNil: [ self addText: ended ] ifNotNil: [ self addHeading: ended ]
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> hasMarkup: anElement [

	anElement elementsDo: [ :each | each name == #span ifFalse: [ ^ true ] ].
	^ false
]

{ #category : 'private - rules' }
HTML5OutlineBuilder >> inLine: aString [
	"A heading and a cell have no lines."

	^ mode ifNil: [ aString ] ifNotNil: [ aString copyReplaceAll: String lf with: ' ' ]
]

{ #category : 'initialization' }
HTML5OutlineBuilder >> initialize [

	super initialize.
	nodes := OrderedCollection new.
	ends := OrderedCollection new.
	results := IdentityDictionary new.
	isInEmptyCode := false.
	self startPart
]

{ #category : 'testing' }
HTML5OutlineBuilder >> isHidden: anElement [
	"Answer whether a browser shows nothing of the element."

	^ (HTML5Display of: anElement scripting: isScripting) == #none or: [ anElement includesAttribute: 'hidden' ]
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> isPlaceForTask [
	"Answer whether nothing comes before this place in an item of a list."

	^ writer isGitHub and: [
			  mode isNil and: [
				  container isItem and: [ container isEmpty and: [ container task isNil and: [ run isNil or: [ run isEmpty ] ] ] ] ] ]
]

{ #category : 'testing' }
HTML5OutlineBuilder >> isVisible: aRun [
	"Answer whether there is something to see in the text. Its first line is not empty then."

	aRun dropBreaksAtStart.
	^ aRun isInvisible not
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> languageOf: anElement [
	"Pages name the language of a code in a class, language-c or lang-c. The standard shows it on the code element in the pre element."

	| code |
	code := anElement childElements size = 1
		        ifTrue: [ anElement childElements first ]
		        ifFalse: [ anElement ].
	{
		code.
		anElement } do: [ :each |
			each classes do: [ :name |
					(name beginsWith: 'language-') ifTrue: [ ^ (name allButFirst: 9) ifEmpty: [ nil ] ].
					(name beginsWith: 'lang-') ifTrue: [ ^ (name allButFirst: 5) ifEmpty: [ nil ] ] ] ].
	^ nil
]

{ #category : 'visiting - tables' }
HTML5OutlineBuilder >> loseHeadersIn: aTable [
	"Markdown has headers in the first line only."

	aTable rows do: [ :row | row do: [ :each | each isHeader ifTrue: [ writer lose: each element ] ] ]
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> loseMarkupIn: anElement [

	anElement elementsDo: [ :each |
			(self isHidden: each)
				ifTrue: [ self skip: each ]
				ifFalse: [ (#( br code div font p samp span tt ) includes: each name) ifFalse: [ writer lose: each ] ] ]
]

{ #category : 'building' }
HTML5OutlineBuilder >> openRun [
	"Answer the text that is open, or a new one. The emphases that are open start again in it."

	run ifNotNil: [ ^ run ].
	run := HTML5InlineRun new.
	spans do: [ :each | run start: each ].
	^ run
]

{ #category : 'building' }
HTML5OutlineBuilder >> openRunForSpan [
	"The span is one of those that start with a new run."

	run ifNil: [ self openRun ] ifNotNil: [ run start: spans last ]
]

{ #category : 'building' }
HTML5OutlineBuilder >> openSpan: aSpan [

	spans addLast: aSpan.
	openKinds add: aSpan kind.
	aSpan staysEmpty ifTrue: [ ^ self openRunForSpan ].
	run ifNotNil: [ run start: aSpan ]
]

{ #category : 'private - rules' }
HTML5OutlineBuilder >> part [
	"Answer all that is open, to go back to it with part:."

	^ {
		  container.
		  mode.
		  isParagraph.
		  run.
		  spans.
		  openKinds.
		  table }
]

{ #category : 'private - rules' }
HTML5OutlineBuilder >> part: anArray [

	container := anArray at: 1.
	mode := anArray at: 2.
	isParagraph := anArray at: 3.
	run := anArray at: 4.
	spans := anArray at: 5.
	openKinds := anArray at: 6.
	table := anArray at: 7
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> pictureTextOf: anElement [

	^ HTML5InnerText new textInside: anElement
]

{ #category : 'building' }
HTML5OutlineBuilder >> plainBoundary [
	"An element that starts or ends here is on a line of its own."

	mode ifNil: [ ^ self endRun ].
	run ifNil: [ ^ self ].
	mode == #cell
		ifTrue: [ run requestBreak ]
		ifFalse: [ run requestSpace ]
]

{ #category : 'visiting' }
HTML5OutlineBuilder >> skip: anElement [
	"What is never shown is no loss, but what an attribute hides can be one."

	(HTML5Display isNeverShown: anElement) ifFalse: [ writer lose: anElement ]
]

{ #category : 'private - rules' }
HTML5OutlineBuilder >> startPart [
	"Nothing is open."

	container := HTML5ContainerBlock new.
	mode := nil.
	isParagraph := false.
	run := nil.
	spans := OrderedCollection new.
	openKinds := Bag new.
	table := nil
]

{ #category : 'visiting' }
HTML5OutlineBuilder >> textOfCode: anElement [
	"Answer the text on the screen when something is hidden or a line break is in the code, with the white space at the edges."

	| text shown |
	text := anElement text.
	(anElement firstElementSelect: [ :each | (self isHidden: each) or: [ each name == #br ] ]) ifNil: [ ^ text ].
	shown := HTML5InnerText new textInside: anElement.
	(text isEmpty or: [ shown isEmpty ]) ifTrue: [ ^ shown ].
	^ String streamContents: [ :stream |
			  (Whitespace includes: text first) ifTrue: [ stream space ].
			  stream nextPutAll: shown.
			  (Whitespace includes: text last) ifTrue: [ stream space ] ]
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> titleOf: anElement [

	^ (self collapsed: (anElement attributeAt: 'title' ifAbsent: [ ^ nil ])) ifEmpty: [ nil ]
]

{ #category : 'visiting' }
HTML5OutlineBuilder >> visit: aNode [

	aNode isText ifTrue: [ ^ self visitText: aNode ].
	aNode isElement ifTrue: [ ^ self visitElement: aNode ].
	aNode isFragment ifTrue: [ ^ self visitChildrenOf: aNode then: [ ] ].
	(aNode isComment or: [ aNode isProcessingInstruction ]) ifTrue: [ self visitComment: aNode ]
]

{ #category : 'private - rules' }
HTML5OutlineBuilder >> visit: anElement by: aRule [
	"Answer whether the rule has a text for the element. A rule that needs what is in the element gets it first, and then the element comes a second time."

	(results includesKey: anElement) ifFalse: [
			aRule needsContent ifTrue: [
					self collect: anElement for: aRule.
					^ true ].
			results at: anElement put: (aRule textFor: anElement content: nil) ].
	^ (results at: anElement) ifNil: [ false ] ifNotNil: [ :text |
			  self add: text for: anElement.
			  true ]
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> visitAbbreviation: anElement [

	<elements: #( abbr acronym )>
	(anElement includesAttribute: 'title') ifFalse: [ ^ self visitPlain: anElement ].
	self visitMarkup: anElement
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> visitBreak: anElement [

	<elements: #( br )>
	run ifNotNil: [ run addBreak ]
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> visitBulletList: anElement [

	<elements: #( ul menu dir )>
	self visitContainer: HTML5ListBlock new of: anElement
]

{ #category : 'visiting - tables' }
HTML5OutlineBuilder >> visitCaption: anElement [
	"It becomes a text above the table."

	<elements: #( caption )>
	self visitPlain: anElement
]

{ #category : 'visiting - tables' }
HTML5OutlineBuilder >> visitCell: anElement [

	<elements: #( td th )>
	table ifNil: [ ^ self visitPlain: anElement ].
	self endRun.
	mode := #cell.
	self visitChildrenOf: anElement then: [
			| ended |
			ended := self closedRun.
			mode := nil.
			self addCell: anElement contents: (ended ifNil: [ '' ] ifNotNil: [ speller cellOf: ended ]) ]
]

{ #category : 'visiting' }
HTML5OutlineBuilder >> visitChildrenOf: aNode then: aBlock [
	"The children come next, and then the block is evaluated."

	nodes addLast: aNode firstChild.
	ends addLast: aBlock
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> visitCode: anElement [
	"Code in Markdown is only text."

	<elements: #( code tt samp )>
	((self hasMarkup: anElement) and: [ writer keepsMarkup ]) ifTrue: [
		^ self visitSpan: (HTML5InlineSpan kind: #html element: anElement) ].
	self loseMarkupIn: anElement.
	self addInlineCode: (self textOfCode: anElement)
]

{ #category : 'visiting' }
HTML5OutlineBuilder >> visitComment: aNode [
	"A browser shows neither a comment nor an instruction."

	
]

{ #category : 'building' }
HTML5OutlineBuilder >> visitContainer: aBlock of: anElement [

	| outer isInParagraph |
	self blockBoundary.
	aBlock element: anElement.
	outer := container.
	isInParagraph := isParagraph.
	isParagraph := false.
	container := aBlock.
	self visitChildrenOf: anElement then: [
			self endContainer: aBlock.
			container := outer.
			isParagraph := isInParagraph.
			self add: aBlock ]
]

{ #category : 'visiting' }
HTML5OutlineBuilder >> visitElement: anElement [

	| rule |
	rule := survey ruleFor: anElement.
	(rule isNotNil and: [ self visit: anElement by: rule ]) ifTrue: [ ^ self ].
	(self isHidden: anElement) ifTrue: [ ^ self skip: anElement ].
	anElement isHTML ifFalse: [ ^ self visitForeign: anElement ].
	self perform: (self class handlers at: anElement name ifAbsent: [ #visitUnknown: ]) with: anElement
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> visitElementBlock: anElement [
	"Markdown has no form for these, but their blocks can be Markdown between the tags."

	<elements: #( details dl )>
	writer keepsMarkup ifFalse: [
			writer lose: anElement.
			^ self visitPlain: anElement ].
	self
		visitContainer: (HTML5ElementBlock new
				 startTag: (blockMarkup startTagOf: anElement);
				 yourself)
		of: anElement
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> visitElementPart: anElement [
	"One line of text goes between the tags as HTML. In a cell of a table there is no place for them."

	<elements: #( summary dt dd )>
	| part |
	(container isElementBlock and: [ mode ~~ #cell ]) ifFalse: [ ^ self visitPartAsText: anElement ].
	part := HTML5ElementBlock new.
	part startTag: (blockMarkup startTagOf: anElement).
	self blockBoundary.
	self visitContainer: part of: anElement
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> visitEmbedded: anElement [

	<elements: #( audio button embed iframe math meter object progress select textarea video )>
	writer keepsMarkup ifTrue: [ ^ self openRun addRaw: (inlineMarkup markupOf: anElement) ].
	writer lose: anElement.
	anElement name == #button ifTrue: [ self visitPlain: anElement ]
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> visitEmphasis: anElement [

	<elements: #( em i cite dfn var )>
	self visitSpan: (HTML5InlineSpan kind: #emphasis element: anElement)
]

{ #category : 'visiting' }
HTML5OutlineBuilder >> visitEmptyCode: anElement [
	"An image or a field in it is still something to see. Code in it is empty too, and I do not look for its text again."

	isInEmptyCode := true.
	self visitChildrenOf: anElement then: [
			self plainBoundary.
			isInEmptyCode := false ]
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> visitForeign: anElement [
	"A picture made of elements of SVG has too many of them for a text."

	anElement isMathML ifTrue: [ ^ self visitEmbedded: anElement ].
	self visitPicture: anElement
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> visitHeading: anElement [

	<elements: #( h1 h2 h3 h4 h5 h6 )>
	| outer |
	self blockBoundary.
	mode == #cell ifTrue: [ ^ self visitPlain: anElement ].
	outer := mode.
	mode := anElement name last digitValue.
	self visitChildrenOf: anElement then: [
			self endRun.
			mode := outer ]
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> visitImage: anElement [
	"Without an address there is only the text that stands for the image. Without that text there may be nothing at all."

	<elements: #( img image )>
	| address text |
	address := anElement attributeAt: 'src' ifAbsent: [ '' ].
	text := self collapsed: (anElement attributeAt: 'alt' ifAbsent: [ '' ]).
	((address allSatisfy: [ :each | Whitespace includes: each ]) or: [ text isEmpty and: [ writer showsImages not ] ]) ifTrue: [
			writer lose: anElement.
			text ifNotEmpty: [ self openRun addText: text ].
			^ self ].
	self openRun addToken: (HTML5InlineImage new
			 address: (writer addressOf: address) alternative: text title: (self titleOf: anElement);
			 yourself)
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> visitInput: anElement [

	<elements: #( input )>
	| type |
	type := HTML5Characters lowercase: (anElement attributeAt: 'type' ifAbsent: [ '' ]).
	(type = 'checkbox' and: [ self isPlaceForTask ]) ifFalse: [ ^ self visitEmbedded: anElement ].
	container
		task: ((anElement includesAttribute: 'checked')
				 ifTrue: [ #done ]
				 ifFalse: [ #open ])
		of: anElement
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> visitItem: anElement [

	<elements: #( li )>
	(anElement includesAttribute: 'value') ifTrue: [ writer lose: anElement attribute: 'value' ].
	self visitContainer: HTML5ItemBlock new of: anElement
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> visitLink: anElement [
	"An element without an address is only a place to go to."

	<elements: #( a )>
	| span |
	anElement attributeAt: 'href' ifAbsent: [ ^ self visitPlain: anElement ].
	span := HTML5InlineSpan kind: #link element: anElement.
	span address: (writer addressOf: (anElement attributeAt: 'href')) title: (self titleOf: anElement).
	self visitSpan: span
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> visitMarkup: anElement [
	"These elements say something that Markdown has no signs for."

	<elements: #( sub sup ins mark kbd u bdo ruby rb rtc )>
	writer keepsMarkup ifTrue: [ ^ self visitSpan: (HTML5InlineSpan kind: #html element: anElement) ].
	writer lose: anElement.
	self visitPlain: anElement
]

{ #category : 'visiting' }
HTML5OutlineBuilder >> visitNext [

	| node |
	node := nodes last.
	node ifNil: [
			nodes removeLast.
			^ ends removeLast value ].
	nodes at: nodes size put: node nextSibling.
	self visit: node
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> visitNumberedList: anElement [
	"The numbers go up by one from the first, and that one is not below 0."

	<elements: #( ol )>
	| start |
	start := HTML5Display numberIn: (anElement attributeAt: 'start' ifAbsent: [ '1' ]) ifNone: [ 1 ].
	(start between: 0 and: 999999999) ifFalse: [
			writer lose: anElement attribute: 'start'.
			start := 1 ].
	(anElement includesAttribute: 'reversed') ifTrue: [ writer lose: anElement attribute: 'reversed' ].
	(anElement attributeAt: 'type' ifAbsent: [ '1' ]) = '1' ifFalse: [ writer lose: anElement attribute: 'type' ].
	self visitContainer: (HTML5ListBlock orderedFrom: start) of: anElement
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> visitParagraph: anElement [

	<elements: #( p )>
	| isInParagraph |
	mode ifNotNil: [ ^ self visitPlain: anElement ].
	self endRun.
	isInParagraph := isParagraph.
	isParagraph := true.
	self visitChildrenOf: anElement then: [
			self endRun.
			isParagraph := isInParagraph ]
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> visitPartAsText: anElement [

	(anElement name == #dd and: [ writer indentsDescriptions and: [ mode isNil ] ]) ifFalse: [ ^ self visitPlain: anElement ].
	self visitContainer: HTML5IndentedBlock new of: anElement
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> visitPicture: anElement [

	<elements: #( canvas marquee frameset frame )>
	writer lose: anElement.
	anElement name == #canvas ifFalse: [ self visitText: (HTML5Text with: (self pictureTextOf: anElement)) ]
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> visitPlain: anElement [
	"Markdown has no name for what these are, but for what is in them."

	<elements:
	#( address article aside bdi big body center data div fieldset figcaption figure font footer form header hgroup html label legend
	   main nav nobr noscript optgroup option output picture search section small source span time track wbr )>
	(HTML5Display isBlock: anElement) ifFalse: [ ^ self visitChildrenOf: anElement then: [ ] ].
	self plainBoundary.
	self visitChildrenOf: anElement then: [ self plainBoundary ]
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> visitPreformatted: anElement [
	"The text of the code is that on the screen, and has no emphasis or links. A reader takes a carriage return for the end of a line."

	<elements: #( pre listing xmp plaintext )>
	| text |
	isInEmptyCode ifTrue: [ ^ self visitPlain: anElement ].
	self blockBoundary.
	text := (HTML5InnerText new textInside: anElement) withUnixLineEndings.
	(text endsWith: String lf) ifTrue: [ text := text allButLast ].
	text ifEmpty: [ ^ self visitEmptyCode: anElement ].
	self loseMarkupIn: anElement.
	self addCode: text of: anElement
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> visitQuotation: anElement [

	<elements: #( q )>
	self openRun addText: (String with: (Character value: 8220)).
	self visitChildrenOf: anElement then: [ self openRun addText: (String with: (Character value: 8221)) ]
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> visitQuote: anElement [

	<elements: #( blockquote )>
	self visitContainer: HTML5QuoteBlock new of: anElement
]

{ #category : 'visiting - tables' }
HTML5OutlineBuilder >> visitRow: anElement [

	<elements: #( tr )>
	table ifNil: [ ^ self visitPlain: anElement ].
	table addRow.
	self visitChildrenOf: anElement then: [ table endRow ]
]

{ #category : 'visiting - tables' }
HTML5OutlineBuilder >> visitRowGroup: anElement [

	<elements: #( thead tbody tfoot )>
	table ifNil: [ ^ self visitPlain: anElement ].
	table startSection: anElement name.
	self visitChildrenOf: anElement then: [ table startSection: #tbody ]
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> visitRubyText: anElement [
	"How to say the word before it."

	<elements: #( rt )>
	writer keepsMarkup ifTrue: [ ^ self visitMarkup: anElement ].
	self openRun addText: '('.
	self visitChildrenOf: anElement then: [ self openRun addText: ')' ]
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> visitRule: anElement [

	<elements: #( hr )>
	self blockBoundary.
	container add: (HTML5RuleBlock new
			 element: anElement;
			 yourself)
]

{ #category : 'visiting - tables' }
HTML5OutlineBuilder >> visitSimpleTable: anElement [

	| outer own |
	self blockBoundary.
	outer := table.
	own := HTML5TableBlock new
		       element: anElement;
		       yourself.
	table := own.
	self visitChildrenOf: anElement then: [
			self endRun.
			table := outer.
			self loseHeadersIn: own.
			own isEmpty ifFalse: [ container add: own ] ]
]

{ #category : 'building' }
HTML5OutlineBuilder >> visitSpan: aSpan [
	"An emphasis in one of the same kind changes nothing."

	(aSpan kind ~~ #html and: [ openKinds includes: aSpan kind ]) ifTrue: [ ^ self visitChildrenOf: aSpan element then: [ ] ].
	self openSpan: aSpan.
	self visitChildrenOf: aSpan element then: [ self closeSpan ]
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> visitStrike: anElement [

	<elements: #( del s strike )>
	self visitSpan: (HTML5InlineSpan kind: #strike element: anElement)
]

{ #category : 'visiting - inlines' }
HTML5OutlineBuilder >> visitStrong: anElement [

	<elements: #( strong b )>
	self visitSpan: (HTML5InlineSpan kind: #strong element: anElement)
]

{ #category : 'visiting - tables' }
HTML5OutlineBuilder >> visitTable: anElement [
	"A table that is only there for the layout is no table for a reader."

	<elements: #( table )>
	(#( 'presentation' 'none' ) includes: (anElement attributeAt: 'role' ifAbsent: [ '' ])) ifTrue: [
		^ self visitTableAsBlocks: anElement ].
	(writer isGitHub and: [ mode isNil and: [ (survey isComplex: anElement) not ] ]) ifTrue: [
		(writer keepsMarkup and: [ survey isSpanned: anElement ]) ifFalse: [ ^ self visitSimpleTable: anElement ] ].
	writer keepsMarkup ifTrue: [ ^ self addMarkupOf: anElement ].
	writer lose: anElement.
	self visitTableAsBlocks: anElement
]

{ #category : 'visiting - tables' }
HTML5OutlineBuilder >> visitTableAsBlocks: anElement [

	| outer |
	outer := table.
	table := nil.
	self plainBoundary.
	self visitChildrenOf: anElement then: [
			self plainBoundary.
			table := outer ]
]

{ #category : 'visiting' }
HTML5OutlineBuilder >> visitText: aText [
	"White space between two blocks is nothing."

	(run isNil and: [ aText isBlank ]) ifTrue: [ ^ self ].
	self openRun addText: aText data
]

{ #category : 'visiting - blocks' }
HTML5OutlineBuilder >> visitUnknown: anElement [

	writer lose: anElement.
	self visitPlain: anElement
]

{ #category : 'initialization' }
HTML5OutlineBuilder >> writer: aWriter speller: aSpeller [

	writer := aWriter.
	speller := aSpeller.
	blockMarkup := HTML5MarkupWriter for: aWriter.
	inlineMarkup := HTML5MarkupWriter for: aWriter.
	inlineMarkup isInline: true
]
