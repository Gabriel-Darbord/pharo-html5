"
I am one of the files in `tests/wpt-selectors`: trees, and questions about them with the answers that the web platform tests expect. A script takes them from the pages of these tests; see `scripts/selectors/extract.mjs` for what is in the file.

```smalltalk
| cases |
cases := HTML5SelectorCases named: 'parsing'.
cases size > 900. ""true""
cases failures. ""#()""
```
"
Class {
	#name : 'HTML5SelectorCases',
	#superclass : 'Object',
	#instVars : [
		'trees',
		'files',
		'built',
		'search',
		'change'
	],
	#category : 'HTML5-Selectors-Tests-Support',
	#package : 'HTML5-Selectors-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
HTML5SelectorCases class >> fromFile: aFileReference [

	^ self new
		  contents: (aFileReference readStreamDo: [ :stream | STONJSON fromStream: stream ]);
		  yourself
]

{ #category : 'instance creation' }
HTML5SelectorCases class >> named: aString [
	"The name is that of a file, without its ending."

	^ self new
		  contents: (STONJSON fromString: (HTML5Repository contentsAt: 'tests/wpt-selectors/' , aString , '.json'));
		  yourself
]

{ #category : 'private' }
HTML5SelectorCases >> answerOf: aDictionary [
	"Answer #error, #valid, or what the test asks for."

	| selector method |
	selector := [ self selectorOf: aDictionary ]
		            on: HTML5SelectorError
		            do: [ ^ #error ].
	(aDictionary includesKey: 'valid') ifTrue: [ ^ #valid ].
	method := aDictionary at: 'method'.
	method = 'parse' ifTrue: [ ^ true ].
	method = 'print' ifTrue: [ ^ selector printString ].
	^ self find: selector for: aDictionary
]

{ #category : 'accessing' }
HTML5SelectorCases >> change: aBlock [
	"The block gets the text of each selector and answers the text to use in its place. With a wrong block, a test can see whether these cases find the fault."

	change := aBlock
]

{ #category : 'initialization' }
HTML5SelectorCases >> contents: aDictionary [

	trees := aDictionary at: 'trees'.
	files := aDictionary at: 'files'
]

{ #category : 'private' }
HTML5SelectorCases >> expectedOf: aDictionary [
	"Answer #error, or #valid when the test only says that the selector is right."

	(aDictionary includesKey: 'error') ifTrue: [ ^ #error ].
	(aDictionary includesKey: 'valid') ifTrue: [ ^ #valid ].
	^ aDictionary at: 'value'
]

{ #category : 'running' }
HTML5SelectorCases >> failures [
	"Answer a line for each case with another answer."

	^ Array streamContents: [ :stream |
			  files do: [ :file |
					  (file at: 'cases') withIndexDo: [ :case :index |
							  | wanted actual |
							  wanted := self expectedOf: case.
							  actual := self answerOf: case.
							  wanted = actual ifFalse: [
									  stream nextPut: ('{1} case {2}, {3} {4}: expected {5}, got {6}' format: {
												   (file at: 'path').
												   index.
												   (case at: 'method').
												   (case at: 'selector').
												   wanted printString.
												   actual printString }) ] ] ] ]
]

{ #category : 'accessing' }
HTML5SelectorCases >> files [
	"Answer the names of the pages of the tests."

	^ files collect: [ :each | each at: 'path' ]
]

{ #category : 'private' }
HTML5SelectorCases >> find: aSelector for: aDictionary [
	"Answer true, false, nil, or the number of each element in its tree."

	| tree node method |
	tree := self treeAt: (aDictionary at: 'tree').
	node := tree at: (aDictionary at: 'scope') + 1.
	method := aDictionary at: 'method'.
	method = 'matches' ifTrue: [ ^ node matches: aSelector ].
	method = 'closest' ifTrue: [ ^ self numberOf: (node closest: aSelector) in: tree ].
	method = 'querySelector' ifTrue: [ ^ self numberOf: (node querySelector: aSelector) in: tree ].
	^ (search value: aSelector value: node) collect: [ :each | self numberOf: each in: tree ]
]

{ #category : 'initialization' }
HTML5SelectorCases >> initialize [

	super initialize.
	built := Dictionary new.
	change := [ :text | text ].
	search := [ :selector :node | node querySelectorAll: selector ]
]

{ #category : 'private' }
HTML5SelectorCases >> numberOf: anElement in: anArray [

	^ anElement ifNotNil: [ (anArray identityIndexOf: anElement) - 1 ]
]

{ #category : 'initialization' }
HTML5SelectorCases >> search: aBlock [
	"The block gets a selector and a node, and answers the elements in the node. With a wrong block, a test can see whether these cases find the fault."

	search := aBlock
]

{ #category : 'private' }
HTML5SelectorCases >> selectorOf: aDictionary [

	^ HTML5Selector
		  on: (change value: (aDictionary at: 'selector'))
		  namespaces: (aDictionary at: 'namespaces' ifAbsent: [ Dictionary new ])
]

{ #category : 'accessing' }
HTML5SelectorCases >> size [

	^ files sum: [ :each | (each at: 'cases') size ]
]

{ #category : 'private' }
HTML5SelectorCases >> treeAt: anInteger [
	"Answer the top of the tree, or nil when it is an element, followed by all elements."

	^ built at: anInteger ifAbsentPut: [
			  | root |
			  root := (HTML5SelectorTree on: (trees at: anInteger)) root.
			  Array streamContents: [ :stream |
					  root isElement ifTrue: [ stream nextPut: nil ].
					  stream nextPut: root.
					  root elementsDo: [ :each | stream nextPut: each ] ] ]
]
