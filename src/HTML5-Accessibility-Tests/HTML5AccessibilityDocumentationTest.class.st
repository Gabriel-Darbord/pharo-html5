"
I compare docs/accessibility.md with the code: the table of the rules, the table of the rules that are left out, and the tables of the differences from axe-core.

When a table is wrong, `rowOfRule:` and HTML5AxeExplanation>>writeRowOn: write the right rows.
"
Class {
	#name : 'HTML5AccessibilityDocumentationTest',
	#superclass : 'TestCase',
	#instVars : [
		'page',
		'cases'
	],
	#category : 'HTML5-Accessibility-Tests-Suites',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Suites'
}

{ #category : 'private' }
HTML5AccessibilityDocumentationTest >> idsUnder: aHeading [
	"Answer the ids of the rules in the table under this heading."

	| lines |
	lines := page copyAfter: aHeading.
	lines := lines copyUpTo: (lines detect: [ :each | each beginsWith: '#' ] ifNone: [ nil ]).
	^ lines select: [ :each | each beginsWith: '| [' ] thenCollect: [ :each | (each allButFirst: 3) copyUpTo: $] ]
]

{ #category : 'private' }
HTML5AccessibilityDocumentationTest >> rowOfRule: aRuleClass [

	^ '| [{1}]({2}) | {3} | {4} |' format: {
			  aRuleClass id.
			  aRuleClass address.
			  aRuleClass title.
			  aRuleClass standard }
]

{ #category : 'running' }
HTML5AccessibilityDocumentationTest >> setUp [

	super setUp.
	page := (HTML5Repository fileAt: 'docs/accessibility.md') contents lines.
	cases := HTML5AccessibilityCases new
]

{ #category : 'tests' }
HTML5AccessibilityDocumentationTest >> testDifferencesFromAxe [

	| rows |
	rows := HTML5AxeExplanation all collect: [ :each | String streamContents: [ :stream | each writeRowOn: stream ] ].
	self assertCollection: page includesAll: rows.
	self
		assert: (page count: [ :each | each includesSubstring: ' | [this library](' ])
			+ (page count: [ :each | each includesSubstring: ' | [axe-core](' ])
			+ (page count: [ :each | each includesSubstring: ' | [not decided](' ])
		equals: rows size
]

{ #category : 'tests' }
HTML5AccessibilityDocumentationTest >> testNumbers [
	"The README and the page say how many rules there are, and the page says how many cases they have."

	| text rules counted |
	text := page joinUsing: String cr.
	rules := HTML5AccessibilityRule allRules.
	counted := '{1} of the {2} rules' format: {
			           rules size.
			           cases titles size }.
	self assert: ((HTML5Repository fileAt: 'README.md') contents includesSubstring: counted).
	self assert: (text includesSubstring: counted).
	self assert:
		(text includesSubstring:
			 ('{1} test cases' format: { (rules inject: 0 into: [ :sum :each | sum + (cases casesOf: each) size ]) }))
]

{ #category : 'tests' }
HTML5AccessibilityDocumentationTest >> testRules [

	| rules |
	rules := HTML5AccessibilityRule allRules.
	self assertCollection: page includesAll: (rules collect: [ :each | self rowOfRule: each ]).
	self assertCollection: (self idsUnder: '## The rules') hasSameElements: (rules collect: [ :each | each id ])
]

{ #category : 'tests' }
HTML5AccessibilityDocumentationTest >> testRulesLeftOut [
	"Each rule of the W3C that has test cases is in one of the two tables. A row has the title and a reason."

	| titles |
	titles := cases titles copy.
	HTML5AccessibilityRule allRules do: [ :each | titles removeKey: each id ].
	self assertCollection: (self idsUnder: '## The rules that are left out') hasSameElements: titles keys.
	titles keysAndValuesDo: [ :id :title |
			| start row |
			start := '| [{1}](https://www.w3.org/WAI/standards-guidelines/act/rules/{1}/) | {2} | ' format: {
					         id.
					         (title copyWithout: $`) }.
			row := page detect: [ :each | each beginsWith: start ] ifNone: [ self fail: start ].
			self assert: row size > (start size + 10) ]
]
