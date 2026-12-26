"
I read the test cases of the ACT rules of the W3C from tests/act/cases.json, and I run rules on them.

The file has a dictionary for each case: `rule` and `id`, the text of the page, and `expected`, which is passed, failed or inapplicable. When a script of the page builds a shadow tree, `built` is the page after its scripts.

```st
HTML5AccessibilityCases new differencesOf: HTML5ButtonNameRule. ""#()""
```
"
Class {
	#name : 'HTML5AccessibilityCases',
	#superclass : 'Object',
	#instVars : [
		'data',
		'treeMaker'
	],
	#category : 'HTML5-Accessibility-Tests-Base',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Base'
}

{ #category : 'accessing' }
HTML5AccessibilityCases >> cases [

	^ data at: 'cases'
]

{ #category : 'accessing' }
HTML5AccessibilityCases >> casesOf: aRuleClass [

	^ self cases select: [ :each | (each at: 'rule') = aRuleClass id ]
]

{ #category : 'running' }
HTML5AccessibilityCases >> differencesOf: aRuleClass [
	"Answer a text for each case where the rule says something else than the W3C."

	^ Array streamContents: [ :found |
			  (self casesOf: aRuleClass) do: [ :each |
					  | outcome |
					  outcome := self outcomeOf: aRuleClass on: each.
					  outcome = (each at: 'expected') ifFalse: [
							  found nextPut: ('{1} of {2} ({3}): {4}, not {5}' format: {
										   (each at: 'title').
										   aRuleClass id.
										   (each at: 'id').
										   outcome.
										   (each at: 'expected') }) ] ] ]
]

{ #category : 'initialization' }
HTML5AccessibilityCases >> initialize [

	super initialize.
	treeMaker := [ :page | HTML5AccessibilityTree on: page ].
	data := STONJSON fromString: (HTML5Repository fileAt: 'tests/act/cases.json') contents
]

{ #category : 'running' }
HTML5AccessibilityCases >> outcomeOf: aRuleClass on: aCase [
	"One element that fails is enough for the page to fail."

	| outcomes |
	outcomes := (aRuleClass checkTree: (treeMaker value: (self pageOf: aCase))) collect: [ :each | each outcome ].
	^ #( #failed #cannotTell #passed #inapplicable ) detect: [ :each | outcomes includes: each ]
]

{ #category : 'accessing' }
HTML5AccessibilityCases >> pageOf: aCase [
	"The parser reads HTML only. For a page in SVG or XML I take the element that the browser would show."

	| page |
	page := (HTML5Parser new
		         allowDeclarativeShadowRoots: true;
		         yourself) parse: (aCase at: 'built' ifAbsent: [ aCase at: 'text' ]).
	^ (aCase at: 'type') = 'html'
		  ifTrue: [ page ]
		  ifFalse: [ page body childElements first ]
]

{ #category : 'accessing' }
HTML5AccessibilityCases >> titles [
	"Answer the title of each rule of the W3C by its id."

	^ data at: 'rules'
]

{ #category : 'initialization' }
HTML5AccessibilityCases >> treeMaker: aBlock [
	"The block answers the tree for a page. A test gives me one with a planted fault."

	treeMaker := aBlock
]
