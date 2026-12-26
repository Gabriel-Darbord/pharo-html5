"
I say whether an element hides itself. I read its attributes only. A page can also hide an element with a style sheet or a script, and I do not see that.

```smalltalk
| body |
body := (HTML5Parser parse: '<p hidden>1<p style=""color:red; display: none"">2<p>3') body.
body childElements collect: [ :each | HTML5ArticleVisibility new isHidden: each ]. ""#(true true false)""
```
"
Class {
	#name : 'HTML5ArticleVisibility',
	#superclass : 'Object',
	#category : 'HTML5-Article-Steps',
	#package : 'HTML5-Article',
	#tag : 'Steps'
}

{ #category : 'testing' }
HTML5ArticleVisibility >> isHidden: anElement [

	| style |
	(anElement includesAttribute: 'hidden') ifTrue: [ ^ true ].
	(self isHiddenFromSpeech: anElement) ifTrue: [ ^ true ].
	style := (anElement attributeAt: 'style') ifNil: [ ^ false ].
	^ (self valueOf: 'display' in: style) = 'none' or: [ (self valueOf: 'visibility' in: style) = 'hidden' ]
]

{ #category : 'private' }
HTML5ArticleVisibility >> isHiddenFromSpeech: anElement [
	"What a screen reader leaves out is mostly not text. But the formulas of Wikipedia have such an image for everybody else."

	(anElement attributeAt: 'aria-hidden') = 'true' ifFalse: [ ^ false ].
	^ (((anElement attributeAt: 'class') ifNil: [ '' ]) includesSubstring: 'fallback-image') not
]

{ #category : 'private' }
HTML5ArticleVisibility >> valueOf: aName in: aString [
	"Answer the last value that a style attribute gives to the name, or nil."

	| value |
	(aString includesSubstring: aName caseSensitive: false) ifFalse: [ ^ nil ].
	(aString splitOn: $;) do: [ :each |
			| colon |
			colon := each indexOf: $:.
			(colon > 0 and: [ (each first: colon - 1) trimBoth sameAs: aName ]) ifTrue: [ value := each allButFirst: colon ] ].
	^ value ifNotNil: [ (value copyUpTo: $!) trimBoth asLowercase ]
]
