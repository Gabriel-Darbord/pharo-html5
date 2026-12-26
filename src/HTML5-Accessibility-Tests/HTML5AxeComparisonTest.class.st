"
I compare this library with axe-core, and each difference must have an explanation. The program `scripts/accessibility/axe.mjs` asks axe-core. The environment variable `HTML5_AXE_ANSWERS` names the file that it wrote. When the answers are about real pages, `HTML5_AXE_PAGES` names the folder with the pages. Without the first one, I am skipped.

The page docs/testing.md says how to make the file.
"
Class {
	#name : 'HTML5AxeComparisonTest',
	#superclass : 'TestCase',
	#instVars : [
		'comparison'
	],
	#category : 'HTML5-Accessibility-Tests-Suites',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Suites'
}

{ #category : 'accessing' }
HTML5AxeComparisonTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'running' }
HTML5AxeComparisonTest >> fileNamedBy: aVariable [
	"Answer nil without the variable."

	^ OSEnvironment current at: aVariable ifPresent: [ :path | path asFileReference ] ifAbsent: [ nil ]
]

{ #category : 'running' }
HTML5AxeComparisonTest >> setUp [

	super setUp.
	comparison := HTML5AxeComparison new
		              readFile: ((self fileNamedBy: 'HTML5_AXE_ANSWERS') ifNil: [ self skip: 'HTML5_AXE_ANSWERS names no file' ])
		              folder: (self fileNamedBy: 'HTML5_AXE_PAGES');
		              yourself
]

{ #category : 'tests' }
HTML5AxeComparisonTest >> testEachDifferenceIsExplained [

	self assertEmpty: comparison unexplained
]

{ #category : 'tests' }
HTML5AxeComparisonTest >> testPlantedFaultsAreFound [
	"No explanation is so wide that it hides a fault."

	{
		[ :tree | tree nameClass: HTML5WrongOrderName ].
		[ :tree | tree nameClass: HTML5HiddenTextName ].
		[ :tree | tree elementClass: HTML5WrongRoleElement ] } do: [ :each |
			comparison treeMaker: [ :page | each value: (HTML5FaultyTree on: page) ].
			self denyEmpty: comparison unexplained ]
]
