"
I am the parent of the rules about a whole page. A part of a page, such as what one component writes, has no html element. For it my rules do not apply.
"
Class {
	#name : 'HTML5PageRule',
	#superclass : 'HTML5AccessibilityRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'testing' }
HTML5PageRule class >> readsStyles [

	^ false
]

{ #category : 'checking' }
HTML5PageRule >> check [

	self pageElement ifNotNil: [ :page | self checkPage: page ]
]

{ #category : 'checking' }
HTML5PageRule >> checkPage: anAccessibleElement [
	"The argument is the element html."

	^ self subclassResponsibility
]
