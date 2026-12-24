"
I am `~`: the element on my right comes somewhere after the one on my left, in the same parent.

```smalltalk
((HTML5Parser parse: '<h1>1</h1><p>2<p>3') querySelectorAll: 'h1 ~ p') size. ""2""
```
"
Class {
	#name : 'HTML5SubsequentSiblingCombinator',
	#superclass : 'HTML5TransitiveCombinator',
	#category : 'HTML5-Selectors-Combinators',
	#package : 'HTML5-Selectors',
	#tag : 'Combinators'
}

{ #category : 'accessing' }
HTML5SubsequentSiblingCombinator class >> sign [

	^ $~
]

{ #category : 'private - matching' }
HTML5SubsequentSiblingCombinator >> failureAtEnd [

	^ #failsForSiblings
]

{ #category : 'private - matching' }
HTML5SubsequentSiblingCombinator >> isFinal: aSymbol [
	"Does the result for one sibling decide for those before it?"

	^ aSymbol ~~ #failsHere
]

{ #category : 'private - has' }
HTML5SubsequentSiblingCombinator >> nodesFrom: anElement do: aBlock [

	| node |
	node := anElement nextSibling.
	[ node isNil ] whileFalse: [
			aBlock value: node.
			node := node nextSibling ]
]

{ #category : 'private - matching' }
HTML5SubsequentSiblingCombinator >> relativeOf: anElement in: aSearch [

	^ aSearch elementBefore: anElement
]
