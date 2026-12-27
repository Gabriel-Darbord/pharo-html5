"
I write Markdown with a fault on purpose, so that a test can show that the comparison with other readers finds it. My faults are those of `faults`:

- a character of the text that means something in Markdown gets no backslash;
- the second line of an item is one space too far to the left, so the list ends too early;
- the fence around code is always as long as that of the style.
"
Class {
	#name : 'HTML5FaultyMarkdownWriter',
	#superclass : 'HTML5MarkdownWriter',
	#instVars : [
		'fault'
	],
	#category : 'HTML5-Markdown-Tests-Faults',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Faults'
}

{ #category : 'accessing' }
HTML5FaultyMarkdownWriter class >> faults [

	^ #( 'lost escape' 'list that ends too early' 'fence that is too short' )
]

{ #category : 'accessing' }
HTML5FaultyMarkdownWriter >> fault: aString [

	fault := aString
]

{ #category : 'private' }
HTML5FaultyMarkdownWriter >> printerClass [

	fault = 'list that ends too early' ifTrue: [ ^ HTML5FaultyListPrinter ].
	fault = 'fence that is too short' ifTrue: [ ^ HTML5FaultyFencePrinter ].
	^ super printerClass
]

{ #category : 'private' }
HTML5FaultyMarkdownWriter >> spellerClass [

	^ fault = 'lost escape'
		  ifTrue: [ HTML5FaultySpeller ]
		  ifFalse: [ super spellerClass ]
]
