Extension { #name : 'HTML5ParentNode' }

{ #category : '*HTML5-Inspector' }
HTML5ParentNode >> inspectorSelector: aBuilder [
	"A field for a selector, and the elements that it finds in me."

	<inspectorPresentationOrder: 3 title: 'Selector'>
	^ aBuilder instantiate: HTML5SelectorPresenter on: self
]
