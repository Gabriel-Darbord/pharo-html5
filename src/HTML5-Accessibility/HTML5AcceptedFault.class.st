"
I am a fault that somebody knows and accepts for now, with the reason. I belong to one rule, and to the elements that my selector finds.

```smalltalk
| check |
check := HTML5AccessibilityCheck new.
check accept: 'e086e5' at: 'input.old' because: 'The old form goes away in spring.'.
(check check: (HTML5Parser parseFragment: '<input class=old>' in: 'body')) faults ""#()""
```
"
Class {
	#name : 'HTML5AcceptedFault',
	#superclass : 'Object',
	#instVars : [
		'ruleId',
		'selector',
		'reason'
	],
	#category : 'HTML5-Accessibility-Checking',
	#package : 'HTML5-Accessibility',
	#tag : 'Checking'
}

{ #category : 'instance creation' }
HTML5AcceptedFault class >> ruleId: anId selector: aString reason: aReason [
	"A wrong id, a wrong selector and an empty reason are errors, because nobody would see later why a fault is still there."

	(HTML5AccessibilityRule ruleWithId: anId) ifNil: [ self error: ('There is no rule with the id {1}.' format: { anId }) ].
	aReason ifEmpty: [ self error: 'An accepted fault needs a reason.' ].
	^ self new
		  ruleId: anId selector: (HTML5Selector on: aString) reason: aReason;
		  yourself
]

{ #category : 'testing' }
HTML5AcceptedFault >> accepts: aResult [

	^ (aResult isFailed or: [ aResult waitsForSheet ]) and: [
		  aResult rule id = ruleId and: [ aResult element isNotNil and: [ aResult element matches: selector ] ] ]
]

{ #category : 'converting' }
HTML5AcceptedFault >> asString [

	^ '{1} at {2}: {3}' format: {
			  ruleId.
			  selector.
			  reason }
]

{ #category : 'printing' }
HTML5AcceptedFault >> printOn: aStream [

	super printOn: aStream.
	aStream << ' ' << self asString
]

{ #category : 'accessing' }
HTML5AcceptedFault >> reason [

	^ reason
]

{ #category : 'accessing' }
HTML5AcceptedFault >> ruleId [

	^ ruleId
]

{ #category : 'initialization' }
HTML5AcceptedFault >> ruleId: anId selector: aSelector reason: aReason [

	ruleId := anId.
	selector := aSelector.
	reason := aReason
]

{ #category : 'accessing' }
HTML5AcceptedFault >> selector [
	"Answer an HTML5Selector."

	^ selector
]
