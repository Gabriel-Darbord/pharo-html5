Extension { #name : 'HTML5AccessibilityReport' }

{ #category : '*HTML5-Accessibility-Inspector' }
HTML5AccessibilityReport >> inspectorFaults: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Accessibility'>
	^ aBuilder instantiate: HTML5AccessibilityPresenter on: self inspectorResults
]

{ #category : '*HTML5-Accessibility-Inspector' }
HTML5AccessibilityReport >> inspectorResults [
	"The faults come first. A person does not look at the results that passed or do not apply."

	^ self faults , self doubts , self acceptedResults
]

{ #category : '*HTML5-Accessibility-Inspector' }
HTML5AccessibilityReport >> inspectorText: aBuilder [

	<inspectorPresentationOrder: 1 title: 'Text'>
	^ aBuilder newText
		  text: self text;
		  beNotEditable;
		  yourself
]
