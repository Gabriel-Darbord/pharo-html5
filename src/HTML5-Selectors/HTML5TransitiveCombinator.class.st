"
I am a combinator that relates an element to all those on a way: all its ancestors, or all siblings before it. The two others relate it to one.

```smalltalk
(HTML5Selector on: 'ul a') printString. ""'ul a'""
(HTML5Selector on: 'h1~p') printString. ""'h1 ~ p'""
```

A search must not walk the same way for each element, because the time would grow with the square of the page. So after some steps without a result I keep the answer for each element of the way in the memory of the search.
"
Class {
	#name : 'HTML5TransitiveCombinator',
	#superclass : 'HTML5Combinator',
	#category : 'HTML5-Selectors-Combinators',
	#package : 'HTML5-Selectors',
	#tag : 'Combinators'
}

{ #category : 'private - matching' }
HTML5TransitiveCombinator >> failureAtEnd [
	"The result when no relative is left."

	^ self subclassResponsibility
]

{ #category : 'private - matching' }
HTML5TransitiveCombinator >> isFinal: aSymbol [
	"Does the result for one relative decide for those after it?"

	^ self subclassResponsibility
]

{ #category : 'testing' }
HTML5TransitiveCombinator >> isTransitive [

	^ true
]

{ #category : 'private - matching' }
HTML5TransitiveCombinator >> match: anElement with: aComplexSelector at: anInteger in: aSearch [

	^ self
		  walkFrom: anElement
		  with: aComplexSelector
		  at: anInteger
		  in: aSearch
]

{ #category : 'private - matching' }
HTML5TransitiveCombinator >> rememberFrom: anElement with: aComplexSelector at: anInteger in: aSearch [
	"All elements of a walk share its result, so no later search goes over them again."

	| memo first last result |
	memo := aSearch memoAt: self ifAbsentPut: [ IdentityDictionary new ].
	first := last := self relativeOf: anElement in: aSearch.
	[
		last
			ifNil: [ result := self failureAtEnd ]
			ifNotNil: [ result := memo at: last ifAbsent: [ aComplexSelector match: last at: anInteger in: aSearch ] ].
		self isFinal: result ] whileFalse: [ last := self relativeOf: last in: aSearch ].
	[ first == last ] whileFalse: [
			memo at: first put: result.
			first := self relativeOf: first in: aSearch ].
	last ifNotNil: [ memo at: last put: result ].
	^ result
]

{ #category : 'private - matching' }
HTML5TransitiveCombinator >> walkFrom: anElement with: aComplexSelector at: anInteger in: aSearch [
	"Try one relative after the other. When this gets long, go on with the memory of the search."

	| element result |
	aSearch remembersWalks ifTrue: [
			^ self
				  rememberFrom: anElement
				  with: aComplexSelector
				  at: anInteger
				  in: aSearch ].
	element := anElement.
	1 to: 32 do: [ :step |
			element := self relativeOf: element in: aSearch.
			result := element ifNil: [ self failureAtEnd ] ifNotNil: [ aComplexSelector match: element at: anInteger in: aSearch ].
			(self isFinal: result) ifTrue: [
					aSearch walked: step.
					^ result ] ].
	aSearch walked: 32.
	^ self
		  rememberFrom: element
		  with: aComplexSelector
		  at: anInteger
		  in: aSearch
]
