"
I am an entry of the stack of open elements: an element whose end tag has not come yet. I also know the tag it was made from.

The standard describes its questions about the stack as walks upwards: is there a `p` with no `button`, `table` and so on in between? On a page that nests a hundred thousand elements, a walk for each tag would never end. So each entry knows the nearest entry of each group that stops such a walk, itself included:

- `scopeBoundary`, `listScopeBoundary`, `buttonScopeBoundary` and `tableScopeBoundary` for the four scopes,
- `special` for the elements of the special category,
- `itemBoundary` for those that stop the search for an open `li`, `dd` or `dt`,
- `modeAnchor` for those that decide the insertion mode,
- `nearestHTML` for the elements of HTML.

Two entries with the same boundary have no other boundary between them, so an open element is in scope when its boundary is that of the current node.

An element that is a boundary of a scope leaves the stack only from its end. The elements `form` and `head` can leave from the middle, and they are special: an entry that has left still answers the boundaries above it, and those below it follow.

My children go into my `container`, before my `reference` when there is one. The container is my element itself but for a template and for the root of a fragment.
"
Class {
	#name : 'HTML5OpenElement',
	#superclass : 'Object',
	#instVars : [
		'element',
		'kind',
		'tag',
		'container',
		'reference',
		'isOpen',
		'above',
		'below',
		'olderNamesake',
		'newerNamesake',
		'special',
		'scopeBoundary',
		'listScopeBoundary',
		'buttonScopeBoundary',
		'tableScopeBoundary',
		'itemBoundary',
		'modeAnchor',
		'nearestHTML',
		'depth'
	],
	#category : 'HTML5-Tree Construction',
	#package : 'HTML5',
	#tag : 'Tree Construction'
}

{ #category : 'accessing' }
HTML5OpenElement >> above [

	^ above
]

{ #category : 'accessing' }
HTML5OpenElement >> above: anEntry [

	above := anEntry
]

{ #category : 'stack' }
HTML5OpenElement >> beEveryBoundary [

	special := scopeBoundary := listScopeBoundary := buttonScopeBoundary := tableScopeBoundary := itemBoundary := modeAnchor := nearestHTML := self
]

{ #category : 'accessing' }
HTML5OpenElement >> below [

	^ below
]

{ #category : 'accessing' }
HTML5OpenElement >> below: anEntry [

	below := anEntry
]

{ #category : 'boundaries' }
HTML5OpenElement >> buttonScopeBoundary [

	^ buttonScopeBoundary
]

{ #category : 'accessing' }
HTML5OpenElement >> chainName [
	"Answer the name in the tag. That of an element of SVG can have capitals, and an end tag is compared without them."

	^ tag name
]

{ #category : 'stack' }
HTML5OpenElement >> close [
	"Those that still have me as a boundary get the one above."

	isOpen := false.
	above ifNil: [ ^ self ].
	special == self ifTrue: [ special := above special ].
	itemBoundary == self ifTrue: [ itemBoundary := above itemBoundary ].
	modeAnchor == self ifTrue: [ modeAnchor := above modeAnchor ]
]

{ #category : 'accessing' }
HTML5OpenElement >> container [

	^ container
]

{ #category : 'accessing' }
HTML5OpenElement >> container: aNode reference: anotherNode [

	container := aNode.
	reference := anotherNode
]

{ #category : 'accessing' }
HTML5OpenElement >> depth [
	"Answer a number that is higher than that of the entries above me. Two entries can share it when a formatting element was put between others."

	^ depth
]

{ #category : 'accessing' }
HTML5OpenElement >> element [

	^ element
]

{ #category : 'initialization' }
HTML5OpenElement >> element: anElement kind: aKind tag: aTag [

	element := anElement.
	container := anElement.
	kind := aKind.
	tag := aTag.
	isOpen := false
]

{ #category : 'testing' }
HTML5OpenElement >> isActive [
	"Answer whether I am in the list of active formatting elements."

	^ false
]

{ #category : 'testing' }
HTML5OpenElement >> isHTML [

	^ kind isHTML
]

{ #category : 'testing' }
HTML5OpenElement >> isHTMLIntegrationPoint [
	"13.2.6 Tree construction"

	kind isSVGIntegrationPoint ifTrue: [ ^ true ].
	kind isAnnotation ifFalse: [ ^ false ].
	^ (tag attributeAt: 'encoding')
		  ifNil: [ false ]
		  ifNotNil: [ :encoding | #( 'text/html' 'application/xhtml+xml' ) includes: (HTML5Characters lowercase: encoding) ]
]

{ #category : 'testing' }
HTML5OpenElement >> isNamed: aSymbol [
	"Answer whether I am an element of HTML with this name, which is one that has a rule."

	^ kind name == aSymbol and: [ kind isHTML ]
]

{ #category : 'testing' }
HTML5OpenElement >> isNamedOneOf: anArray [

	^ kind isHTML and: [ anArray identityIncludes: kind name ]
]

{ #category : 'testing' }
HTML5OpenElement >> isOpen [
	"Answer whether I am in the stack."

	^ isOpen
]

{ #category : 'testing' }
HTML5OpenElement >> isPatch [

	^ false
]

{ #category : 'boundaries' }
HTML5OpenElement >> itemBoundary [

	^ itemBoundary isOpen
		  ifTrue: [ itemBoundary ]
		  ifFalse: [ itemBoundary := itemBoundary itemBoundary ]
]

{ #category : 'accessing' }
HTML5OpenElement >> kind [

	^ kind
]

{ #category : 'boundaries' }
HTML5OpenElement >> listScopeBoundary [

	^ listScopeBoundary
]

{ #category : 'boundaries' }
HTML5OpenElement >> modeAnchor [

	^ modeAnchor isOpen
		  ifTrue: [ modeAnchor ]
		  ifFalse: [ modeAnchor := modeAnchor modeAnchor ]
]

{ #category : 'boundaries' }
HTML5OpenElement >> nearestHTML [

	^ nearestHTML
]

{ #category : 'accessing' }
HTML5OpenElement >> newerNamesake [

	^ newerNamesake
]

{ #category : 'accessing' }
HTML5OpenElement >> newerNamesake: anEntry [

	newerNamesake := anEntry
]

{ #category : 'accessing' }
HTML5OpenElement >> olderNamesake [
	"Answer the entry above me that has my name, or nil."

	^ olderNamesake
]

{ #category : 'accessing' }
HTML5OpenElement >> olderNamesake: anEntry [

	olderNamesake := anEntry
]

{ #category : 'stack' }
HTML5OpenElement >> openBelow: anEntry [
	"The entry is the one above me, or nil when I am the first, which is always html: a boundary of all groups."

	isOpen := true.
	above := anEntry.
	below := nil.
	depth := 0.
	anEntry ifNil: [ ^ self beEveryBoundary ].
	depth := anEntry depth + 1.
	kind isSpecial
		ifTrue: [ self takeBoundariesOfSpecialBelow: anEntry ]
		ifFalse: [ self takeBoundariesFrom: anEntry ].
	nearestHTML := kind isHTML
		               ifTrue: [ self ]
		               ifFalse: [ anEntry nearestHTML ]
]

{ #category : 'stack' }
HTML5OpenElement >> openBetween: anEntry and: another [
	"I am a formatting element, so I am no boundary for the entries below me."

	self openBelow: anEntry.
	below := another
]

{ #category : 'printing' }
HTML5OpenElement >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		print: element
]

{ #category : 'accessing' }
HTML5OpenElement >> reference [
	"Answer the node before which my children go, or nil for the end of the container."

	^ reference
]

{ #category : 'boundaries' }
HTML5OpenElement >> scopeBoundary [

	^ scopeBoundary
]

{ #category : 'boundaries' }
HTML5OpenElement >> special [
	"An entry that has left the stack answers the one above it."

	^ special isOpen
		  ifTrue: [ special ]
		  ifFalse: [ special := special special ]
]

{ #category : 'boundaries' }
HTML5OpenElement >> tableScopeBoundary [

	^ tableScopeBoundary
]

{ #category : 'accessing' }
HTML5OpenElement >> tag [
	"Answer the start tag that made the element."

	^ tag
]

{ #category : 'stack' }
HTML5OpenElement >> takeBoundariesFrom: anEntry [
	"All boundaries are special."

	special := anEntry special.
	scopeBoundary := anEntry scopeBoundary.
	listScopeBoundary := anEntry listScopeBoundary.
	buttonScopeBoundary := anEntry buttonScopeBoundary.
	tableScopeBoundary := anEntry tableScopeBoundary.
	itemBoundary := anEntry itemBoundary.
	modeAnchor := anEntry modeAnchor
]

{ #category : 'stack' }
HTML5OpenElement >> takeBoundariesOfSpecialBelow: anEntry [

	special := self.
	scopeBoundary := kind isScopeBoundary
		                 ifTrue: [ self ]
		                 ifFalse: [ anEntry scopeBoundary ].
	listScopeBoundary := kind isListScopeBoundary
		                     ifTrue: [ self ]
		                     ifFalse: [ anEntry listScopeBoundary ].
	buttonScopeBoundary := kind isButtonScopeBoundary
		                       ifTrue: [ self ]
		                       ifFalse: [ anEntry buttonScopeBoundary ].
	tableScopeBoundary := kind isTableScopeBoundary
		                      ifTrue: [ self ]
		                      ifFalse: [ anEntry tableScopeBoundary ].
	itemBoundary := kind isItemBoundary
		                ifTrue: [ self ]
		                ifFalse: [ anEntry itemBoundary ].
	modeAnchor := kind insertionMode ifNil: [ anEntry modeAnchor ] ifNotNil: [ self ]
]
