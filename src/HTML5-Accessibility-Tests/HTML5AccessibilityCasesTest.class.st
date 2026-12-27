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

{ #category : 'private' }
HTML5AccessibilityCasesTest >> add: aString to: aPage [
	"Add a style element to the end of the page."

	| style |
	style := HTML5Element named: 'style'.
	style addChild: (HTML5Text with: aString).
	(aPage isDocument
		 ifTrue: [ aPage rootElement ]
		 ifFalse: [ aPage ]) addChild: style.
	^ aPage
]

{ #category : 'accessing' }
HTML5AccessibilityCasesTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'private' }
HTML5AccessibilityCasesTest >> outcomesOf: aPage [
	"Answer what each rule says, by rule."

	| tree |
	tree := HTML5AccessibilityTree on: aPage.
	^ HTML5AccessibilityRule allRules
		  collect: [ :each | each -> ((each checkTree: tree) collect: [ :one | one outcome ]) ]
		  as: Dictionary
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
HTML5AccessibilityCasesTest >> testMissingSheets [
	"The page of each case names a style sheet that nobody has. Then only a rule that does not look at the styles finds a fault, and it says the same with a sheet that hides all."

	cases cases do: [ :each |
			| page plain missing hiding |
			page := cases pageOf: each.
			plain := self outcomesOf: page.
			missing := self outcomesOf: (self add: '@import "missing.css";' to: (cases pageOf: each)).
			hiding := self outcomesOf: (self add: '* { display: none !important }' to: (cases pageOf: each)).
			HTML5AccessibilityRule allRules do: [ :rule |
					rule readsStyles
						ifTrue: [ self deny: ((missing at: rule) includes: #failed) ]
						ifFalse: [
								self assert: (missing at: rule) equals: (plain at: rule).
								self assert: (hiding at: rule) equals: (plain at: rule) ] ] ]
]

{ #category : 'tests' }
HTML5AccessibilityCasesTest >> testNoErrors [
	"The page of a case is a page like any other, so each rule must have an answer for all of them."

	cases cases do: [ :each |
			| tree |
			tree := HTML5AccessibilityTree on: (cases pageOf: each).
			HTML5AccessibilityRule allRules do: [ :rule | self denyEmpty: (rule checkTree: tree) ] ]
]
