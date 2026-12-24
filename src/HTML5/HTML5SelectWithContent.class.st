"
I am a select element with selectedcontent elements in it, while the page is parsed. A selectedcontent shows a copy of what is in the selected option (4.10.17 The selectedcontent element, and 4.10.7 The select element for which option is selected).

The standard makes the copies again after each option. I only note which ones are out of date, and make each of them once, at the end of the page. The one that is still open is the exception: the parser puts nodes in it, so it changes at once.
"
Class {
	#name : 'HTML5SelectWithContent',
	#superclass : 'Object',
	#instVars : [
		'select',
		'entries',
		'selected',
		'numberOfOutdated',
		'hasDetached'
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
	anElement removeChildren.
	copy ifNil: [ ^ self ].
	unwanted := OrderedCollection new.
	copy elementsDo: [ :each | (self isUnwanted: each) ifTrue: [ unwanted add: each ] ].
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

{ #category : 'updating' }
HTML5SelectWithContent >> finish [
	"The end of the page."

	entries from: 1 to: numberOfOutdated do: [ :each | self fill: each element ]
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
	"Answer whether the element is no longer in the select. A copy that goes into an open selectedcontent takes out what is in it, and the parser goes on in the elements that it took out."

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
HTML5SelectWithContent >> isUnwanted: anElement [

	(anElement isNamed: 'script') ifTrue: [ ^ anElement isMathML not ].
	^ anElement isHTML and: [ #( frame iframe embed object ) includes: anElement name ]
]

{ #category : 'private' }
HTML5SelectWithContent >> noteChange [
	"The option is new, so its copy in the open element is empty. When it is in that element, it leaves the page."

	numberOfOutdated := entries size.
	entries last isOpen ifFalse: [ ^ self ].
	numberOfOutdated := numberOfOutdated - 1.
	(selected isInside: entries last element) ifTrue: [ self selectFirst ].
	hasDetached := true.
	self fill: entries last element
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
HTML5SelectWithContent >> openOption: anOption before: aNode [
	"The option is the last one, except when it is foster parented: then it goes before the table, which can have options. The questions that walk up the tree come last."

	(anOption includesAttribute: 'selected')
		ifTrue: [
				(selected isNotNil and: [ aNode isNotNil and: [ selected isInside: aNode ] ]) ifTrue: [ ^ self ].
				(self hasLost: anOption) ifTrue: [ ^ self ] ]
		ifFalse: [
				(selected isNil and: [ self showsOneOption ]) ifFalse: [ ^ self ].
				((self hasLost: anOption) or: [ self isDisabled: anOption ]) ifTrue: [ ^ self ] ].
	selected := anOption.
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
HTML5SelectWithContent >> select: anElement [

	select := anElement.
	entries := OrderedCollection new.
	numberOfOutdated := 0.
	hasDetached := false.
	self findSelected
]

{ #category : 'private' }
HTML5SelectWithContent >> selectFirst [

	selected := nil.
	self showsOneOption ifFalse: [ ^ self ].
	self optionsDo: [ :each |
			((self isDisabled: each) or: [ each isInside: entries last element ]) ifFalse: [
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
