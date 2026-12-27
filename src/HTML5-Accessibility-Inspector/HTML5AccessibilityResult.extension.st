Extension { #name : 'HTML5AccessibilityResult' }

{ #category : '*HTML5-Accessibility-Inspector' }
HTML5AccessibilityResult >> inspectorElement: aBuilder [
	"Me, and my element in the tree of the page."

	<inspectorPresentationOrder: 0 title: 'Element'>
	^ aBuilder instantiate: HTML5AccessibilityPresenter on: { self }
]
