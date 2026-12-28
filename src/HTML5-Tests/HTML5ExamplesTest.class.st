"
I run the examples of the class comments, of the README and of the pages in `docs`. An example is a block of code marked `smalltalk`. A line that ends with a comment, after its full stop, says what the expression prints:

    3 + 4. ""7""

A quote in the result is written twice, as the comment is one of Pharo. A block that has no such line is not run, but it must compile.
"
Class {
	#name : 'HTML5ExamplesTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Tests-Tools',
	#package : 'HTML5-Tests',
	#tag : 'Tools'
}

{ #category : 'private' }
HTML5ExamplesTest >> examplesIn: aString [
	"Answer the lines of each block marked as smalltalk."

	| blocks lines |
	blocks := OrderedCollection new.
	lines := nil.
	aString lines do: [ :line |
			line = '```smalltalk'
				ifTrue: [ blocks add: (lines := OrderedCollection new) ]
				ifFalse: [
						line = '```' ifTrue: [ lines := nil ].
						lines ifNotNil: [ lines add: line ] ] ].
	^ blocks
]

{ #category : 'private' }
HTML5ExamplesTest >> packages [
	"Answer the packages whose class comments I run."

	^ #( 'HTML5' 'HTML5-EastAsian' 'HTML5-Generator' 'HTML5-Tests' )
]

{ #category : 'private' }
HTML5ExamplesTest >> resultIn: aLine [
	"Answer what is between the quotes at the end of the line, or nil."

	| start |
	(aLine endsWith: '"') ifFalse: [ ^ nil ].
	start := aLine indexOfSubCollection: '. "'.
	^ start = 0 ifFalse: [ (aLine copyFrom: start + 3 to: aLine size - 1) copyReplaceAll: '""' with: '"' ]
]

{ #category : 'running' }
HTML5ExamplesTest >> runExample: lines from: aSource [
	"Each result is that of all the lines before it, as a reader would run them. Answer how many results were checked."

	| count code |
	count := 0.
	code := ''.
	lines do: [ :line |
			code := code , line , String cr.
			(self resultIn: line) ifNotNil: [ :result |
					count := count + 1.
					self assert: aSource -> line -> (self class compiler evaluate: code) printString equals: aSource -> line -> result ] ].
	self class compiler compile: 'example' , String cr , code.
	^ count
]

{ #category : 'running' }
HTML5ExamplesTest >> runExamplesIn: aString from: aSource [

	^ (self examplesIn: aString) inject: 0 into: [ :count :lines | count + (self runExample: lines from: aSource) ]
]

{ #category : 'running' }
HTML5ExamplesTest >> runExamplesInFile: aFileReference [

	^ self runExamplesIn: aFileReference contents from: aFileReference basename
]

{ #category : 'tests' }
HTML5ExamplesTest >> testClassComments [

	| classes count |
	classes := (self packages flatCollect: [ :each | each asPackage definedClasses ]) , { BaselineOfHTML5 }.
	count := classes inject: 0 into: [ :sum :class | sum + (self runExamplesIn: class comment from: class name) ].
	self assert: count > 50
]

{ #category : 'tests' }
HTML5ExamplesTest >> testEveryClassHasAComment [

	self packages do: [ :each |
		each asPackage definedClasses do: [ :class | self assert: class -> class hasComment equals: class -> true ] ]
]

{ #category : 'tests' }
HTML5ExamplesTest >> testReadmeAndPages [

	self assert: (self runExamplesInFile: (HTML5Repository fileAt: 'README.md')) > 0.
	self assert: (self runExamplesInFile: (HTML5Repository fileAt: 'docs/usage.md')) > 0.
	(HTML5Repository fileAt: 'docs') files do: [ :each | self runExamplesInFile: each ]
]
