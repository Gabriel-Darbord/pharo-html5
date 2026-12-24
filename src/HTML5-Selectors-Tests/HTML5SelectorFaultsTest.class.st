"
I test the tests: I search with a planted fault, and `HTML5SelectorCases` must report failures.
"
Class {
	#name : 'HTML5SelectorFaultsTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Selectors-Tests-Suites',
	#package : 'HTML5-Selectors-Tests',
	#tag : 'Suites'
}

{ #category : 'accessing' }
HTML5SelectorFaultsTest class >> faults [
	"Answer the name of each fault with a block that puts it in cases."

	^ {
		  ('a wrong :nth-last-child'
		   -> [ :cases | cases change: [ :text | text copyReplaceAll: ':nth-last-child(' with: ':nth-child(' ] ]).
		  ('a wrong of S' -> [ :cases | cases change: [ :text | text copyReplaceAll: '(2 of ' with: '(1 of ' ] ]).
		  ('an element twice' -> [ :cases |
			   cases search: [ :selector :node |
					   (node querySelectorAll: selector) in: [ :found |
							   found size > 2
								   ifTrue: [ found , { found last } ]
								   ifFalse: [ found ] ] ] ]).
		  ('a list without duplicates taken out' -> [ :cases |
			   cases search: [ :selector :node |
				   selector alternatives flatCollect: [ :each | node querySelectorAll: (HTML5Selector alternatives: { each }) ] ] ]).
		  ('another order' -> [ :cases | cases search: [ :selector :node | (node querySelectorAll: selector) reversed ] ]).
		  ('the last element lost' -> [ :cases |
			   cases search: [ :selector :node |
					   (node querySelectorAll: selector) in: [ :found |
							   found size > 2
								   ifTrue: [ found allButLast ]
								   ifFalse: [ found ] ] ] ]) }
]

{ #category : 'accessing' }
HTML5SelectorFaultsTest >> defaultTimeLimit [
	"A slow computer needs more than the ten seconds of SUnit."

	^ 1 minute
]

{ #category : 'tests' }
HTML5SelectorFaultsTest >> testFaultsAreFound [

	| cases |
	cases := #( 'dom-nodes' 'css-selectors' ) collect: [ :each | HTML5SelectorCases named: each ].
	self class faults do: [ :fault |
			| failures |
			failures := cases flatCollect: [ :each | (fault value value: each copy) failures ].
			self assert: fault key -> failures isEmpty equals: fault key -> false ]
]

{ #category : 'tests' }
HTML5SelectorFaultsTest >> testRightSearchHasNoFault [
	"So what the other test finds comes from the faults."

	| cases |
	cases := HTML5SelectorCases named: 'dom-nodes'.
	cases search: [ :selector :node | node querySelectorAll: selector printString ].
	self assertEmpty: cases failures
]
