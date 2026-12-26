"
My lists end too early, as what is in an item is too far to the left.
"
Class {
	#name : 'HTML5FaultyListPrinter',
	#superclass : 'HTML5MarkdownPrinter',
	#category : 'HTML5-Markdown-Tests-Faults',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Faults'
}

{ #category : 'private' }
HTML5FaultyListPrinter >> indentFor: aMark [

	^ (super indentFor: aMark) allButFirst
]
