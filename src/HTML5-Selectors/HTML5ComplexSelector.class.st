"
I am one or more compounds with a combinator between each two, such as `ul > li a`. I match an element that matches my last compound, when there are elements for the others before it.

```smalltalk
(HTML5Selector on: 'ul > li a.new') alternatives first compounds size. ""3""
```

I go from the right to the left. Most elements fail at the last compound, so this is fast. When there is no element for a compound on the left, I say how far the reason reaches, so that no other element is tried in vain. See `match:at:in:`.
"
Class {
	#name : 'HTML5ComplexSelector',
	#superclass : 'HTML5SelectorPart',
	#instVars : [
		'compounds',
		'combinators'
	],
	#category : 'HTML5-Selectors-Syntax',
	#package : 'HTML5-Selectors',
	#tag : 'Syntax'
}

{ #category : 'private' }
HTML5ComplexSelector class >> compounds: anArray combinators: anotherArray [

	^ self new
		  compounds: anArray combinators: anotherArray;
		  yourself
]

{ #category : 'accessing' }
HTML5ComplexSelector >> combinators [

	^ combinators
]

{ #category : 'accessing' }
HTML5ComplexSelector >> compounds [

	^ compounds
]

{ #category : 'initialization' }
HTML5ComplexSelector >> compounds: anArray combinators: anotherArray [
	"A combinator stands between two compounds, so there is one less of them."

	compounds := anArray.
	combinators := anotherArray
]

{ #category : 'private - matching' }
HTML5ComplexSelector >> match: anElement at: anInteger in: aSearch [
	"Can the element stand for this compound, with other elements for those on its left? Answer #matches, or how far the reason why not reaches: #failsHere for this element only, #failsForSiblings also for its siblings, and #failsForAll also for its ancestors. So no search goes twice over the same elements in vain."

	((compounds at: anInteger) matches: anElement in: aSearch) ifFalse: [ ^ #failsHere ].
	anInteger = 1 ifTrue: [ ^ #matches ].
	^ (combinators at: anInteger - 1)
		  match: anElement
		  with: self
		  at: anInteger - 1
		  in: aSearch
]

{ #category : 'private - matching' }
HTML5ComplexSelector >> matches: anElement in: aSearch [
	"From the right: the element must have what the last compound asks, and the other compounds are looked for before it."

	(compounds last matches: anElement in: aSearch) ifFalse: [ ^ false ].
	combinators ifEmpty: [ ^ true ].
	^ (combinators last
		   match: anElement
		   with: self
		   at: combinators size
		   in: aSearch) == #matches
]

{ #category : 'printing' }
HTML5ComplexSelector >> printOn: aStream [

	compounds withIndexDo: [ :each :index |
			index > 1 ifTrue: [ aStream print: (combinators at: index - 1) ].
			aStream print: each ]
]

{ #category : 'private' }
HTML5ComplexSelector >> weight [
	"I do not send sum: here, for the reason that HTML5CompoundSelector has."

	^ compounds sumNumbers: [ :each | each weight ]
]
