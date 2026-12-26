"
I am a block that is a little to the right of the others, such as a `dd` element in a text to read.
"
Class {
	#name : 'HTML5IndentedBlock',
	#superclass : 'HTML5ContainerBlock',
	#category : 'HTML5-Markdown-Blocks',
	#package : 'HTML5-Markdown',
	#tag : 'Blocks'
}

{ #category : 'testing' }
HTML5IndentedBlock >> isIndented [

	^ true
]

{ #category : 'writing' }
HTML5IndentedBlock >> writeWith: aWriter [

	aWriter writeIndented: self
]
