"
I run the tree construction tests of web-platform-tests, which are in `tests/wpt`. A case that names no scripting mode is run in both.

I count the files, the cases, the fragments and the runs, so that I fail when one is lost.

The files `scripted_*.dat` are left out: the tree of their cases depends on scripts that change the document while the page is parsed, and this parser runs none.

The files also give the parse errors of some cases, but not with the codes of the standard, and web-platform-tests compares the trees only. I do the same.
"
Class {
	#name : 'HTML5TreeSuiteTest',
	#superclass : 'TestCase',
	#instVars : [
		'cases'
	],
	#category : 'HTML5-Tests-Tree Construction',
	#package : 'HTML5-Tests',
	#tag : 'Tree Construction'
}

{ #category : 'private' }
HTML5TreeSuiteTest >> assertAll: someCases scripting: aBoolean [

	someCases do: [ :each |
		self assert: each -> (HTML5TreeDump of: (each parseScripting: aBoolean)) equals: each -> each expectedTree ]
]

{ #category : 'private' }
HTML5TreeSuiteTest >> files [

	^ (HTML5Repository fileAt: 'tests/wpt') files select: [ :each | each extension = 'dat' ]
]

{ #category : 'running' }
HTML5TreeSuiteTest >> setUp [

	super setUp.
	cases := self unscriptedFiles flatCollect: [ :each | HTML5TreeCase allInFile: each basename ]
]

{ #category : 'tests' }
HTML5TreeSuiteTest >> testDocumentsWithScripting [

	self assertAll: (cases select: [ :each | each isFragment not and: [ each scriptingModes includes: true ] ]) scripting: true
]

{ #category : 'tests' }
HTML5TreeSuiteTest >> testDocumentsWithoutScripting [

	self assertAll: (cases select: [ :each | each isFragment not and: [ each scriptingModes includes: false ] ]) scripting: false
]

{ #category : 'tests' }
HTML5TreeSuiteTest >> testEveryCaseIsThere [
	"The numbers are those of the pinned version."

	| scripted |
	self assert: self files size equals: 62.
	scripted := self files flatCollect: [ :each | HTML5TreeCase allInFile: each basename ].
	self assert: scripted size equals: 1973.
	self assert: (scripted count: [ :each | each isFragment ]) equals: 206.
	self assert: self unscriptedFiles size equals: 58.
	self assert: cases size equals: 1967.
	self assert: (cases inject: 0 into: [ :sum :each | sum + each scriptingModes size ]) equals: 3898
]

{ #category : 'tests' }
HTML5TreeSuiteTest >> testFragmentsWithScripting [

	self assertAll: (cases select: [ :each | each isFragment and: [ each scriptingModes includes: true ] ]) scripting: true
]

{ #category : 'tests' }
HTML5TreeSuiteTest >> testFragmentsWithoutScripting [

	self assertAll: (cases select: [ :each | each isFragment and: [ each scriptingModes includes: false ] ]) scripting: false
]

{ #category : 'private' }
HTML5TreeSuiteTest >> unscriptedFiles [

	^ self files reject: [ :each | each basename beginsWith: 'scripted_' ]
]
