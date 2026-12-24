"
I am `:is()` or `:where()`: an element must match one of the selectors in my argument. The difference is only in the specificity, which is 0 for `:where()`.

```smalltalk
(HTML5Selector on: ':is(h1, #top) a') specificity. ""#(1 0 1)""
(HTML5Selector on: ':where(h1, #top) a') specificity. ""#(0 0 1)""
```
"
Class {
	#name : 'HTML5MatchesSelector',
	#superclass : 'HTML5PseudoClassSelector',
	#instVars : [
		'selector'
	],
	#category : 'HTML5-Selectors-Pseudo-classes',
	#package : 'HTML5-Selectors',
	#tag : 'Pseudo-classes'
}

{ #category : 'private' }
HTML5MatchesSelector class >> named: aString selector: anHTML5Selector [

	^ (self named: aString)
		  selector: anHTML5Selector;
		  yourself
]

{ #category : 'private - matching' }
HTML5MatchesSelector >> matches: anElement in: aSearch [

	^ selector matches: anElement in: aSearch
]

{ #category : 'printing' }
HTML5MatchesSelector >> printArgumentOn: aStream [

	aStream print: selector
]

{ #category : 'initialization' }
HTML5MatchesSelector >> selector: anHTML5Selector [

	selector := anHTML5Selector
]

{ #category : 'private' }
HTML5MatchesSelector >> weight [

	^ name = 'where'
		  ifTrue: [ 0 ]
		  ifFalse: [ selector weight ]
]
