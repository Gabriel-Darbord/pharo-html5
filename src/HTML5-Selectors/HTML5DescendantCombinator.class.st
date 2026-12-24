"
I am the space: the element on my right is somewhere in the one on my left.

```smalltalk
((HTML5Parser parse: '<div><p><b>1</b></div>') querySelectorAll: 'div b') size. ""1""
```
"
Class {
	#name : 'HTML5DescendantCombinator',
	#superclass : 'HTML5TransitiveCombinator',
	#category : 'HTML5-Selectors-Combinators',
	#package : 'HTML5-Selectors',
	#tag : 'Combinators'
}

{ #category : 'private - matching' }
HTML5DescendantCombinator >> failureAtEnd [

	^ #failsForAll
]

{ #category : 'private - matching' }
HTML5DescendantCombinator >> isFinal: aSymbol [
	"Does the result for one ancestor decide for those above it?"

	^ aSymbol == #matches or: [ aSymbol == #failsForAll ]
]

{ #category : 'private - has' }
HTML5DescendantCombinator >> nodesFrom: anElement do: aBlock [

	anElement descendantsDo: aBlock
]

{ #category : 'printing' }
HTML5DescendantCombinator >> printFirstOn: aStream [
	"It is not written there."

	
]

{ #category : 'printing' }
HTML5DescendantCombinator >> printOn: aStream [

	aStream space
]

{ #category : 'private - matching' }
HTML5DescendantCombinator >> relativeOf: anElement in: aSearch [

	^ aSearch parentElementOf: anElement
]
