"
I am the parent of the rules that ask for a name. A screen reader says the name of an element, and a person who speaks to the computer uses it.

A name is there when the text is not empty. Whether it is a good name, a person must judge.
"
Class {
	#name : 'HTML5NameRule',
	#superclass : 'HTML5AccessibilityRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'private' }
HTML5NameRule >> advice [

	^ self subclassResponsibility
]

{ #category : 'checking' }
HTML5NameRule >> checkElement: anAccessibleElement [

	(self nameOf: anAccessibleElement)
		ifEmpty: [ self fail: anAccessibleElement because: 'It has no name.' advice: self advice ]
		ifNotEmpty: [ :name | self pass: anAccessibleElement because: ('Its name is "{1}".' format: { name }) ]
]

{ #category : 'private' }
HTML5NameRule >> nameOf: anAccessibleElement [

	^ anAccessibleElement name
]
