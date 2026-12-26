"
I have a planted fault: I read the elements that aria-labelledby names from the last to the first.
"
Class {
	#name : 'HTML5WrongOrderName',
	#superclass : 'HTML5AccessibleName',
	#category : 'HTML5-Accessibility-Tests-Faults',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Faults'
}

{ #category : 'traversing' }
HTML5WrongOrderName >> textOfReferences: someElements [

	^ super textOfReferences: someElements reversed
]
