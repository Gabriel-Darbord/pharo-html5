"
I am `+`: the element on my right is the next one after the one on my left, in the same parent.

```smalltalk
((HTML5Parser parse: '<h1>1</h1><p>2<p>3') querySelector: 'h1 + p') text. ""'2'""
```
"
Class {
	#name : 'HTML5NextSiblingCombinator',
	#superclass : 'HTML5Combinator',
	#category : 'HTML5-Selectors-Combinators',
	#package : 'HTML5-Selectors',
	#tag : 'Combinators'
}

{ #category : 'accessing' }
HTML5NextSiblingCombinator class >> sign [

	^ $+
]

{ #category : 'private - matching' }
HTML5NextSiblingCombinator >> match: anElement with: aComplexSelector at: anInteger in: aSearch [

	^ (aSearch elementBefore: anElement)
		  ifNil: [ #failsForSiblings ]
		  ifNotNil: [ :sibling | aComplexSelector match: sibling at: anInteger in: aSearch ]
]

{ #category : 'private - has' }
HTML5NextSiblingCombinator >> nodesFrom: anElement do: aBlock [

	| node |
	node := anElement nextSibling.
	[ node isNil ] whileFalse: [
			aBlock value: node.
			node := node isElement ifFalse: [ node nextSibling ] ]
]

{ #category : 'private - matching' }
HTML5NextSiblingCombinator >> relativeOf: anElement in: aSearch [

	^ aSearch elementBefore: anElement
]
