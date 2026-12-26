"
I write the pages of a file as Markdown, for the programs of `scripts/markdown` that read them again. `cases.mjs` makes the file. For each page I write

- the Markdown with all HTML kept, which has to give the same tree, and what the writer reports as lost;
- the Markdown by default and without HTML, which has to give the same words;
- the Markdown of three writers with a fault, which the comparison has to find.

```smalltalk
(HTML5MarkdownCases fromFile: 'cases.json' asFileReference) writeTo: 'written.json' asFileReference
```
"
Class {
	#name : 'HTML5MarkdownCases',
	#superclass : 'Object',
	#instVars : [
		'cases'
	],
	#category : 'HTML5-Markdown-Tests-Suites',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Suites'
}

{ #category : 'instance creation' }
HTML5MarkdownCases class >> fromFile: aFileReference [

	^ self new
		  cases: (STONJSON fromString: aFileReference contents);
		  yourself
]

{ #category : 'initialization' }
HTML5MarkdownCases >> cases: aCollection [

	cases := aCollection
]

{ #category : 'accessing' }
HTML5MarkdownCases >> size [

	^ cases size
]

{ #category : 'accessing' }
HTML5MarkdownCases >> textsOf: aCase [

	| page writer texts |
	page := HTML5Parser parse: (aCase at: 'html').
	texts := OrderedDictionary new.
	writer := self writer: HTML5MarkdownWriter new for: aCase.
	texts at: 'default' put: (writer textOf: page).
	writer keepNoHTML.
	texts at: 'keepNoHTML' put: (writer textOf: page).
	writer keepAllHTML.
	texts at: 'keepAllHTML' put: (writer textOf: page).
	texts at: 'losses' put: (writer losses collect: [ :each | each printString ] as: Array).
	texts at: 'faults' put: (OrderedDictionary newFromPairs: (HTML5FaultyMarkdownWriter faults flatCollect: [ :each |
					  writer := self
						            writer: (HTML5FaultyMarkdownWriter new
								             fault: each;
								             yourself)
						            for: aCase.
					  writer keepAllHTML.
					  {
						  each.
						  (writer textOf: page) } ])).
	^ texts
]

{ #category : 'writing' }
HTML5MarkdownCases >> writeTo: aFileReference [

	aFileReference ensureDelete.
	aFileReference writeStreamDo: [ :stream |
			stream nextPut: $[.
			cases do: [ :each | stream nextPutAll: (STONJSON toString: (self textsOf: each)) ] separatedBy: [
					stream
						nextPut: $,;
						nextPut: Character lf ].
			stream nextPut: $] ]
]

{ #category : 'private' }
HTML5MarkdownCases >> writer: aWriter for: aCase [
	"The styles of the page are the names of settings, with their values."

	aWriter isGitHub: (aCase at: 'github').
	(aCase at: 'styles') keysAndValuesDo: [ :name :value |
			aWriter perform: (name , ':') asSymbol with: ((name endsWith: 'Style')
					 ifTrue: [ value asSymbol ]
					 ifFalse: [ value ]) ].
	^ aWriter
]
