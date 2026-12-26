"
My fences are too short for some code.
"
Class {
	#name : 'HTML5FaultyFencePrinter',
	#superclass : 'HTML5MarkdownPrinter',
	#category : 'HTML5-Markdown-Tests-Faults',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Faults'
}

{ #category : 'private' }
HTML5FaultyFencePrinter >> fenceFor: aCode [

	^ writer fence
]
