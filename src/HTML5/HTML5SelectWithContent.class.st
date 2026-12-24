"
I am a select element with selectedcontent elements in it, while the page is parsed. A selectedcontent shows a copy of what is in the selected option (4.10.17 The selectedcontent element, and 4.10.7 The select element for which option is selected).

The standard makes the copies again after each option. I only note which ones are out of date, and make each of them once, at the end of the page or before a patch. A patch can change the text of an option, and the copy then keeps the text from before.

The selectedcontent that is still open is the exception: the parser puts nodes in it, so it changes at once.

I also stand for a select without a selectedcontent, when a patch changes its options: the patch can bring a selectedcontent later.
"
Class {
	#name : 'HTML5SelectWithContent',
	#superclass : 'Object',
	#instVars : [
		'select',
		'entries',
		'selected',
		'numberOfOutdated',
		'hasDetached',
		'markers',
		'selectedEntry',
		'selectedPatch'
	],
	#category : 'HTML5-Tree Construction',
	#package : 'HTML5',
	#tag : 'Tree Construction'
}

{ #category : 'private' }
HTML5SelectWithContent >> fill: anElement [
	"Clone an option into a selectedcontent."

	| copy unwanted |
	copy := selected ifNotNil: [ selected copyTree ].
	anElement firstChild ifNotNil: [ hasDetached := true ].
	anElement removeChildren.
	copy ifNil: [ ^ self ].
	unwanted := OrderedCollection new.
	copy descendantsDo: [ :each |
			each isProcessingInstruction ifTrue: [ markers add: each ].
			(each isElement and: [ self isUnwanted: each ]) ifTrue: [ unwanted add: each ] ].
	unwanted do: [ :each | each remove ].
	copy moveChildrenTo: anElement
]

{ #category : 'private' }
HTML5SelectWithContent >> findSelected [
	"The selectedness setting algorithm: the last option with the attribute, or else the first one that is not disabled."

	| first |
	self optionsDo: [ :each |
			(each includesAttribute: 'selected') ifTrue: [ selected := each ].
			(first isNil and: [ (self isDisabled: each) not ]) ifTrue: [ first := each ] ].
	(selected isNil and: [ self showsOneOption ]) ifTrue: [ selected := first ]
]

{ #category : 'private' }
HTML5SelectWithContent >> forgetLostEntries [

	| kept |
	kept := (entries first: numberOfOutdated) reject: [ :each | self hasLost: each element ].
	entries := kept , ((entries allButFirst: numberOfOutdated) reject: [ :each | self hasLost: each element ]).
	numberOfOutdated := kept size
]

{ #category : 'private' }
HTML5SelectWithContent >> goesInto: aNode inGroup: aGroup [

	aNode isElement ifFalse: [ ^ true ].
	aNode isHTML ifFalse: [ ^ true ].
	(#( select hr option datalist ) includes: aNode name) ifTrue: [ ^ false ].
	^ aGroup isNil or: [ aNode name ~= 'optgroup' ]
]

{ #category : 'testing' }
HTML5SelectWithContent >> hasLost: anElement [
	"Answer whether the element is no longer in the select. A copy that goes into a selectedcontent takes out what is in it, and the parser can go on in the elements that it took out. A patch takes out nodes too."

	^ hasDetached and: [ (anElement isInside: select) not ]
]

{ #category : 'testing' }
HTML5SelectWithContent >> isDisabled: anOption [

	| node |
	(anOption includesAttribute: 'disabled') ifTrue: [ ^ true ].
	node := anOption parent.
	[ node == select ] whileFalse: [
			(node isHTMLNamed: #optgroup) ifTrue: [ ^ node includesAttribute: 'disabled' ].
			node := node parent ].
	^ false
]

{ #category : 'testing' }
HTML5SelectWithContent >> isInContent: anOption [
	"Answer whether the option is in a selectedcontent of the select. It leaves the page when that one gets a copy."

	| node |
	node := anOption parent.
	[ node isNil or: [ node == select ] ] whileFalse: [
			(node isElement and: [ node isHTMLNamed: #selectedcontent ]) ifTrue: [ ^ true ].
			node := node parent ].
	^ false
]

{ #category : 'testing' }
HTML5SelectWithContent >> isLastInTable: aBoolean patch: aPatch [
	"Of two options with the attribute, the last one stays selected. Answer whether a new option is surely after the selected one. In an open table it can be foster parented, and a patch can put it before what the page has already."

	^ selected isNil or: [ aBoolean not and: [ aPatch isNil or: [ aPatch == selectedPatch ] ] ]
]

{ #category : 'testing' }
HTML5SelectWithContent >> isOutdated [

	^ numberOfOutdated > 0
]

{ #category : 'testing' }
HTML5SelectWithContent >> isSelectedOpen [
	"Answer whether the parser is still in the selected option."

	^ selectedEntry isNotNil and: [ selectedEntry isOpen ]
]

{ #category : 'testing' }
HTML5SelectWithContent >> isUnwanted: anElement [

	(anElement isNamed: 'script') ifTrue: [ ^ anElement isMathML not ].
	^ anElement isHTML and: [ #( frame iframe embed object ) includes: anElement name ]
]

{ #category : 'private' }
HTML5SelectWithContent >> noteChange [
	"Another option is selected."

	numberOfOutdated := entries size.
	(entries isEmpty or: [ entries last isOpen not ]) ifTrue: [ ^ self ].
	numberOfOutdated := numberOfOutdated - 1.
	(selected isNotNil and: [ self isInContent: selected ]) ifTrue: [ self selectFirst ].
	self fill: entries last element
]

{ #category : 'updating' }
HTML5SelectWithContent >> noteRemoval [
	"The removing steps of the options that a patch has taken out. It can have taken out a selectedcontent too."

	hasDetached := true.
	self forgetLostEntries.
	(selected isNotNil and: [ self hasLost: selected ]) ifFalse: [ ^ self ].
	self selectFirst.
	self noteChange
]

{ #category : 'updating' }
HTML5SelectWithContent >> openContent: anEntry isConnected: aBoolean [
	"The insertion of one brings all of them up to date, except in the content of a template."

	(self hasLost: anEntry element) ifTrue: [ ^ self ].
	aBoolean ifTrue: [ numberOfOutdated := entries size ].
	entries addLast: anEntry.
	aBoolean ifTrue: [ self fill: anEntry element ]
]

{ #category : 'updating' }
HTML5SelectWithContent >> openOption: anEntry isInTable: aBoolean patch: aPatch [
	"The patch is the one that the parser is in, or nil. The questions that walk up the tree come last. An option that loses its selection to a later one is a change too, so the copies are made again."

	| option |
	option := anEntry element.
	(option includesAttribute: 'selected')
		ifTrue: [
				(self hasLost: option) ifTrue: [ ^ self ].
				((self isLastInTable: aBoolean patch: aPatch) not and: [ option comesBefore: selected ]) ifTrue: [ ^ self noteChange ] ]
		ifFalse: [
				(selected isNil and: [ self showsOneOption ]) ifFalse: [ ^ self ].
				((self hasLost: option) or: [ self isDisabled: option ]) ifTrue: [ ^ self ] ].
	selected := option.
	selectedEntry := anEntry.
	selectedPatch := aPatch.
	self noteChange
]

{ #category : 'enumerating' }
HTML5SelectWithContent >> optionsDo: aBlock [
	"The list of options of a select element."

	| node group endOfGroup |
	node := select firstChild.
	[ node isNil ] whileFalse: [
			node == endOfGroup ifTrue: [ group := nil ].
			node := (self goesInto: node inGroup: group)
				        ifTrue: [
						        (node isElement and: [ node isHTMLNamed: #optgroup ]) ifTrue: [
								        group := node.
								        endOfGroup := node nextNodeAfterMyTreeInside: select ].
						        node nextNodeInside: select ]
				        ifFalse: [
						        (node isHTMLNamed: #option) ifTrue: [ aBlock value: node ].
						        node nextNodeAfterMyTreeInside: select ] ]
]

{ #category : 'initialization' }
HTML5SelectWithContent >> select: anElement markers: anHTML5PatchMarkers [

	select := anElement.
	markers := anHTML5PatchMarkers.
	entries := OrderedCollection new.
	numberOfOutdated := 0.
	hasDetached := false.
	self findSelected
]

{ #category : 'private' }
HTML5SelectWithContent >> selectFirst [
	"The selectedness setting algorithm, when no option is selected."

	selected := selectedEntry := selectedPatch := nil.
	self showsOneOption ifFalse: [ ^ self ].
	self optionsDo: [ :each |
			((self isDisabled: each) or: [ self isInContent: each ]) ifFalse: [
					selected := each.
					^ self ] ]
]

{ #category : 'testing' }
HTML5SelectWithContent >> showsOneOption [
	"Answer whether the display size is 1. The value of the attribute is parsed with the rules for non-negative integers."

	| size |
	size := select attributeAt: 'size' ifAbsent: [ ^ true ].
	size := size trimLeft: [ :each | HTML5Characters whitespace includes: each ].
	(size beginsWith: '+') ifTrue: [ size := size allButFirst ].
	size := size copyUpTo: (size detect: [ :each | (each between: $0 and: $9) not ] ifNone: [ nil ]).
	^ size isEmpty or: [ size asInteger = 1 ]
]

{ #category : 'updating' }
HTML5SelectWithContent >> update [
	"Update a select's descendant selectedcontent elements. The standard takes them from the tree, so one that has left the select stays as it is."

	| waiting |
	(selected isNotNil and: [ self isInContent: selected ]) ifTrue: [
			self selectFirst.
			self noteChange ].
	waiting := entries first: numberOfOutdated.
	numberOfOutdated := 0.
	waiting do: [ :each | (self hasLost: each element) ifFalse: [ self fill: each element ] ]
]
