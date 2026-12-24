"
I search in random pages with random selectors, and compare what I find with jsdom and css-select. The program `scripts/selectors/random.mjs` makes the pairs, with their answers. The environment variable `HTML5_SELECTOR_PAIRS` says where its file is. Without it, I am skipped.

The page docs/testing.md says how to make the file.
"
Class {
	#name : 'HTML5SelectorPairsTest',
	#superclass : 'TestCase',
	#instVars : [
		'cases'
	],
	#category : 'HTML5-Selectors-Tests-Suites',
	#package : 'HTML5-Selectors-Tests',
	#tag : 'Suites'
}

{ #category : 'accessing' }
HTML5SelectorPairsTest >> defaultTimeLimit [
	"A slow computer needs more than the ten seconds of SUnit."

	^ 1 minute
]

{ #category : 'running' }
HTML5SelectorPairsTest >> setUp [

	super setUp.
	(OSEnvironment current at: 'HTML5_SELECTOR_PAIRS' ifAbsent: [ nil ])
		ifNil: [ self skip: 'HTML5_SELECTOR_PAIRS names no file' ]
		ifNotNil: [ :path | cases := HTML5SelectorCases fromFile: path asFileReference ]
]

{ #category : 'tests' }
HTML5SelectorPairsTest >> testPlantedFaultsAreFound [

	HTML5SelectorFaultsTest faults do: [ :each |
		self assert: each key -> (each value value: cases copy) failures isEmpty equals: each key -> false ]
]

{ #category : 'tests' }
HTML5SelectorPairsTest >> testSameElementsInTheSameOrder [

	self assert: cases size >= 5000.
	self assertEmpty: cases failures
]
