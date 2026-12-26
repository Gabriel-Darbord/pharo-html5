"
I test the tests: I plant a fault, and the other tests or the cases of the W3C must see it.
"
Class {
	#name : 'HTML5AccessibilityFaultsTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Accessibility-Tests-Faults',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Faults'
}

{ #category : 'running' }
HTML5AccessibilityFaultsTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'private' }
HTML5AccessibilityFaultsTest >> differencesWith: aBlock [

	| cases |
	cases := HTML5AccessibilityCases new treeMaker: aBlock.
	^ HTML5AccessibilityRule allRules flatCollect: [ :each | cases differencesOf: each ]
]

{ #category : 'private' }
HTML5AccessibilityFaultsTest >> failuresOf: aTestClass with: aBlock [
	"Answer the selectors of the tests that fail or have an error."

	^ aTestClass testSelectors asArray select: [ :each |
			  | result |
			  result := (aTestClass selector: each)
				            treeMaker: aBlock;
				            run.
			  result hasPassed not ]
]

{ #category : 'tests' }
HTML5AccessibilityFaultsTest >> testHiddenText [

	| maker |
	maker := [ :page | (HTML5FaultyTree on: page) nameClass: HTML5HiddenTextName ].
	self denyEmpty: (self failuresOf: HTML5AccessibleNameTest with: maker).
	self denyEmpty: (self differencesWith: maker)
]

{ #category : 'tests' }
HTML5AccessibilityFaultsTest >> testRightTreeHasNoFault [
	"So what the other tests find comes from the faults."

	| maker |
	maker := [ :page | HTML5FaultyTree on: page ].
	self assertEmpty: (self failuresOf: HTML5AccessibleNameTest with: maker).
	self assertEmpty: (self failuresOf: HTML5AccessibleElementTest with: maker).
	self assertEmpty: (self differencesWith: maker)
]

{ #category : 'tests' }
HTML5AccessibilityFaultsTest >> testWrongOrder [
	"No case of the W3C depends on the order, so the tests of the names must see it."

	| maker |
	maker := [ :page | (HTML5FaultyTree on: page) nameClass: HTML5WrongOrderName ].
	self denyEmpty: (self failuresOf: HTML5AccessibleNameTest with: maker)
]

{ #category : 'tests' }
HTML5AccessibilityFaultsTest >> testWrongRole [

	| maker |
	maker := [ :page | (HTML5FaultyTree on: page) elementClass: HTML5WrongRoleElement ].
	self denyEmpty: (self failuresOf: HTML5AccessibleElementTest with: maker).
	self denyEmpty: (self differencesWith: maker)
]
