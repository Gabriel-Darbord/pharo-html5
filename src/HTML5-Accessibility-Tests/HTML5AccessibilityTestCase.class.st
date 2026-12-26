"
I am the parent of the tests that ask for one element of a short page. The page marks this element with the attribute data-test.
"
Class {
	#name : 'HTML5AccessibilityTestCase',
	#superclass : 'TestCase',
	#instVars : [
		'treeMaker'
	],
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
	^ (self treeOn: page) at: (self markedIn: page)
]

{ #category : 'accessing' }
HTML5AccessibilityTestCase >> treeMaker: aBlock [
	"The block answers the tree for a page. HTML5AccessibilityFaultsTest gives me one with a fault."

	treeMaker := aBlock
]

{ #category : 'private' }
HTML5AccessibilityTestCase >> treeOn: aPage [

	^ treeMaker ifNil: [ HTML5AccessibilityTree on: aPage ] ifNotNil: [ :block | block value: aPage ]
]
