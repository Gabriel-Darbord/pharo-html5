"
I run the tokenizer tests of html5lib-tests, which are in `tests/html5lib-tests/tokenizer`: the tokens and the parse errors of each case, from each of its initial states.

I count the cases of each file, so that I fail when one is lost.

The errors of 16 cases are not those of the file, see `columnsBeforeTheEnd`. The file `xmlViolation.test` is about the coercion for XML, which `HTML5XmlCoercionTest` tests.
"
Class {
	#name : 'HTML5TokenizerSuiteTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Tests-Suites',
	#package : 'HTML5-Tests',
	#tag : 'Suites'
}

{ #category : 'private' }
HTML5TokenizerSuiteTest >> columnsBeforeTheEnd [
	"The input of these cases is a processing instruction with a target and data but no end, such as <?a a. The file has the error in column 4, just after the target. The standard says of the error eof-in-processing-instruction: 'This error occurs if the parser encounters the end of the input stream in a processing instruction', and the end of the input is in column 6, or 7 for the case whose input ends with a question mark. The cases <?a and <!-- a of the same file do have the column of the end."

	| columns |
	columns := Dictionary new.
	1168 to: 1183 do: [ :each | columns at: 'test3.test' -> each put: 6 ].
	columns at: 'test3.test' -> 1175 put: 7.
	^ columns
]

{ #category : 'private' }
HTML5TokenizerSuiteTest >> errorsOf: aCase [

	^ self columnsBeforeTheEnd
		  at: aCase source
		  ifPresent: [ :column | { ('eof-in-processing-instruction (1:{1})' format: { column }) } ]
		  ifAbsent: [ aCase expectedErrors ]
]

{ #category : 'running' }
HTML5TokenizerSuiteTest >> run: aCase in: aStateName [

	aCase runIn: aStateName do: [ :tokens :errors |
			self assert: aCase -> tokens equals: aCase -> aCase expectedTokens.
			self assert: aCase -> errors equals: aCase -> (self errorsOf: aCase) ]
]

{ #category : 'running' }
HTML5TokenizerSuiteTest >> runFile: aFileName count: anInteger [

	| cases |
	cases := HTML5TokenizerCase allInFile: aFileName.
	self assert: cases size equals: anInteger.
	cases do: [ :each | each initialStates do: [ :state | self run: each in: state ] ]
]

{ #category : 'tests' }
HTML5TokenizerSuiteTest >> testContentModelFlags [

	self runFile: 'contentModelFlags.test' count: 14
]

{ #category : 'tests' }
HTML5TokenizerSuiteTest >> testDomjs [

	self runFile: 'domjs.test' count: 40
]

{ #category : 'tests' }
HTML5TokenizerSuiteTest >> testEntities [

	self runFile: 'entities.test' count: 80
]

{ #category : 'tests' }
HTML5TokenizerSuiteTest >> testEscapeFlag [

	self runFile: 'escapeFlag.test' count: 5
]

{ #category : 'tests' }
HTML5TokenizerSuiteTest >> testEveryFileIsRun [
	"The number of files, and that of all cases, are those of the pinned version. Each file but xmlViolation.test has a test here."

	| files names |
	files := (HTML5Repository fileAt: 'tests/html5lib-tests/tokenizer') files select: [ :each | each extension = 'test' ].
	self assert: files size equals: 14.
	self assert: (files inject: 0 into: [ :sum :each | sum + (HTML5TokenizerCase allInFile: each basename) size ]) equals: 6824.
	names := self class testSelectors flatCollect: [ :each |
		         (self class >> each) literals select: [ :literal | literal isString and: [ literal endsWith: '.test' ] ] ].
	self assertCollection: names , #( 'xmlViolation.test' ) hasSameElements: (files collect: [ :each | each basename ])
]

{ #category : 'tests' }
HTML5TokenizerSuiteTest >> testNamedEntities [

	self runFile: 'namedEntities.test' count: 4210
]

{ #category : 'tests' }
HTML5TokenizerSuiteTest >> testNumericEntities [

	self runFile: 'numericEntities.test' count: 336
]

{ #category : 'tests' }
HTML5TokenizerSuiteTest >> testPendingSpecChanges [

	self runFile: 'pendingSpecChanges.test' count: 1
]

{ #category : 'tests' }
HTML5TokenizerSuiteTest >> testTest1 [

	self runFile: 'test1.test' count: 69
]

{ #category : 'tests' }
HTML5TokenizerSuiteTest >> testTest2 [

	self runFile: 'test2.test' count: 46
]

{ #category : 'tests' }
HTML5TokenizerSuiteTest >> testTest3 [

	self runFile: 'test3.test' count: 1606
]

{ #category : 'tests' }
HTML5TokenizerSuiteTest >> testTest4 [

	self runFile: 'test4.test' count: 85
]

{ #category : 'tests' }
HTML5TokenizerSuiteTest >> testUnicodeChars [

	self runFile: 'unicodeChars.test' count: 323
]

{ #category : 'tests' }
HTML5TokenizerSuiteTest >> testUnicodeCharsProblematic [

	self runFile: 'unicodeCharsProblematic.test' count: 5
]
