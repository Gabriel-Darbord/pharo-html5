"
I am `>`: the element on my right is a child of the one on my left.

```smalltalk
((HTML5Parser parse: '<div><p><b>1</b></div>') querySelectorAll: 'div > b') size. ""0""
```
"
Class {
	#name : 'HTML5ChildCombinator',
	#superclass : 'HTML5Combinator',
	#category : 'HTML5-Selectors-Combinators',
	#package : 'HTML5-Selectors',
	#tag : 'Combinators'
}

{ #category : 'accessing' }
HTML5ChildCombinator class >> sign [

	^ $>
]

{ #category : 'private - matching' }
HTML5ChildCombinator >> match: anElement with: aComplexSelector at: anInteger in: aSearch [
	"Siblings have the same parent."

	| parent result |
	parent := aSearch parentElementOf: anElement.
	parent ifNil: [ ^ #failsForAll ].
	result := aComplexSelector match: parent at: anInteger in: aSearch.
	^ result == #failsHere
		  ifTrue: [ #failsForSiblings ]
		  ifFalse: [ result ]
]

{ #category : 'private - has' }
HTML5ChildCombinator >> nodesFrom: anElement do: aBlock [

	anElement childrenDo: aBlock
]

{ #category : 'private - matching' }
HTML5ChildCombinator >> relativeOf: anElement in: aSearch [

	^ aSearch parentElementOf: anElement
]
