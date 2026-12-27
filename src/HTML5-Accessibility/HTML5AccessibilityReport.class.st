"
I am what an HTML5AccessibilityCheck says of one page: a result for each rule and each element that the rule is about.

```smalltalk
| report button |
report := (HTML5Parser parseFragment: '<button></button><img src=a.png alt=Tree>' in: 'body') accessibilityReport.
report faults size. ""1""
report doubts size. ""0""
button := report faults first element.
((report resultsFor: button) select: [ :each | each isInapplicable not ]) size. ""2""
report text lines first ""'1 fault'""
```

My faults are the results that failed and that nobody accepted. My doubts are those where the page alone cannot decide, and a person must look. doubtsForSheets has those that are faults, unless a style sheet that the check does not have changes them.
"
Class {
	#name : 'HTML5AccessibilityReport',
	#superclass : 'Object',
	#instVars : [
		'rules',
		'results',
		'acceptedFaults',
		'tree'
	],
	#category : 'HTML5-Accessibility-Checking',
	#package : 'HTML5-Accessibility',
	#tag : 'Checking'
}

{ #category : 'initialization' }
HTML5AccessibilityReport >> acceptedFaults: aCollection [

	acceptedFaults := aCollection
]

{ #category : 'accessing' }
HTML5AccessibilityReport >> acceptedResults [
	"Answer the faults that somebody accepted, also those that a missing style sheet leaves in doubt."

	^ results select: [ :each | each isAccepted ]
]

{ #category : 'private' }
HTML5AccessibilityReport >> count: anInteger of: aName [

	^ '{1} {2}{3}' format: {
			  anInteger.
			  aName.
			  (anInteger = 1
				   ifTrue: [ '' ]
				   ifFalse: [ 's' ]) }
]

{ #category : 'accessing' }
HTML5AccessibilityReport >> doubts [
	"Answer the results where the page alone cannot decide, without those that somebody accepted."

	^ results select: [ :each | each isCannotTell and: [ each isAccepted not ] ]
]

{ #category : 'accessing' }
HTML5AccessibilityReport >> doubtsForSheets [
	"Answer the doubts that are faults, unless a style sheet that nobody gave to the check changes them."

	^ self doubts select: [ :each | each waitsForSheet ]
]

{ #category : 'accessing' }
HTML5AccessibilityReport >> faults [
	"Answer the results that failed, without those that somebody accepted."

	^ results select: [ :each | each isFailed and: [ each isAccepted not ] ]
]

{ #category : 'printing' }
HTML5AccessibilityReport >> faultsText [
	"Answer what a test needs that fails: the faults, and the doubts that a style sheet can take away."

	^ String streamContents: [ :stream |
			  self write: self faults as: 'fault' on: stream.
			  self doubtsForSheets ifNotEmpty: [ :found | self write: found as: 'doubt' on: stream ].
			  self writeNotesOn: stream ]
]

{ #category : 'testing' }
HTML5AccessibilityReport >> hasDoubtsForSheets [

	^ results anySatisfy: [ :each | each waitsForSheet and: [ each isAccepted not ] ]
]

{ #category : 'testing' }
HTML5AccessibilityReport >> hasFaults [

	^ results anySatisfy: [ :each | each isFailed and: [ each isAccepted not ] ]
]

{ #category : 'initialization' }
HTML5AccessibilityReport >> initialize [

	super initialize.
	rules := #(  ).
	results := #(  ).
	acceptedFaults := #(  )
]

{ #category : 'accessing' }
HTML5AccessibilityReport >> passes [

	^ results select: [ :each | each isPassed ]
]

{ #category : 'printing' }
HTML5AccessibilityReport >> printOn: aStream [

	super printOn: aStream.
	aStream << ' ' << (self count: self faults size of: 'fault') << ', ' << (self count: self doubts size of: 'doubt')
]

{ #category : 'accessing' }
HTML5AccessibilityReport >> results [
	"Answer all of them, by rule, and for one rule in the order of the page. A rule that has nothing to say of the page has one result without an element."

	^ results
]

{ #category : 'accessing' }
HTML5AccessibilityReport >> resultsFor: anElement [
	"Answer a result for each rule and the element. A rule that is not about the element is inapplicable. A rule can say more than one thing, for example of two attributes."

	| found |
	found := results select: [ :each | each element == anElement ].
	^ (rules flatCollect: [ :rule |
			   (found select: [ :each | each rule == rule ]) ifEmpty: [
					   { (HTML5AccessibilityResult
						    rule: rule
						    element: (tree at: anElement)
						    outcome: #inapplicable
						    reason: 'The rule is not about this element.'
						    advice: '') } ] ]) asArray
]

{ #category : 'accessing' }
HTML5AccessibilityReport >> rules [

	^ rules
]

{ #category : 'initialization' }
HTML5AccessibilityReport >> rules: someRuleClasses results: someResults [

	rules := someRuleClasses.
	results := someResults
]

{ #category : 'printing' }
HTML5AccessibilityReport >> text [
	"Answer the faults, the doubts and what else a person must know."

	^ String streamContents: [ :stream | self writeTextOn: stream ]
]

{ #category : 'accessing' }
HTML5AccessibilityReport >> tree [
	"Answer what a screen reader gets of the page."

	^ tree
]

{ #category : 'initialization' }
HTML5AccessibilityReport >> tree: anAccessibilityTree [

	tree := anAccessibilityTree
]

{ #category : 'accessing' }
HTML5AccessibilityReport >> unreadSheets [
	"Answer the addresses of the style sheets that the page names and that nobody gave to the check. They can hide an element or give it a text, so with one of them most faults are only doubts: see doubtsForSheets."

	^ tree styles allUnreadSheets
]

{ #category : 'accessing' }
HTML5AccessibilityReport >> unusedAcceptedFaults [
	"Answer those that no fault needs any more. Somebody corrected the page, so they can go."

	| used |
	used := self acceptedResults collect: [ :each | each acceptance ].
	^ acceptedFaults reject: [ :each | used identityIncludes: each ]
]

{ #category : 'private' }
HTML5AccessibilityReport >> write: someResults as: aName on: aStream [
	"A damaged page can have thousands, and nobody reads them all."

	aStream
		nextPutAll: (self count: someResults size of: aName);
		cr.
	(someResults first: (someResults size min: 100)) do: [ :each |
			each writeTextOn: aStream.
			aStream cr ].
	someResults size > 100 ifTrue: [
			aStream
				<< 'and more';
				cr ]
]

{ #category : 'private' }
HTML5AccessibilityReport >> writeNotesOn: aStream [

	self unusedAcceptedFaults do: [ :each |
			aStream << 'No fault needs this exception any more: ' << each asString.
			aStream cr ].
	self unreadSheets do: [ :each |
			aStream << 'I did not read the style sheet ' << each.
			aStream cr ].
	self hasDoubtsForSheets ifTrue: [
			aStream
				<<
					'Give the check the text of each sheet with at:putSheet:. When the sheets hide nothing, show nothing and add no text, send it ignoreUnreadSheets.';
				cr ]
]

{ #category : 'printing' }
HTML5AccessibilityReport >> writeTextOn: aStream [

	self write: self faults as: 'fault' on: aStream.
	self doubts ifNotEmpty: [ :found | self write: found as: 'doubt' on: aStream ].
	self acceptedResults ifNotEmpty: [ :found | self write: found as: 'accepted fault' on: aStream ].
	self writeNotesOn: aStream
]
