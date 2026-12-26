"
I run the tests of web-platform-tests for `innerText`, which are in `tests/wpt-innertext`.

This library reads no style sheet and no `style` attribute. The tests that need one are in `left-out.json`, each with the style that it needs. I run these too: when one of them gives the right text, it has no place in that list, and I fail.
"
Class {
	#name : 'HTML5InnerTextSuiteTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Markdown-Tests-Suites',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Suites'
}

{ #category : 'private' }
HTML5InnerTextSuiteTest >> leftOut [
	"Answer a dictionary with the number of each test that is left out, and why."

	^ (STONJSON fromString: (HTML5Repository contentsAt: 'tests/wpt-innertext/left-out.json'))
		  collect: [ :each | (each at: 'test') -> each ]
		  as: Dictionary
]

{ #category : 'tests' }
HTML5InnerTextSuiteTest >> testAllOthers [

	| leftOut |
	leftOut := self leftOut.
	HTML5InnerTextCase all withIndexDo: [ :each :index |
		(leftOut includesKey: index) ifFalse: [ self assert: each -> each innerText equals: each -> each expected ] ]
]

{ #category : 'tests' }
HTML5InnerTextSuiteTest >> testEveryTestIsThere [
	"265 of them are at the start of a line, and 11 are for browsers that support a property."

	self assert: HTML5InnerTextCase all size equals: 276
]

{ #category : 'tests' }
HTML5InnerTextSuiteTest >> testLeftOut [

	| cases |
	cases := HTML5InnerTextCase all.
	self leftOut keysAndValuesDo: [ :index :each |
			| case |
			case := cases at: index.
			self assert: (each at: 'html') equals: case html.
			self assert: ((case html includesSubstring: 'style=') or: [ case html includesSubstring: 'class=' ]).
			self denyEmpty: (each at: 'reason').
			self assert: case -> case isRight equals: case -> false ]
]
