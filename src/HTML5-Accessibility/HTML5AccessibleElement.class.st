"
I am an element of a page as a screen reader sees it. An HTML5AccessibilityTree makes me.

My role comes from the attribute role, or from the element itself. What an element means without the attribute, my subclasses know: HTML5AccessibleHTMLElement for HTML, by the HTML Accessibility API Mappings, and HTML5AccessibleSVGElement for SVG, by the SVG Accessibility API Mappings. I stand for all others, such as those of MathML.

My name and my description come from an HTML5AccessibleName.

```smalltalk
| page |
page := HTML5Parser parse: '<ul role=none><li>One</ul>'.
((HTML5AccessibilityTree on: page) at: (page firstElementNamed: 'li')) role ""'none'""
```
"
Class {
	#name : 'HTML5AccessibleElement',
	#superclass : 'Object',
	#instVars : [
		'tree',
		'element',
		'memos'
	],
	#category : 'HTML5-Accessibility-Tree',
	#package : 'HTML5-Accessibility',
	#tag : 'Tree'
}

{ #category : 'private' }
HTML5AccessibleElement >> addPlainTo: aCollection seen: aSet [

	| before |
	before := aCollection size.
	self addReaderChildrenTo: aCollection seen: aSet.
	(aCollection size = before and: [ self isPresentational not ]) ifTrue: [ aCollection add: self ]
]

{ #category : 'private' }
HTML5AccessibleElement >> addReaderChildrenTo: aCollection seen: aSet [

	self children do: [ :each |
			((aSet includes: each) or: [ each isHidden ]) ifFalse: [
					aSet add: each.
					each isPlain
						ifFalse: [ aCollection add: each ]
						ifTrue: [ each addPlainTo: aCollection seen: aSet ] ] ]
]

{ #category : 'accessing' }
HTML5AccessibleElement >> ancestorDetect: aBlock [
	"Answer the nearest element above me for which the block answers true, or nil. Two elements can own each other, so I stop when I come back."

	| node seen |
	seen := IdentitySet with: self.
	node := self owner.
	[ node isNil or: [ seen includes: node ] ] whileFalse: [
			(aBlock value: node) ifTrue: [ ^ node ].
			seen add: node.
			node := node owner ].
	^ nil
]

{ #category : 'accessing' }
HTML5AccessibleElement >> attributeAt: aString [
	"Answer an empty text when the page does not have the attribute."

	^ element attributeAt: aString ifAbsent: [ '' ]
]

{ #category : 'focus' }
HTML5AccessibleElement >> canShowFocus [

	^ (self styles isRendered: element) and: [
			  (self styles visibilityOf: element) = 'visible' and: [
					  (tree flat
						   inherited: #isInert
						   of: element
						   default: false
						   do: [ :each | (tree isInert: each) ifTrue: [ true ] ]) not ] ]
]

{ #category : 'accessing' }
HTML5AccessibleElement >> children [
	"Answer the elements in me, with those that I own."

	| found |
	found := OrderedCollection new.
	(tree flat childrenOf: element) do: [ :each |
		(each isElement and: [ (tree ownerOf: each) isNil or: [ (tree ownerOf: each) == element ] ]) ifTrue: [
			found add: (tree at: each) ] ].
	(tree elementsNamedBy: 'aria-owns' of: element) do: [ :each |
			((tree ownerOf: each) == element and: [ (found anySatisfy: [ :one | one element == each ]) not ]) ifTrue: [
				found add: (tree at: each) ] ].
	^ found asArray
]

{ #category : 'names' }
HTML5AccessibleElement >> chosenOptions [

	| lists |
	lists := { element } , (tree elementsNamedBy: 'aria-controls' of: element).
	^ lists flatCollect: [ :list |
		  (list elementsSelect: [ :each | (tree at: each) isChosenOption ]) collect: [ :each | tree at: each ] ]
]

{ #category : 'names' }
HTML5AccessibleElement >> chosenTextIn: aSearch [
	"Without a chosen option, a combobox is a field with its own text."

	| options |
	options := self chosenOptions.
	options isEmpty ifTrue: [
			^ self explicitRole = 'combobox'
				  ifTrue: [ self fieldValueIn: aSearch ]
				  ifFalse: [ '' ] ].
	^ ' ' join: (options collect: [ :each | aSearch contentOf: each ])
]

{ #category : 'accessing' }
HTML5AccessibleElement >> controls [

	^ tree controlsFor: element
]

{ #category : 'names' }
HTML5AccessibleElement >> description [
	"Answer what a screen reader says after the name, or an empty text."

	^ memos at: #description ifAbsentPut: [ (HTML5AccessibleName descriptionOf: self) text ]
]

{ #category : 'accessing' }
HTML5AccessibleElement >> element [

	^ element
]

{ #category : 'roles' }
HTML5AccessibleElement >> explicitRole [
	"Answer the first role in the attribute that a page may use, or nil."

	^ memos at: #explicitRole ifAbsentPut: [
			  (element attributeAt: 'role') ifNotNil: [ :text |
					  ((HTML5Characters lowercase: text) substrings: HTML5Characters whitespace)
						  detect: [ :each | HTML5AriaRole isForPages: each ]
						  ifNone: [ nil ] ] ]
]

{ #category : 'accessing - attributes' }
HTML5AccessibleElement >> extraAttributes [
	"Answer the attributes of WAI-ARIA that I may have although they do not belong to my role."

	^ #(  )
]

{ #category : 'names' }
HTML5AccessibleElement >> fieldRole [
	"Answer my role when I can be a control in a label, or nil."

	^ self explicitRole
]

{ #category : 'names' }
HTML5AccessibleElement >> fieldTextIn: aSearch [
	"I am a control in the text of another element. Answer what a person entered or chose, or nil when I am no such control."

	| role |
	role := self fieldRole.
	role ifNil: [ ^ nil ].
	(HTML5AriaRole named: role) in: [ :found |
			(found isA: 'textbox') ifTrue: [ ^ self fieldValueIn: aSearch ].
			(#( 'combobox' 'listbox' ) includes: role) ifTrue: [ ^ self chosenTextIn: aSearch ].
			^ (found isA: 'range') ifTrue: [ self rangeText ] ]
]

{ #category : 'names' }
HTML5AccessibleElement >> fieldValueIn: aSearch [

	^ aSearch contentOf: self
]

{ #category : 'roles' }
HTML5AccessibleElement >> findImplicitRole [

	^ ((element isNamed: 'math') and: [ element isMathML ]) ifTrue: [ 'math' ]
]

{ #category : 'roles' }
HTML5AccessibleElement >> findRole [
	"The author can say that I have no meaning. That does not hold when a person can reach me with the keyboard, or when I have an ARIA attribute."

	self isPresentational ifTrue: [ ^ 'none' ].
	self explicitRole ifNil: [ ^ self implicitRole ].
	^ self isMarkedDecorative
		  ifTrue: [ self implicitRole ]
		  ifFalse: [ self explicitRole ]
]

{ #category : 'roles' }
HTML5AccessibleElement >> hasPresentationConflict [
	"An element that a person can reach, or that has an attribute for all roles, keeps its role. WAI-ARIA makes no exception for an empty attribute. The attribute aria-hidden says nothing about what the element is."

	self isFocusable ifTrue: [ ^ true ].
	element attributes do: [ :each |
			(each name ~= 'aria-hidden' and: [
				 (HTML5AriaAttribute named: each name) ifNil: [ false ] ifNotNil: [ :found | found isGlobal ] ]) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
HTML5AccessibleElement >> hidesChildren [

	^ self roleObject ifNil: [ false ] ifNotNil: [ :role | role hidesChildren ]
]

{ #category : 'names' }
HTML5AccessibleElement >> hostDescriptionIn: aSearch [

	^ ''
]

{ #category : 'names' }
HTML5AccessibleElement >> hostRangeText [

	^ ''
]

{ #category : 'names' }
HTML5AccessibleElement >> hostTextIn: aSearch [
	"Answer the text that my language has for a name, such as a label, or an empty text."

	^ ''
]

{ #category : 'roles' }
HTML5AccessibleElement >> implicitRole [
	"Answer the role that I have without the attribute, or nil when no role of WAI-ARIA fits."

	^ memos at: #implicitRole ifAbsentPut: [ self findImplicitRole ]
]

{ #category : 'initialization' }
HTML5AccessibleElement >> initialize [

	super initialize.
	memos := IdentityDictionary new
]

{ #category : 'roles' }
HTML5AccessibleElement >> is: aRole [
	"Is it my role, or one above it?"

	^ self roleObject ifNil: [ false ] ifNotNil: [ :role | role isA: aRole ]
]

{ #category : 'names' }
HTML5AccessibleElement >> isChosenOption [

	^ self explicitRole = 'option' and: [ (self wordAt: 'aria-selected') = 'true' ]
]

{ #category : 'testing' }
HTML5AccessibleElement >> isDisabled [

	^ false
]

{ #category : 'testing' }
HTML5AccessibleElement >> isField [
	"Am I something that a person fills in or chooses?"

	^ #( 'checkbox' 'combobox' 'listbox' 'menuitemcheckbox' 'menuitemradio' 'radio' 'searchbox' 'slider' 'spinbutton' 'switch' 'textbox' )
		  includes: self role
]

{ #category : 'focus' }
HTML5AccessibleElement >> isFocusable [
	"Can I get the focus? An element that nobody sees cannot."

	^ memos
		  at: #isFocusable
		  ifAbsentPut: [
		  (self tabIndex isNotNil or: [ self isNativelyFocusable ]) and: [ self isDisabled not and: [ self canShowFocus ] ] ]
]

{ #category : 'testing' }
HTML5AccessibleElement >> isHTMLList [
	"The parent of an li element can also be one of SVG or MathML."

	^ false
]

{ #category : 'testing' }
HTML5AccessibleElement >> isHidden [
	"Is there nothing of me for a screen reader?"

	^ tree isHidden: element
]

{ #category : 'testing' }
HTML5AccessibleElement >> isImageButton [
	^ false
]

{ #category : 'testing' }
HTML5AccessibleElement >> isInFlatElement [
	"Am I in an element whose children are only text to a screen reader, such as a button?"

	^ (self nearest: #flatElement detect: [ :each | each hidesChildren ]) isNotNil
]

{ #category : 'testing' }
HTML5AccessibleElement >> isIncluded [
	"Does a screen reader get me as an element, and not only my content?"

	^ self isHidden not and: [ self isPresentational not and: [ self isInFlatElement not ] ]
]

{ #category : 'testing' }
HTML5AccessibleElement >> isMadeByScript [
	"Does a script say what I am? The name of such an element has a hyphen. The attribute role is stronger."

	^ element isHTML and: [ (element name includes: $-) and: [ self explicitRole isNil ] ]
]

{ #category : 'roles' }
HTML5AccessibleElement >> isMarkedDecorative [
	"Does the author say that I have no meaning?"

	^ #( 'none' 'presentation' ) includes: self explicitRole
]

{ #category : 'names' }
HTML5AccessibleElement >> isNameProhibited [

	^ self roleObject ifNil: [ false ] ifNotNil: [ :role | role isNameProhibited ]
]

{ #category : 'focus' }
HTML5AccessibleElement >> isNativelyFocusable [
	"Can I get the focus without the attribute tabindex?"

	^ false
]

{ #category : 'roles' }
HTML5AccessibleElement >> isPartOfPresentational [

	^ false
]

{ #category : 'testing' }
HTML5AccessibleElement >> isPlain [
	"Am I nothing more than a box for others? Then a screen reader gets my children in my place."

	^ self isPresentational or: [ (self role isNil or: [ self role = 'generic' ]) and: [ self hasPresentationConflict not ] ]
]

{ #category : 'roles' }
HTML5AccessibleElement >> isPresentational [
	"Am I without a meaning for a screen reader? The cells of a table without a meaning have none too."

	^ memos at: #isPresentational ifAbsentPut: [
			  (self isMarkedDecorative or: [ self explicitRole isNil and: [ self isPartOfPresentational ] ]) and: [
				  self hasPresentationConflict not ] ]
]

{ #category : 'focus' }
HTML5AccessibleElement >> isReachable [
	"Does the Tab key come to me?"

	^ self isFocusable and: [ (self tabIndex ifNil: [ 0 ]) >= 0 ]
]

{ #category : 'testing' }
HTML5AccessibleElement >> isSummary [
	^ false
]

{ #category : 'names' }
HTML5AccessibleElement >> lastTextIn: aSearch [
	"Answer the text for an element without any other."

	aSearch source: #title.
	^ self attributeAt: 'title'
]

{ #category : 'names' }
HTML5AccessibleElement >> name [
	"Answer the name that a screen reader says, or an empty text."

	^ self nameSearch text
]

{ #category : 'names' }
HTML5AccessibleElement >> nameSearch [

	^ memos at: #name ifAbsentPut: [ tree nameClass nameOf: self ]
]

{ #category : 'names' }
HTML5AccessibleElement >> nameSource [
	"Answer where my name comes from: see HTML5AccessibleName. Answer nil without a name."

	^ self nameSearch source
]

{ #category : 'accessing - tree' }
HTML5AccessibleElement >> nearest: aSymbol detect: aBlock [
	"Answer the same as ancestorDetect:. I remember the answer under the symbol, for me and for all elements on the way, because in a deep page many elements ask the same."

	| path node found seen |
	path := OrderedCollection new.
	seen := IdentitySet new.
	node := self.
	[ node isNil or: [ found isNotNil or: [ node remembers: aSymbol ] ] ] whileFalse: [ "Where elements own each other, the answer depends on where I start."
			(seen includes: node) ifTrue: [ ^ self ancestorDetect: aBlock ].
			seen add: node.
			path add: node.
			node := node owner.
			(node isNotNil and: [ aBlock value: node ]) ifTrue: [ found := node ] ].
	(found isNil and: [ node isNotNil ]) ifTrue: [ found := node recall: aSymbol ].
	path do: [ :each | each remember: aSymbol as: found ].
	^ found
]

{ #category : 'accessing' }
HTML5AccessibleElement >> owner [
	"Answer the element that I belong to for a screen reader, or nil: the one with my id in aria-owns, or my parent."

	^ (tree ownerOf: element) ifNil: [ self parent ] ifNotNil: [ :found | tree at: found ]
]

{ #category : 'accessing' }
HTML5AccessibleElement >> parent [
	"Answer the element around me in the page, or nil. For a child of a host, that is a slot."

	^ (tree flat parentOf: element) ifNotNil: [ :found | tree at: found ]
]

{ #category : 'printing' }
HTML5AccessibleElement >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		nextPutAll: element name;
		space;
		print: self role;
		space;
		print: self name
]

{ #category : 'names' }
HTML5AccessibleElement >> rangeText [

	^ (self attributeAt: 'aria-valuetext') ifEmpty: [ (self attributeAt: 'aria-valuenow') ifEmpty: [ self hostRangeText ] ]
]

{ #category : 'accessing - tree' }
HTML5AccessibleElement >> readerChildren [
	"Answer the elements that a screen reader gets as my children: those in a box without a meaning are among them. A box with nothing in it is there itself, unless the page says that it means nothing."

	| found seen |
	found := OrderedCollection new.
	seen := IdentitySet with: self.
	self addReaderChildrenTo: found seen: seen.
	^ found asArray
]

{ #category : 'accessing - tree' }
HTML5AccessibleElement >> readerParent [
	"Answer the nearest element above me that means something, or nil."

	^ self nearest: #readerParent detect: [ :each | each isPlain not ]
]

{ #category : 'private' }
HTML5AccessibleElement >> recall: aSymbol [

	^ memos at: aSymbol
]

{ #category : 'private' }
HTML5AccessibleElement >> remember: aSymbol as: anObject [

	memos at: aSymbol put: anObject
]

{ #category : 'private' }
HTML5AccessibleElement >> remembers: aSymbol [

	^ memos includesKey: aSymbol
]

{ #category : 'roles' }
HTML5AccessibleElement >> role [
	"Answer the role that a screen reader gets, or nil when I have none of WAI-ARIA. For presentation I answer none, which means the same."

	^ memos at: #role ifAbsentPut: [ self findRole ]
]

{ #category : 'accessing - attributes' }
HTML5AccessibleElement >> roleForAttributes [
	"I have no role. Answer the one whose attributes I may have in spite of this, or nil."

	^ nil
]

{ #category : 'roles' }
HTML5AccessibleElement >> roleObject [

	^ self role ifNotNil: [ :name | HTML5AriaRole named: name ]
]

{ #category : 'accessing' }
HTML5AccessibleElement >> styles [

	^ tree styles
]

{ #category : 'focus' }
HTML5AccessibleElement >> tabIndex [
	"Answer the whole number at the start of the attribute tabindex, or nil."

	| text digits |
	text := (self attributeAt: 'tabindex') trimLeft.
	text isEmpty ifTrue: [ ^ nil ].
	digits := (('+-' includes: text first)
		           ifTrue: [ text allButFirst ]
		           ifFalse: [ text ]) asArray.
	digits := digits first: (digits detectIndex: [ :each | (each between: $0 and: $9) not ] ifNone: [ digits size + 1 ]) - 1.
	digits isEmpty ifTrue: [ ^ nil ].
	digits := (String withAll: digits) asInteger.
	^ text first = $-
		  ifTrue: [ digits negated ]
		  ifFalse: [ digits ]
]

{ #category : 'accessing - tree' }
HTML5AccessibleElement >> table [
	"Answer the table element that I am a part of, or nil."

	^ nil
]

{ #category : 'names' }
HTML5AccessibleElement >> takesNameFromContent [

	^ self roleObject ifNil: [ false ] ifNotNil: [ :role | role takesNameFromContent ]
]

{ #category : 'accessing' }
HTML5AccessibleElement >> tree [

	^ tree
]

{ #category : 'initialization' }
HTML5AccessibleElement >> tree: aTree element: anElement [

	tree := aTree.
	element := anElement
]

{ #category : 'accessing' }
HTML5AccessibleElement >> wordAt: aString [
	"Answer the attribute in lowercase and without spaces around it."

	^ HTML5Characters lowercase: (self attributeAt: aString) trimBoth
]
