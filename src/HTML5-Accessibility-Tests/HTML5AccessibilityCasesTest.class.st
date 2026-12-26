"
I run the rules on the test cases that the W3C publishes for them.

```st
HTML5AccessibilityCasesTest suite run
```
"
Class {
	#name : 'HTML5AccessibilityCasesTest',
	#superclass : 'TestCase',
	#instVars : [
		'cases'
	],
	#category : 'HTML5-Accessibility-Tests-Rules',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5AccessibilityCasesTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'running' }
HTML5AccessibilityCasesTest >> setUp [

	super setUp.
	cases := HTML5AccessibilityCases new
]

{ #category : 'tests' }
HTML5AccessibilityCasesTest >> testEveryRuleHasCases [

	HTML5AccessibilityRule allRules do: [ :each |
			self denyEmpty: (cases casesOf: each).
			self assert: ((cases titles at: each id) copyWithout: $`) equals: each title ]
]

{ #category : 'tests' }
HTML5AccessibilityCasesTest >> testExpectedOutcomes [
	"Each rule must say of each of its cases what the W3C says."

	self assertEmpty: (HTML5AccessibilityRule allRules flatCollect: [ :each | cases differencesOf: each ])
]

{ #category : 'tests' }
HTML5AccessibilityCasesTest >> testNoErrors [
	"The page of a case is a page like any other, so each rule must have an answer for all of them."

	cases cases do: [ :each |
			| tree |
			tree := HTML5AccessibilityTree on: (cases pageOf: each).
			HTML5AccessibilityRule allRules do: [ :rule | self denyEmpty: (rule checkTree: tree) ] ]
]
