Extension { #name : 'HTML5ParentNode' }

{ #category : '*HTML5-Accessibility-Inspector' }
HTML5ParentNode >> inspectorAccessibility: aBuilder [
	"The faults of my elements, and what a person must look at."

	<inspectorPresentationOrder: 4 title: 'Accessibility'>
	^ aBuilder instantiate: HTML5AccessibilityPresenter on: self inspectorAccessibilityResults
]

{ #category : '*HTML5-Accessibility-Inspector' }
HTML5ParentNode >> inspectorAccessibilityResults [
	"The rules must see the whole page: the label of a field can be in another part of it. I answer only what they say of me and of what is in me."

	| root results |
	root := self.
	[ root inspectorOwner isNil ] whileFalse: [ root := root inspectorOwner ].
	results := root accessibilityReport inspectorResults.
	^ root == self
		  ifTrue: [ results ]
		  ifFalse: [ results select: [ :each | self inspectorHolds: each element ] ]
]

{ #category : '*HTML5-Accessibility-Inspector' }
HTML5ParentNode >> inspectorHolds: aNode [

	| node |
	node := aNode.
	[ node isNil or: [ node == self ] ] whileFalse: [ node := node inspectorOwner ].
	^ node isNotNil
]
