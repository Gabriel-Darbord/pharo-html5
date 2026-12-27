"
I write the pages of the way there and back as Markdown, for `scripts/markdown/compare.mjs`, which reads the texts with other programs and compares the pages.

The environment variable `HTML5_MARKDOWN_CASES` names the file with the pages. I am skipped without it. The texts go into the file `written.json` next to it.
"
Class {
	#name : 'HTML5MarkdownCasesTest',
	#superclass : 'TestCase',
	#instVars : [
		'path'
	],
	#category : 'HTML5-Markdown-Tests-Suites',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Suites'
}

{ #category : 'accessing' }
HTML5MarkdownCasesTest >> defaultTimeLimit [
	"A slow computer needs more than the ten seconds of SUnit."

	^ 5 minutes
]

{ #category : 'running' }
HTML5MarkdownCasesTest >> setUp [

	super setUp.
	path := OSEnvironment current at: 'HTML5_MARKDOWN_CASES' ifAbsent: [ nil ].
	path ifNil: [ self skip: 'HTML5_MARKDOWN_CASES names no file' ]
]

{ #category : 'tests' }
HTML5MarkdownCasesTest >> testWriteThePages [

	| cases target |
	cases := HTML5MarkdownCases fromFile: path asFileReference.
	target := path asFileReference parent / 'written.json'.
	cases writeTo: target.
	self assert: cases size > 5000.
	self assert: target exists
]
