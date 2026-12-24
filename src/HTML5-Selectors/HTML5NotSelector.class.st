"
I am `:not()`: an element must match none of the selectors in my argument.

```smalltalk
((HTML5Parser parse: '<p>1<p class=a>2<p id=b>3') querySelector: 'p:not(.a, #b)') text. ""'1'""
```
"
Class {
	#name : 'HTML5NotSelector',
	#superclass : 'HTML5MatchesSelector',
	#category : 'HTML5-Selectors-Pseudo-classes',
	#package : 'HTML5-Selectors',
	#tag : 'Pseudo-classes'
}

{ #category : 'private - matching' }
HTML5NotSelector >> matches: anElement in: aSearch [

	^ (selector matches: anElement in: aSearch) not
]
