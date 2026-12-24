"
I build the tree from the tokens: the tree construction stage of the HTML Standard (13.2.6). I hold what its rules share, and do what they say in one phrase, such as inserting an element or generating the implied end tags. The rules themselves are in the subclasses of `HTML5InsertionMode`, one for each mode, and in `HTML5ForeignContent`.

The tokenizer gives me the characters in runs, not one by one. The rules give the same tree for a run, because each of them does the same for all characters that are not whitespace.

```smalltalk
| builder |
builder := HTML5TreeBuilder new.
(HTML5Tokenizer on: '<p>Hi' sink: builder) in: [ :tokenizer |
	builder tokenizer: tokenizer.
	tokenizer run ].
builder document body firstChild name. ""#p""
```

Use `HTML5Parser` rather than me.
"
Class {
	#name : 'HTML5TreeBuilder',
	#superclass : 'Object',
	#instVars : [
		'tokenizer',
		'document',
		'stack',
		'formatting',
		'modes',
		'mode',
		'originalMode',
		'templateModes',
		'foreignContent',
		'context',
		'headEntry',
		'formEntry',
		'formElement',
		'isFramesetOk',
		'isFosterParenting',
		'skipsNewline',
		'isScripting',
		'allowsShadowRoots',
		'container',
		'reference',
		'markers',
		'metaListener',
		'selectedContents'
	],
	#category : 'HTML5-Tree Construction',
	#package : 'HTML5',
	#tag : 'Tree Construction'
}

{ #category : 'elements' }
HTML5TreeBuilder >> addAttributesOf: aTag to: anElement [
	"A second html or body tag only adds the attributes that the element does not have."

	aTag attributes ifNotNil: [ :all |
		all do: [ :each | (anElement includesAttribute: each name) ifFalse: [ anElement attributes add: each ] ] ]
]

{ #category : 'accessing' }
HTML5TreeBuilder >> adjustedCurrent [
	"13.2.4.2: the adjusted current node, which is the context of a fragment while only the root is open"

	^ (context isNotNil and: [ stack last == stack first ])
		  ifTrue: [ context ]
		  ifFalse: [ stack last ]
]

{ #category : 'initialization' }
HTML5TreeBuilder >> allowsShadowRoots: aBoolean [

	allowsShadowRoots := aBoolean
]

{ #category : 'private' }
HTML5TreeBuilder >> canHaveShadowRoot: anElement [
	"The DOM Standard, attach a shadow root: some elements of HTML can, and those with a valid custom element name."

	(anElement isHTML and: [ anElement shadowRoot isNil ]) ifFalse: [ ^ false ].
	(#( article aside blockquote body div footer h1 h2 h3 h4 h5 h6 header main nav p section span ) includes: anElement name)
		ifTrue: [ ^ true ].
	^ (anElement name includes: $-) and: [
			  (#( 'annotation-xml' 'color-profile' 'font-face' 'font-face-src' 'font-face-uri' 'font-face-format' 'font-face-name'
			      'missing-glyph' ) includes: anElement name) not ]
]

{ #category : 'templates' }
HTML5TreeBuilder >> changeTemplateMode: aSymbol [
	"13.2.6.4.16 The 'in template' insertion mode: the first tag in a template tells what it is for."

	templateModes
		removeLast;
		addLast: aSymbol.
	self switchTo: aSymbol
]

{ #category : 'tokens' }
HTML5TreeBuilder >> charactersIn: aString from: start to: stop [

	skipsNewline ifTrue: [
			skipsNewline := false.
			(aString at: start) == Character lf ifTrue: [
				^ start < stop ifTrue: [ self rulesForCharacters charactersIn: aString from: start + 1 to: stop ] ] ].
	self rulesForCharacters charactersIn: aString from: start to: stop
]

{ #category : 'formatting' }
HTML5TreeBuilder >> clearToMarker [
	"13.2.4.3: clear the list of active formatting elements up to the last marker"

	formatting := formatting previous ifNil: [ HTML5FormattingSegment new ]
]

{ #category : 'closing' }
HTML5TreeBuilder >> close: anEntry [
	"Generate implied end tags, and pop until this entry has been popped. An element inside it that is still open then is an error."

	self generateImpliedEndTagsExcept: anEntry kind name.
	self popTo: anEntry
]

{ #category : 'closing' }
HTML5TreeBuilder >> closeParagraph [
	"If the stack of open elements has a p element in button scope, then close a p element."

	(stack inButtonScope: #p) ifNotNil: [ :entry | self close: entry ]
]

{ #category : 'tokens' }
HTML5TreeBuilder >> comment: aString [

	skipsNewline := false.
	self rules comment: aString
]

{ #category : 'accessing' }
HTML5TreeBuilder >> current [
	"Answer the entry of the current node."

	^ stack last
]

{ #category : 'private' }
HTML5TreeBuilder >> declaresShadowRoot: aTag [

	^ (aTag attributeAt: 'shadowrootmode')
		  ifNil: [ false ]
		  ifNotNil: [ :value | #( 'open' 'closed' ) includes: (HTML5Characters lowercase: value) ]
]

{ #category : 'tokens' }
HTML5TreeBuilder >> doctype: aToken [

	skipsNewline := false.
	self rules doctype: aToken
]

{ #category : 'accessing' }
HTML5TreeBuilder >> document [

	^ document
]

{ #category : 'tokens' }
HTML5TreeBuilder >> endOfFile [

	mode endOfFile.
	selectedContents finish
]

{ #category : 'tokens' }
HTML5TreeBuilder >> endTag: aTag [

	skipsNewline := false.
	self rules endTag: aTag
]

{ #category : 'templates' }
HTML5TreeBuilder >> endTemplate [
	"13.2.6.4.4 The 'in head' insertion mode: an end tag whose tag name is template"

	| entry |
	entry := stack lastNamed: #template.
	entry ifNil: [ ^ self error: #'unexpected-end-tag' ].
	self generateAllImpliedEndTags.
	stack last == entry ifFalse: [ self error: #'end-tag-with-unclosed-elements' ].
	entry isPatch ifTrue: [ entry finish ].
	self popTemplate: entry
]

{ #category : 'private' }
HTML5TreeBuilder >> entryFor: aTemplate tag: aTag container: aNode [

	^ HTML5OpenElement new
		  element: aTemplate kind: (HTML5ElementKind html: #template) tag: aTag;
		  container: aNode reference: nil;
		  yourself
]

{ #category : 'private' }
HTML5TreeBuilder >> entryForContext: anElement [

	| name kind |
	name := HTML5NameTable default nameFor: anElement name.
	kind := anElement isHTML
		        ifTrue: [ HTML5ElementKind html: name ]
		        ifFalse: [
				        anElement isSVG
					        ifTrue: [ HTML5ElementKind svg: name ]
					        ifFalse: [ HTML5ElementKind mathml: name ] ].
	^ HTML5OpenElement new
		  element: anElement kind: kind tag: (HTML5Tag new
				   name: name;
				   attributes: anElement attributes;
				   yourself);
		  yourself
]

{ #category : 'errors' }
HTML5TreeBuilder >> error: aCode [
	"The error is where the current token starts."

	tokenizer errors add: aCode at: tokenizer tokenStart
]

{ #category : 'places' }
HTML5TreeBuilder >> findFosterPlace [
	"Content that may not be in a table goes before the table."

	| entry parent |
	entry := stack last tableScopeBoundary.
	parent := entry element parent.
	((entry isNamed: #table) and: [ parent isNotNil ]) ifTrue: [
			container := parent.
			^ reference := entry element ].
	self findPlaceInside: ((entry isNamed: #table)
			 ifTrue: [ entry above ]
			 ifFalse: [ entry ])
]

{ #category : 'places' }
HTML5TreeBuilder >> findPlaceIn: anEntry [
	"13.2.6.1: the appropriate place for inserting a node. A new node goes into the container, before the reference or at the end."

	(isFosterParenting and: [ anEntry isNamedOneOf: #( table tbody tfoot thead tr ) ])
		ifTrue: [ self findFosterPlace ]
		ifFalse: [ self findPlaceInside: anEntry ]
]

{ #category : 'places' }
HTML5TreeBuilder >> findPlaceInside: anEntry [
	"Another patch can have removed the end marker of this one. Then the nodes go to the end of the container."

	container := anEntry container.
	reference := anEntry reference.
	(reference isNotNil and: [ reference parent ~~ container ]) ifTrue: [ reference := nil ]
]

{ #category : 'accessing' }
HTML5TreeBuilder >> formEntry [
	"Answer the entry of the form element pointer, or nil. That of a fragment can be a form around the fragment, which has no entry."

	^ formEntry
]

{ #category : 'accessing' }
HTML5TreeBuilder >> formEntry: anEntry [
	"The form element pointer, or nil."

	formEntry := anEntry.
	formElement := anEntry ifNotNil: [ anEntry element ]
]

{ #category : 'accessing' }
HTML5TreeBuilder >> formatting [
	"Answer the part of the list of active formatting elements after its last marker."

	^ formatting
]

{ #category : 'places' }
HTML5TreeBuilder >> fosterParentWhile: aBlock [

	isFosterParenting := true.
	aBlock value.
	isFosterParenting := false
]

{ #category : 'changing' }
HTML5TreeBuilder >> framesetNotOk [

	isFramesetOk := false
]

{ #category : 'changing' }
HTML5TreeBuilder >> framesetOk [

	isFramesetOk := true
]

{ #category : 'closing' }
HTML5TreeBuilder >> generateAllImpliedEndTags [
	"13.2.6.3: generate all implied end tags thoroughly"

	[ stack last kind hasThoroughlyImpliedEndTag ] whileTrue: [ stack pop ]
]

{ #category : 'closing' }
HTML5TreeBuilder >> generateImpliedEndTags [
	"13.2.6.3: generate implied end tags"

	[ stack last kind hasImpliedEndTag ] whileTrue: [ stack pop ]
]

{ #category : 'closing' }
HTML5TreeBuilder >> generateImpliedEndTagsExcept: aSymbol [
	"13.2.6.3: generate implied end tags, except for elements with this name"

	[ stack last kind hasImpliedEndTag and: [ stack last kind name ~~ aSymbol ] ] whileTrue: [ stack pop ]
]

{ #category : 'accessing' }
HTML5TreeBuilder >> hasFormPointer [

	^ formElement isNotNil
]

{ #category : 'accessing' }
HTML5TreeBuilder >> headEntry [

	^ headEntry
]

{ #category : 'accessing' }
HTML5TreeBuilder >> headEntry: anEntry [
	"The head element pointer."

	headEntry := anEntry
]

{ #category : 'initialization' }
HTML5TreeBuilder >> initialize [

	super initialize.
	document := HTML5Document new.
	stack := HTML5OpenElementStack new.
	selectedContents := HTML5SelectedContentUpdater new
		                    stack: stack;
		                    yourself.
	formatting := HTML5FormattingSegment new.
	templateModes := OrderedCollection new.
	modes := IdentityDictionary new.
	foreignContent := HTML5ForeignContent new
		                  builder: self;
		                  yourself.
	isFramesetOk := true.
	isFosterParenting := false.
	skipsNewline := false.
	isScripting := true.
	allowsShadowRoots := false.
	self switchTo: #initial
]

{ #category : 'elements' }
HTML5TreeBuilder >> insert: aTag [
	"13.2.6.1: insert an HTML element for the token. Answer its entry."

	^ self insert: aTag with: HTML5OpenElement
]

{ #category : 'private' }
HTML5TreeBuilder >> insert: aTag with: anEntryClass [

	^ self
		  open: (self newElementNamed: aTag name namespace: #html attributes: aTag attributes)
		  kind: (HTML5ElementKind html: aTag name)
		  tag: aTag
		  with: anEntryClass
]

{ #category : 'nodes' }
HTML5TreeBuilder >> insertCharactersIn: aString from: start to: stop [
	"13.2.6.1: insert a character, for a run of them. They join the text before them."

	| previous |
	self findPlaceIn: stack last.
	previous := reference ifNil: [ container lastChild ] ifNotNil: [ reference previousSibling ].
	(previous isNil or: [ previous isText not ]) ifTrue: [
			previous := HTML5Text new.
			container link: previous before: reference ].
	previous append: aString from: start to: stop
]

{ #category : 'nodes' }
HTML5TreeBuilder >> insertComment: aString [

	self
		insertNode: (HTML5Comment new
				 data: aString;
				 yourself)
		in: stack last
]

{ #category : 'nodes' }
HTML5TreeBuilder >> insertComment: aString into: aNode [

	aNode
		link: (HTML5Comment new
				 data: aString;
				 yourself)
		before: nil
]

{ #category : 'elements' }
HTML5TreeBuilder >> insertForeign: aTag namespace: aSymbol [
	"Insert a foreign element for the token, with its names adjusted. A tag that closes itself is right here."

	| name kind |
	HTML5ForeignNames default adjust: aTag namespace: aSymbol.
	name := aSymbol == #svg
		        ifTrue: [ HTML5ForeignNames default elementFor: aTag name ]
		        ifFalse: [ aTag name ].
	kind := aSymbol == #svg
		        ifTrue: [ HTML5ElementKind svg: name ]
		        ifFalse: [ HTML5ElementKind mathml: name ].
	self
		open: (self newElementNamed: name namespace: aSymbol attributes: aTag attributes)
		kind: kind
		tag: aTag
		with: HTML5OpenElement.
	aTag isSelfClosing ifFalse: [ ^ self ].
	aTag acknowledgeSelfClosing.
	stack pop
]

{ #category : 'elements' }
HTML5TreeBuilder >> insertFormatting: aTag [
	"Insert an HTML element, and push it onto the list of active formatting elements."

	formatting push: (self insert: aTag with: HTML5OpenFormattingElement)
]

{ #category : 'formatting' }
HTML5TreeBuilder >> insertMarker [

	formatting := HTML5FormattingSegment new
		              after: formatting;
		              yourself
]

{ #category : 'elements' }
HTML5TreeBuilder >> insertNamed: aSymbol [
	"Insert an HTML element for a start tag without attributes that the page does not have."

	^ self insert: (HTML5Tag new
			   name: aSymbol;
			   yourself)
]

{ #category : 'places' }
HTML5TreeBuilder >> insertNode: aNode in: anEntry [
	"Put the node at the appropriate place for inserting a node, with the entry as the target. It leaves the place it had."

	self findPlaceIn: anEntry.
	container moveNode: aNode before: reference.
	^ aNode
]

{ #category : 'elements' }
HTML5TreeBuilder >> insertOption: aTag [

	selectedContents openOption: (self insert: aTag) before: reference
]

{ #category : 'nodes' }
HTML5TreeBuilder >> insertProcessingInstruction: aTarget data: aString [

	self insertNode: (self newInstruction: aTarget data: aString) in: stack last
]

{ #category : 'nodes' }
HTML5TreeBuilder >> insertProcessingInstruction: aTarget data: aString into: aNode [

	aNode link: (self newInstruction: aTarget data: aString) before: nil
]

{ #category : 'elements' }
HTML5TreeBuilder >> insertRCDATA: aTag [
	"13.2.6.2: the generic RCDATA element parsing algorithm"

	self insertText: aTag state: #rcdataState
]

{ #category : 'elements' }
HTML5TreeBuilder >> insertRawText: aTag [
	"13.2.6.2: the generic raw text element parsing algorithm"

	self insertText: aTag state: #rawtextState
]

{ #category : 'elements' }
HTML5TreeBuilder >> insertRoot: aTag [
	"13.2.6.4.2 The 'before html' insertion mode: the html element goes into the document."

	| root |
	root := self newElementNamed: #html namespace: #html attributes: aTag attributes.
	document link: root before: nil.
	stack push: (HTML5OpenElement new
			 element: root kind: (HTML5ElementKind html: #html) tag: aTag;
			 yourself)
]

{ #category : 'elements' }
HTML5TreeBuilder >> insertSelectedContent: aTag [

	selectedContents openContent: (self insert: aTag)
]

{ #category : 'elements' }
HTML5TreeBuilder >> insertText: aTag state: aState [

	self insert: aTag.
	tokenizer switchTo: aState.
	self switchToTextMode: #text
]

{ #category : 'elements' }
HTML5TreeBuilder >> insertVoid: aTag [
	"Insert an HTML element, and pop it at once. So it need not enter the stack."

	aTag acknowledgeSelfClosing.
	^ self insertNode: (self newElementNamed: aTag name namespace: #html attributes: aTag attributes) in: stack last
]

{ #category : 'testing' }
HTML5TreeBuilder >> isContextNamed: aSymbol [

	^ context isNotNil and: [ context isNamed: aSymbol ]
]

{ #category : 'testing' }
HTML5TreeBuilder >> isFragment [

	^ context isNotNil
]

{ #category : 'testing' }
HTML5TreeBuilder >> isFramesetOk [

	^ isFramesetOk
]

{ #category : 'testing' }
HTML5TreeBuilder >> isInForeignContent [
	"The tokenizer asks, for a CDATA section."

	^ stack last isNotNil and: [ self adjustedCurrent isHTML not ]
]

{ #category : 'testing' }
HTML5TreeBuilder >> isInTemplate [
	"13.2.4.4: is parsing template contents"

	^ (stack lastNamed: #template) isNotNil or: [ self isContextNamed: #template ]
]

{ #category : 'accessing' }
HTML5TreeBuilder >> isScripting [

	^ isScripting
]

{ #category : 'initialization' }
HTML5TreeBuilder >> isScripting: aBoolean [

	isScripting := aBoolean
]

{ #category : 'private' }
HTML5TreeBuilder >> markerNamed: aString in: aNode [
	"Answer the first instruction with this name inside the node, in the order of the document, or nil."

	| candidates |
	candidates := markers at: aString ifAbsent: [ ^ nil ].
	candidates size = 1 ifTrue: [
			^ (candidates anyOne isInside: aNode)
				  ifTrue: [ candidates anyOne ]
				  ifFalse: [ nil ] ].
	aNode descendantsDo: [ :each | (candidates includes: each) ifTrue: [ ^ each ] ].
	^ nil
]

{ #category : 'initialization' }
HTML5TreeBuilder >> metaListener: aBlock [
	"The block gets the tag of each meta element, which can name the encoding of the page."

	metaListener := aBlock
]

{ #category : 'modes' }
HTML5TreeBuilder >> mode [

	^ mode
]

{ #category : 'modes' }
HTML5TreeBuilder >> modeNamed: aSymbol [
	"Answer the rules of the mode, to use them without a change of the mode."

	^ modes at: aSymbol ifAbsentPut: [
			  (HTML5InsertionMode modeClasses at: aSymbol) new
				  builder: self;
				  yourself ]
]

{ #category : 'elements' }
HTML5TreeBuilder >> newElementFor: anEntry [
	"Answer another element for the tag of the formatting element."

	^ self newElementNamed: anEntry tag name namespace: #html attributes: anEntry tag attributes copy
]

{ #category : 'elements' }
HTML5TreeBuilder >> newElementNamed: aString namespace: aSymbol attributes: anHTML5Attributes [

	| class |
	class := (aString == #template and: [ aSymbol == #html ])
		         ifTrue: [ HTML5TemplateElement ]
		         ifFalse: [ HTML5Element ].
	^ class new
		  name: aString namespace: aSymbol attributes: anHTML5Attributes;
		  yourself
]

{ #category : 'private' }
HTML5TreeBuilder >> newInstruction: aTarget data: aString [
	"A template can refer to an instruction marker or start by its name."

	| instruction |
	instruction := HTML5ProcessingInstruction new
		               target: aTarget data: aString;
		               yourself.
	(#( 'marker' 'start' ) includes: aTarget) ifTrue: [
			(instruction attributeAt: 'name') ifNotNil: [ :name |
					markers ifNil: [ markers := Dictionary new ].
					(markers at: name ifAbsentPut: [ IdentitySet new ]) add: instruction ] ].
	^ instruction
]

{ #category : 'elements' }
HTML5TreeBuilder >> noteEncodingIn: aTag [
	"13.2.6.4.4 The 'in head' insertion mode: a meta element can name the encoding of the page."

	metaListener ifNotNil: [ metaListener value: aTag ]
]

{ #category : 'tokens' }
HTML5TreeBuilder >> nullCharacter [

	skipsNewline := false.
	self rulesForCharacters nullCharacter
]

{ #category : 'private' }
HTML5TreeBuilder >> open: anElement kind: aKind tag: aTag with: anEntryClass [

	| entry |
	self insertNode: anElement in: stack last.
	entry := anEntryClass new
		         element: anElement kind: aKind tag: aTag;
		         yourself.
	stack push: entry.
	^ entry
]

{ #category : 'initialization' }
HTML5TreeBuilder >> parseFragmentIn: anElement [
	"13.4 Parsing HTML fragments: initialize an HTML fragment parser. The nodes go straight into the fragment that I answer."

	| fragment root |
	fragment := HTML5DocumentFragment new.
	context := self entryForContext: anElement.
	root := self newElementNamed: #html namespace: #html attributes: nil.
	document link: root before: nil.
	stack push: (HTML5OpenElement new
			 element: root kind: (HTML5ElementKind html: #html) tag: (HTML5Tag new
					  name: #html;
					  yourself);
			 container: fragment reference: nil;
			 yourself).
	(context isNamed: #template) ifTrue: [ templateModes addLast: #inTemplate ].
	self resetInsertionMode.
	formElement := (anElement isHTMLNamed: #form)
		               ifTrue: [ anElement ]
		               ifFalse: [
		               anElement ancestors detect: [ :each | each isElement and: [ each isHTMLNamed: #form ] ] ifNone: [ nil ] ].
	self switchTokenizerForContext.
	^ fragment
]

{ #category : 'templates' }
HTML5TreeBuilder >> patchFor: aTemplate tag: aTag [
	"Answer the entry of a template that patches a marked place, or nil. The place must be inside the node where the template would go, and for the body in the whole html element."

	| name scope marker |
	(markers isNil or: [ self declaresShadowRoot: aTag ]) ifTrue: [ ^ nil ].
	name := aTag attributeAt: 'for'.
	(name isNil or: [ name isEmpty ]) ifTrue: [ ^ nil ].
	scope := (stack first below isNotNil and: [ (stack first below isNamed: #body) and: [ stack first below element == container ] ])
		         ifTrue: [ container parent ]
		         ifFalse: [ container ].
	marker := self markerNamed: name in: scope.
	marker ifNil: [ ^ nil ].
	^ HTML5OpenPatch new
		  element: aTemplate kind: (HTML5ElementKind html: #template) tag: aTag;
		  startAt: marker;
		  yourself
]

{ #category : 'templates' }
HTML5TreeBuilder >> popTemplate: anEntry [

	stack popTo: anEntry.
	self clearToMarker.
	templateModes removeLast.
	self resetInsertionMode
]

{ #category : 'closing' }
HTML5TreeBuilder >> popTo: anEntry [

	stack last == anEntry ifFalse: [ self error: #'end-tag-with-unclosed-elements' ].
	stack popTo: anEntry
]

{ #category : 'tokens' }
HTML5TreeBuilder >> processingInstruction: aTarget data: aString [

	skipsNewline := false.
	self rules processingInstruction: aTarget data: aString
]

{ #category : 'formatting' }
HTML5TreeBuilder >> reconstructFormatting [
	"13.2.4.3: reconstruct the active formatting elements"

	| entry |
	entry := formatting firstClosed.
	[ entry isNil ] whileFalse: [
			entry element: (self newElementFor: entry).
			self insertNode: entry element in: stack last.
			stack push: entry.
			entry := entry later ]
]

{ #category : 'modes' }
HTML5TreeBuilder >> resetInsertionMode [
	"13.2.4.1: reset the insertion mode appropriately"

	| entry |
	entry := stack last modeAnchor.
	(entry == stack first and: [ self isFragment ]) ifTrue: [ ^ self resetInsertionModeForContext ].
	self resetInsertionModeFor: entry
]

{ #category : 'modes' }
HTML5TreeBuilder >> resetInsertionModeFor: anEntry [

	(anEntry isNamed: #template) ifTrue: [ ^ self switchTo: templateModes last ].
	((anEntry isNamed: #html) and: [ headEntry isNil ]) ifTrue: [ ^ self switchTo: #beforeHead ].
	self switchTo: anEntry kind insertionMode
]

{ #category : 'modes' }
HTML5TreeBuilder >> resetInsertionModeForContext [
	"The last step of the loop, in the fragment case."

	((context isNamedOneOf: #( td th head )) or: [ context kind insertionMode isNil ]) ifTrue: [ ^ self switchTo: #inBody ].
	self resetInsertionModeFor: context
]

{ #category : 'private' }
HTML5TreeBuilder >> rules [

	^ self isInForeignContent
		  ifTrue: [ foreignContent ]
		  ifFalse: [ mode ]
]

{ #category : 'private' }
HTML5TreeBuilder >> rulesForCharacters [

	| entry |
	self isInForeignContent ifFalse: [ ^ mode ].
	entry := self adjustedCurrent.
	^ (entry kind isMathMLTextIntegrationPoint or: [ entry isHTMLIntegrationPoint ])
		  ifTrue: [ mode ]
		  ifFalse: [ foreignContent ]
]

{ #category : 'private' }
HTML5TreeBuilder >> rulesForStartTag: aTag [

	| entry |
	self isInForeignContent ifFalse: [ ^ mode ].
	entry := self adjustedCurrent.
	^ ((entry kind isMathMLTextIntegrationPoint and: [ aTag name ~~ #mglyph and: [ aTag name ~~ #malignmark ] ]) or: [
		   (entry kind isAnnotation and: [ aTag name == #svg ]) or: [ entry isHTMLIntegrationPoint ] ])
		  ifTrue: [ mode ]
		  ifFalse: [ foreignContent ]
]

{ #category : 'formatting' }
HTML5TreeBuilder >> runAdoptionAgencyFor: aTag [
	"Answer whether the tag closed something, or was dropped as an error."

	^ HTML5AdoptionAgency new
		  builder: self;
		  runFor: aTag
]

{ #category : 'templates' }
HTML5TreeBuilder >> shadowRootFor: aTag [
	"Answer a new shadow root of the current node, when the template declares one and the parser may make it, or nil."

	| host root |
	host := stack last element.
	(allowsShadowRoots and: [
		 (self declaresShadowRoot: aTag) and: [ stack last ~~ stack first and: [ self canHaveShadowRoot: host ] ] ]) ifFalse: [ ^ nil ].
	root := HTML5ShadowRoot new
		        host: host attributes: aTag attributes;
		        yourself.
	host shadowRoot: root.
	^ root
]

{ #category : 'tokens' }
HTML5TreeBuilder >> skipNewline [
	"If the next token is a U+000A LINE FEED (LF) character token, then ignore that token."

	skipsNewline := true
]

{ #category : 'accessing' }
HTML5TreeBuilder >> stack [
	"Answer the stack of open elements."

	^ stack
]

{ #category : 'tokens' }
HTML5TreeBuilder >> startTag: aTag [
	"13.2.6 Tree construction: the dispatcher"

	skipsNewline := false.
	(self rulesForStartTag: aTag) startTag: aTag.
	aTag hasUnacknowledgedSelfClosing ifTrue: [ self error: #'non-void-html-element-start-tag-with-trailing-solidus' ]
]

{ #category : 'templates' }
HTML5TreeBuilder >> startTemplate: aTag [
	"13.2.6.4.4 The 'in head' insertion mode: a start tag whose tag name is template"

	| template entry |
	self insertMarker.
	self framesetNotOk.
	self switchTo: #inTemplate.
	templateModes addLast: #inTemplate.
	template := self newElementNamed: aTag name namespace: #html attributes: aTag attributes.
	self findPlaceIn: stack last.
	entry := (self shadowRootFor: aTag)
		         ifNil: [ self patchFor: template tag: aTag ]
		         ifNotNil: [ :root | self entryFor: template tag: aTag container: root ].
	entry ifNil: [
			container link: template before: reference.
			entry := self entryFor: template tag: aTag container: template content ].
	stack push: entry
]

{ #category : 'modes' }
HTML5TreeBuilder >> switchBack [

	mode := originalMode
]

{ #category : 'modes' }
HTML5TreeBuilder >> switchTo: aSymbol [

	mode := self modeNamed: aSymbol
]

{ #category : 'modes' }
HTML5TreeBuilder >> switchToTextMode: aSymbol [
	"One of the two modes that come back to the mode before them."

	originalMode := mode.
	self switchTo: aSymbol
]

{ #category : 'private' }
HTML5TreeBuilder >> switchTokenizerForContext [

	(context isNamedOneOf: #( title textarea )) ifTrue: [ ^ tokenizer switchTo: #rcdataState ].
	(context isNamedOneOf: #( style xmp iframe noembed noframes )) ifTrue: [ ^ tokenizer switchTo: #rawtextState ].
	(context isNamed: #script) ifTrue: [ ^ tokenizer switchTo: #scriptDataState ].
	((context isNamed: #noscript) and: [ isScripting ]) ifTrue: [ ^ tokenizer switchTo: #rawtextState ].
	(context isNamed: #plaintext) ifTrue: [ tokenizer switchTo: #plaintextState ]
]

{ #category : 'accessing' }
HTML5TreeBuilder >> templateModes [
	"Answer the stack of template insertion modes: their names."

	^ templateModes
]

{ #category : 'accessing' }
HTML5TreeBuilder >> tokenizer [

	^ tokenizer
]

{ #category : 'initialization' }
HTML5TreeBuilder >> tokenizer: aTokenizer [

	tokenizer := aTokenizer
]
