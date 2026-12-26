"
I am the words of a title. I say how much of another text is in them, to find the heading that repeats the title of the page.

```smalltalk
| title |
title := HTML5ArticleWords of: 'How to bake bread at home'.
title partOf: 'How to bake bread'. ""1""
title partOf: 'Our shops'. ""0""
```
"
Class {
	#name : 'HTML5ArticleWords',
	#superclass : 'Object',
	#instVars : [
		'words'
	],
	#category : 'HTML5-Article-Steps',
	#package : 'HTML5-Article',
	#tag : 'Steps'
}

{ #category : 'instance creation' }
HTML5ArticleWords class >> of: aString [

	^ self new
		  words: (self wordsOf: aString) asSet;
		  yourself
]

{ #category : 'converting' }
HTML5ArticleWords class >> wordsOf: aString [
	"Answer the runs of letters and digits of ASCII, in lowercase."

	^ (aString asLowercase collect: [ :each |
			   (each asInteger < 128 and: [ each isAlphaNumeric or: [ each == $_ ] ])
				   ifTrue: [ each ]
				   ifFalse: [ Character space ] ]) substrings
]

{ #category : 'testing' }
HTML5ArticleWords >> areRepeatedIn: aString [

	^ (self partOf: aString) > (3 / 4)
]

{ #category : 'private' }
HTML5ArticleWords >> lengthOf: aCollection [
	"Answer how long the words are with a space between two of them."

	| length |
	length := aCollection inject: 0 into: [ :sum :each | sum + each size + 1 ].
	^ length - 1 max: 0
]

{ #category : 'comparing' }
HTML5ArticleWords >> partOf: aString [
	"Answer how much of the string is made of my words, from 0 to 1."

	| others all missing |
	others := self class wordsOf: aString.
	(words isEmpty or: [ others isEmpty ]) ifTrue: [ ^ 0 ].
	all := self lengthOf: others.
	missing := self lengthOf: (others reject: [ :each | words includes: each ]).
	^ all - missing / all
]

{ #category : 'initialization' }
HTML5ArticleWords >> words: aSet [

	words := aSet
]
