"
I look for accessibility faults in a page, or in a part of a page. I answer an HTML5AccessibilityReport.

```smalltalk
| page report |
page := HTML5Parser parse: '<html lang=en><title>Shop</title><img src=cart.png><a href=/>Home</a>'.
report := HTML5AccessibilityCheck new check: page.
report faults size. ""1""
report faults first selector ""'img'""
```

I use all rules that there are, unless somebody gives me others with `rules:`. A test can accept a fault that it knows, with `accept:at:because:`.

I load nothing. With `at:putSheet:` I get the text of a style sheet that the page names.

A page without faults is not proven to be accessible. The rules find only what a program can see in the page, and they run no script.
"
Class {
	#name : 'HTML5AccessibilityCheck',
	#superclass : 'Object',
	#instVars : [
		'rules',
		'acceptedFaults',
		'sheets'
	],
	#category : 'HTML5-Accessibility-Checking',
	#package : 'HTML5-Accessibility',
	#tag : 'Checking'
}

{ #category : 'accessing' }
HTML5AccessibilityCheck >> accept: anId at: aSelector because: aReason [
	"The elements that the selector finds may break the rule with this id."

	acceptedFaults add: (HTML5AcceptedFault ruleId: anId selector: aSelector reason: aReason)
]

{ #category : 'accessing' }
HTML5AccessibilityCheck >> acceptedFaults [

	^ acceptedFaults
]

{ #category : 'accessing' }
HTML5AccessibilityCheck >> at: anAddress putSheet: aString [
	"Give me the text of a style sheet, with the address as the page writes it."

	sheets at: anAddress put: aString
]

{ #category : 'checking' }
HTML5AccessibilityCheck >> check: aNode [
	"The node is a document, a fragment or an element. The rules about a whole page say something of a document only. The page must not change while somebody uses the report."

	| tree results |
	tree := HTML5AccessibilityTree on: aNode.
	sheets keysAndValuesDo: [ :address :text | tree styles at: address putSheet: text ].
	results := rules flatCollect: [ :each | each checkTree: tree ].
	results do: [ :result | acceptedFaults detect: [ :each | each accepts: result ] ifFound: [ :found | result acceptance: found ] ].
	^ HTML5AccessibilityReport new
		  rules: rules results: results asArray;
		  acceptedFaults: acceptedFaults asArray;
		  tree: tree;
		  yourself
]

{ #category : 'initialization' }
HTML5AccessibilityCheck >> initialize [

	super initialize.
	rules := HTML5AccessibilityRule allRules.
	acceptedFaults := OrderedCollection new.
	sheets := Dictionary new
]

{ #category : 'accessing' }
HTML5AccessibilityCheck >> rules [
	"Answer the classes of the rules."

	^ rules
]

{ #category : 'accessing' }
HTML5AccessibilityCheck >> rules: someRuleClasses [

	rules := someRuleClasses asArray
]

{ #category : 'accessing' }
HTML5AccessibilityCheck >> withoutRule: anId [
	"Leave out a rule, for all pages that I check."

	rules := rules reject: [ :each | each id = anId ]
]
