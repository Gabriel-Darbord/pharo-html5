"
I run the selector tests of web-platform-tests, which are in `tests/wpt-selectors`. I count the files and the cases, so that I fail when one is lost.

The list `tests/wpt-selectors/left-out.md` names each file and each case that is not there, with the reason.
"
Class {
	#name : 'HTML5SelectorSuiteTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Selectors-Tests-Suites',
	#package : 'HTML5-Selectors-Tests',
	#tag : 'Suites'
}

{ #category : 'private' }
HTML5SelectorSuiteTest >> assertFile: aName hasFiles: anInteger cases: anotherInteger [

	| cases |
	cases := HTML5SelectorCases named: aName.
	self assert: cases files size equals: anInteger.
	self assert: cases size equals: anotherInteger.
	self assertEmpty: cases failures
]

{ #category : 'tests' }
HTML5SelectorSuiteTest >> testCssSelectors [

	self assertFile: 'css-selectors' hasFiles: 336 cases: 10350
]

{ #category : 'tests' }
HTML5SelectorSuiteTest >> testDomNodes [
	"querySelector, querySelectorAll, matches and closest."

	self assertFile: 'dom-nodes' hasFiles: 64 cases: 7834
]

{ #category : 'tests' }
HTML5SelectorSuiteTest >> testParsing [
	"What is a selector, and how it is printed."

	self assertFile: 'parsing' hasFiles: 21 cases: 922
]
