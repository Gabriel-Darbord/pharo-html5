"
I am a test of a `writer`. My subclasses say in `newWriter` which one. In their HTML and in the text that they expect, the sign ¶ stands where a line ends.
"
Class {
	#name : 'HTML5WriterTestCase',
	#superclass : 'TestCase',
	#instVars : [
		'writer'
	],
	#category : 'HTML5-Markdown-Tests-Units',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Units'
}

{ #category : 'testing' }
HTML5WriterTestCase class >> isAbstract [

	^ self == HTML5WriterTestCase
]

{ #category : 'asserting' }
HTML5WriterTestCase >> assert: aString gives: aText [
	"A failure shows the HTML too."

	self assert: aString -> (self textOf: aString) equals: aString -> aText
]

{ #category : 'asserting' }
HTML5WriterTestCase >> assert: aString gives: aText losing: anArray [
	"The array has how each loss prints."

	self assert: aString gives: aText.
	self assert: aString -> (writer losses collect: [ :each | each printString ] as: Array) equals: aString -> anArray
]

{ #category : 'private' }
HTML5WriterTestCase >> newWriter [

	^ HTML5MarkdownWriter new
]

{ #category : 'running' }
HTML5WriterTestCase >> setUp [

	super setUp.
	writer := self newWriter
]

{ #category : 'private' }
HTML5WriterTestCase >> textOf: aString [

	| page |
	page := HTML5Parser parse: (aString copyReplaceAll: '¶' with: String lf).
	^ (writer textOf: page) copyReplaceAll: String lf with: '¶'
]
