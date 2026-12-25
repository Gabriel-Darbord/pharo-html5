"
I am the line between two parts of a text: an `hr` element.
"
Class {
	#name : 'HTML5RuleBlock',
	#superclass : 'HTML5Block',
	#category : 'HTML5-Markdown-Blocks',
	#package : 'HTML5-Markdown',
	#tag : 'Blocks'
}

{ #category : 'writing' }
HTML5RuleBlock >> writeWith: aWriter [

	aWriter writeRule: self
]
