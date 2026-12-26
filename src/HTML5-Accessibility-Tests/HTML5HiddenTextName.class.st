"
I have a planted fault: I take the text of a label or a button also from what is hidden in it.
"
Class {
	#name : 'HTML5HiddenTextName',
	#superclass : 'HTML5AccessibleName',
	#category : 'HTML5-Accessibility-Tests-Faults',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Faults'
}

{ #category : 'initialization' }
HTML5HiddenTextName >> initialize [

	super initialize.
	showsHidden := true
]
