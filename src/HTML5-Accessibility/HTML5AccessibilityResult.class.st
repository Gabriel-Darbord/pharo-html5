"
I am what one rule says of one element. My outcome is one of these:

- `#passed`: the element follows the rule. The page can still have a fault that no rule finds.
- `#failed`: the element breaks the rule. I say why, and what to change.
- `#cannotTell`: the page alone does not decide. I say what a person must look at.
- `#inapplicable`: the page has nothing that the rule is about. Then I have no element.

```smalltalk
| page fault |
page := HTML5Parser parse: '<form><input name=mail></form>'.
fault := page accessibilityFaults detect: [ :each | each rule id = 'e086e5' ].
fault reason. ""'It has no name.'""
fault selector. ""'input'""
fault criteria ""#('4.1.2')""
```
"
Class {
	#name : 'HTML5AccessibilityResult',
	#superclass : 'Object',
	#instVars : [
		'rule',
		'element',
		'outcome',
		'reason',
		'advice',
		'acceptance'
	],
	#category : 'HTML5-Accessibility-Checking',
	#package : 'HTML5-Accessibility',
	#tag : 'Checking'
}

{ #category : 'instance creation' }
HTML5AccessibilityResult class >> rule: aRuleClass element: anElement outcome: aSymbol reason: aReason advice: anAdvice [

	^ self new
		  rule: aRuleClass
		  element: anElement
		  outcome: aSymbol
		  reason: aReason
		  advice: anAdvice;
		  yourself
]

{ #category : 'accessing' }
HTML5AccessibilityResult >> advice [
	"Answer what to change, or, when the page alone cannot decide, what to look at."

	^ advice
]

{ #category : 'accessing' }
HTML5AccessibilityResult >> criteria [
	"Answer the numbers of the success criteria of WCAG that the rule is about."

	^ rule criteria
]

{ #category : 'accessing' }
HTML5AccessibilityResult >> element [
	"Answer nil when the rule does not apply to the page."

	^ element
]

{ #category : 'testing' }
HTML5AccessibilityResult >> isCannotTell [

	^ outcome == #cannotTell
]

{ #category : 'testing' }
HTML5AccessibilityResult >> isFailed [

	^ outcome == #failed
]

{ #category : 'testing' }
HTML5AccessibilityResult >> isInapplicable [

	^ outcome == #inapplicable
]

{ #category : 'testing' }
HTML5AccessibilityResult >> isPassed [

	^ outcome == #passed
]

{ #category : 'accessing' }
HTML5AccessibilityResult >> outcome [

	^ outcome
]

{ #category : 'accessing' }
HTML5AccessibilityResult >> reason [

	^ reason
]

{ #category : 'accessing' }
HTML5AccessibilityResult >> rule [
	"Answer a class: see HTML5AccessibilityRule."

	^ rule
]

{ #category : 'initialization' }
HTML5AccessibilityResult >> rule: aRuleClass element: anElement outcome: aSymbol reason: aReason advice: anAdvice [

	rule := aRuleClass.
	element := anElement.
	outcome := aSymbol.
	reason := aReason.
	advice := anAdvice
]
