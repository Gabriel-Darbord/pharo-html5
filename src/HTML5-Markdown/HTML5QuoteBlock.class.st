"
I am a quote: a `blockquote` element.
"
Class {
	#name : 'HTML5QuoteBlock',
	#superclass : 'HTML5ContainerBlock',
	#category : 'HTML5-Markdown-Blocks',
	#package : 'HTML5-Markdown',
	#tag : 'Blocks'
}

{ #category : 'testing' }
HTML5QuoteBlock >> canFollow: aBlock [
	"Two quotes under each other would be one."

	(aBlock isQuote or: [ (super canFollow: aBlock) not ]) ifTrue: [ ^ false ].
	^ aBlock endState ~~ #text or: [ self canInterruptText ]
]

{ #category : 'testing' }
HTML5QuoteBlock >> isQuote [

	^ true
]

{ #category : 'writing' }
HTML5QuoteBlock >> writeWith: aWriter [

	aWriter writeQuote: self
]
