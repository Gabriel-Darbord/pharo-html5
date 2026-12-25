"
I run the cases of Turndown, the most used program that writes HTML as Markdown. Our text is the same, or it is in `tests/turndown/differences.json`. The script `scripts/markdown/turndown.mjs` checks that the texts of that list say the same as those of Turndown, or that there is a reason why not.
"
Class {
	#name : 'HTML5TurndownSuiteTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Markdown-Tests-Suites',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Suites'
}

{ #category : 'tests' }
HTML5TurndownSuiteTest >> testAllCases [

	| differences cases |
	differences := HTML5TurndownCase differences.
	cases := HTML5TurndownCase all.
	self assert: cases size equals: 147.
	cases do: [ :each |
		self assert: each name -> each text equals: each name -> (differences at: each name ifAbsent: [ each expected ]) ]
]

{ #category : 'tests' }
HTML5TurndownSuiteTest >> testListHasOnlyDifferences [

	| cases |
	cases := HTML5TurndownCase all reject: [ :each | each text = each expected ].
	self assertCollection: (cases collect: [ :each | each name ]) hasSameElements: HTML5TurndownCase differences keys
]
