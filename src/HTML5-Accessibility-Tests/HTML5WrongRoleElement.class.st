"
I have a planted fault: I take the attribute role from the element around me.
"
Class {
	#name : 'HTML5WrongRoleElement',
	#superclass : 'HTML5AccessibleHTMLElement',
	#category : 'HTML5-Accessibility-Tests-Faults',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Faults'
}

{ #category : 'accessing - role' }
HTML5WrongRoleElement >> explicitRole [

	| parent |
	parent := element parent.
	^ (parent isNotNil and: [ parent isElement ]) ifTrue: [ (HTML5AccessibleHTMLElement new tree: tree element: parent) explicitRole ]
]
