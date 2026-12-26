"
I am the parent of the tests that ask for one element of a short page. The page marks this element with the attribute data-test.
"
Class {
	#name : 'HTML5AccessibilityTestCase',
	#superclass : 'TestCase',
	#category : 'HTML5-Accessibility-Tests-Base',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Base'
}

{ #category : 'asserting' }
HTML5AccessibilityTestCase >> assertAll: pairs with: aBlock [
	"Each pair is a page and what the block must answer for its marked element."

	pairs pairsDo: [ :page :expected | self assert: page -> (aBlock value: (self nodeIn: page)) equals: page -> expected ]
]

{ #category : 'private' }
HTML5AccessibilityTestCase >> markedIn: aNode [

	^ aNode firstElementSelect: [ :each | each includesAttribute: 'data-test' ]
]

{ #category : 'private' }
HTML5AccessibilityTestCase >> nodeIn: aString [
	"Answer the marked element as a screen reader sees it. A shadow tree can be written in the page."

	| page |
	page := HTML5Parser new
		        allowDeclarativeShadowRoots: true;
		        parse: aString.
	^ (HTML5AccessibilityTree on: page) at: (self markedIn: page)
]
