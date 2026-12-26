"
I am one step of an attempt to find an article. I change the tree of the attempt, which is a copy of the page. My subclasses are, in the order of their work:

- `HTML5ArticlePreparation` makes the copy, without scripts and styles;
- `HTML5ArticleSifter` leaves what cannot be a part of an article;
- `HTML5ArticleChooser` gives points to the elements and takes the best one with its neighbours;
- `HTML5ArticleCleaner` leaves what is in the article and does not belong to it.

An element goes out of the tree with `drop:because:`, so that `HTML5ArticleExplanation` can say why.
"
Class {
	#name : 'HTML5ArticleStep',
	#superclass : 'Object',
	#instVars : [
		'attempt'
	],
	#category : 'HTML5-Article-Steps',
	#package : 'HTML5-Article',
	#tag : 'Steps'
}

{ #category : 'instance creation' }
HTML5ArticleStep class >> in: anAttempt [

	^ self new
		  attempt: anAttempt;
		  yourself
]

{ #category : 'initialization' }
HTML5ArticleStep >> attempt: anAttempt [

	attempt := anAttempt
]

{ #category : 'private' }
HTML5ArticleStep >> drop: anElement because: aString [

	attempt logDrop: anElement because: aString.
	anElement remove
]

{ #category : 'private' }
HTML5ArticleStep >> dropAll: aCollection because: aString [

	aCollection do: [ :each | self drop: each because: aString ]
]
