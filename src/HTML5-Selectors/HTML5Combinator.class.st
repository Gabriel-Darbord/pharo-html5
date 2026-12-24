"
I stand between two compounds and say how the element on my right is related to the one on my left. My subclasses are the four combinators of the standard.

I work in three ways. `match:with:at:in:` looks for an element on the left, `nodesFrom:do:` gives the nodes that can stand on the right, and `originsOf:in:` finds all elements on the left for a whole collection.

For a descendant or a later sibling there can be many elements to try. I first try one after the other. When this gets long, I keep the result for each element in the memory of the search, so that no element is tried twice.
"
Class {
	#name : 'HTML5Combinator',
	#superclass : 'Object',
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Selectors-Combinators',
	#package : 'HTML5-Selectors',
	#tag : 'Combinators'
}

{ #category : 'private' }
HTML5Combinator class >> signed: aCharacter [
	"Answer a new combinator, or nil when the sign is none."

	aCharacter = $> ifTrue: [ ^ HTML5ChildCombinator new ].
	aCharacter = $+ ifTrue: [ ^ HTML5NextSiblingCombinator new ].
	aCharacter = $~ ifTrue: [ ^ HTML5SubsequentSiblingCombinator new ].
	^ nil
]

{ #category : 'testing' }
HTML5Combinator >> isTransitive [
	"Is what I relate to an element also related to what that one relates to?"

	^ false
]

{ #category : 'private - matching' }
HTML5Combinator >> match: anElement with: aComplexSelector at: anInteger in: aSearch [
	"See HTML5ComplexSelector>>match:at:in:. The number is that of the compound on my left."

	^ self subclassResponsibility
]

{ #category : 'private - has' }
HTML5Combinator >> nodesFrom: anElement do: aBlock [
	"The other way: go over the nodes that can stand on my right when the element stands on my left."

	^ self subclassResponsibility
]

{ #category : 'private - has' }
HTML5Combinator >> originsOf: aCollection in: aSearch [
	"Answer all elements that can stand on my left, when those of the collection stand on my right. What is already in the answer was followed to its end."

	| origins |
	origins := IdentitySet new.
	aCollection do: [ :each |
			| element |
			element := self relativeOf: each in: aSearch.
			[ element isNil or: [ origins includes: element ] ] whileFalse: [
					origins add: element.
					element := self isTransitive ifTrue: [ self relativeOf: element in: aSearch ] ] ].
	^ origins
]

{ #category : 'printing' }
HTML5Combinator >> printFirstOn: aStream [
	"At the start of a relative selector."

	aStream
		nextPut: self class sign;
		space
]

{ #category : 'printing' }
HTML5Combinator >> printOn: aStream [

	aStream
		space;
		nextPut: self class sign;
		space
]

{ #category : 'private - matching' }
HTML5Combinator >> relativeOf: anElement in: aSearch [
	"Answer the nearest element that can stand on my left when this one stands on my right, or nil."

	^ self subclassResponsibility
]
