"
I am what one rule says of one element. My outcome is one of these:

- `#passed`: the element follows the rule. The page can still have a fault that no rule finds.
- `#failed`: the element breaks the rule. I say why, and what to change.
- `#cannotTell`: the page alone does not decide. I say what a person must look at.
- `#inapplicable`: the page has nothing that the rule is about. Then I have no element.

When the page names a style sheet that nobody gave to the check, this sheet can hide the element or give it a text. Then a fault is `#cannotTell`, and I answer true to `waitsForSheet`.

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
		'outcome',
		'reason',
		'advice',
		'acceptance',
		'accessibleElement',
		'waitsForSheet',
		'attribute'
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
HTML5AccessibilityResult >> acceptance [
	"Answer the HTML5AcceptedFault that somebody wrote for me, or nil."

	^ acceptance
]

{ #category : 'accessing' }
HTML5AccessibilityResult >> acceptance: anAcceptedFault [

	acceptance := anAcceptedFault
]

{ #category : 'accessing' }
HTML5AccessibilityResult >> accessibleElement [
	"Answer the element as a screen reader gets it, with its role and its name."

	^ accessibleElement
]

{ #category : 'accessing' }
HTML5AccessibilityResult >> advice [
	"Answer what to change, or, when the page alone cannot decide, what to look at."

	^ advice
]

{ #category : 'accessing' }
HTML5AccessibilityResult >> attribute [
	"Answer the name of the attribute that I am about, or nil when I am about the whole element. A rule can say something of each attribute."

	^ attribute
]

{ #category : 'accessing' }
HTML5AccessibilityResult >> attribute: aString [

	attribute := aString
]

{ #category : 'initialization' }
HTML5AccessibilityResult >> becomeDoubtBecause: aString [
	"I was a fault, but something can change this."

	outcome := #cannotTell.
	reason := '{1} {2}' format: {
			          reason.
			          aString }
]

{ #category : 'accessing' }
HTML5AccessibilityResult >> criteria [
	"Answer the numbers of the success criteria of WCAG that the rule is about."

	^ rule criteria
]

{ #category : 'accessing' }
HTML5AccessibilityResult >> element [
	"Answer the element of the page, or nil when the rule does not apply to the page."

	^ accessibleElement ifNotNil: [ :found | found element ]
]

{ #category : 'initialization' }
HTML5AccessibilityResult >> initialize [

	super initialize.
	waitsForSheet := false
]

{ #category : 'testing' }
HTML5AccessibilityResult >> isAccepted [

	^ acceptance isNotNil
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

{ #category : 'printing' }
HTML5AccessibilityResult >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		nextPutAll: rule id;
		space;
		nextPutAll: outcome.
	accessibleElement ifNotNil: [
			aStream
				space;
				nextPutAll: self selector ]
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
HTML5AccessibilityResult >> rule: aRuleClass element: anAccessibleElement outcome: aSymbol reason: aReason advice: anAdvice [

	rule := aRuleClass.
	accessibleElement := anAccessibleElement.
	outcome := aSymbol.
	reason := aReason.
	advice := anAdvice
]

{ #category : 'accessing' }
HTML5AccessibilityResult >> selector [
	"Answer a CSS selector that finds the element and no other one, or an empty text when there is no element."

	^ accessibleElement ifNil: [ '' ] ifNotNil: [ :found | found tree selectorOf: found element ]
]

{ #category : 'printing' }
HTML5AccessibilityResult >> startTag [
	"Answer the tag as the page writes it. A long one, such as with a picture in it, is cut."

	^ accessibleElement ifNil: [ '' ] ifNotNil: [ :found | found element printString contractTo: 160 ]
]

{ #category : 'initialization' }
HTML5AccessibilityResult >> waitForSheet [

	waitsForSheet := true
]

{ #category : 'testing' }
HTML5AccessibilityResult >> waitsForSheet [
	"Am I a fault, unless a style sheet that nobody gave to the check changes it?"

	^ waitsForSheet
]

{ #category : 'printing' }
HTML5AccessibilityResult >> writeTextOn: aStream [
	"I write the rule, the element, the reason, and what to do."

	| lines |
	lines := OrderedCollection new.
	accessibleElement ifNotNil: [
			lines add: ('{1} is {2}' format: {
						 self selector.
						 self startTag }) ].
	lines
		add: reason;
		add: advice.
	acceptance ifNotNil: [ :found | lines add: ('Accepted: {1}' format: { found reason }) ].
	aStream << rule id << ' ' << rule title << ' (' << rule standard << ')'.
	lines select: [ :each | each isNotEmpty ] thenDo: [ :each |
			aStream
				cr;
				tab;
				nextPutAll: each ]
]
