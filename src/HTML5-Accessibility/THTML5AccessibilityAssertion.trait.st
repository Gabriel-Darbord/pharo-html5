"
I give a test case an assertion for the accessibility of a page. A test case uses me as a trait:

```st
TestCase << #ShopPageTest
	traits: { THTML5AccessibilityAssertion };
	package: 'Shop-Tests'

ShopPageTest >> testCart
	self assertAccessible: (HTML5Parser parse: self cartPage)
```

When the page has faults, the test fails, and its text names each element with a selector, the reason, and what to change. A doubt does not let the test fail, because the page alone does not say that something is wrong: ask for `accessibilityReport` to see the doubts.

To accept a fault that you know, define `accessibilityCheck` in your class:

```st
ShopPageTest >> accessibilityCheck
	^ HTML5AccessibilityCheck new
		accept: 'e086e5' at: 'form.old input' because: 'The old form goes away in spring.';
		yourself
```
"
Trait {
	#name : 'THTML5AccessibilityAssertion',
	#category : 'HTML5-Accessibility-Checking',
	#package : 'HTML5-Accessibility',
	#tag : 'Checking'
}

{ #category : 'asserting - accessibility' }
THTML5AccessibilityAssertion >> accessibilityCheck [
	"Answer the check for assertAccessible:. A test case can define its own, with the faults that it accepts."

	^ HTML5AccessibilityCheck new
]

{ #category : 'asserting - accessibility' }
THTML5AccessibilityAssertion >> assertAccessible: aNode [
	"The node is a page or a part of one, as an HTML5Parser answers it. Fail when it has accessibility faults that nobody accepted."

	self assertAccessible: aNode with: self accessibilityCheck
]

{ #category : 'asserting - accessibility' }
THTML5AccessibilityAssertion >> assertAccessible: aNode with: anAccessibilityCheck [

	| report |
	report := anAccessibilityCheck check: aNode.
	self assert: report hasFaults not description: [ report faultsText ]
]
