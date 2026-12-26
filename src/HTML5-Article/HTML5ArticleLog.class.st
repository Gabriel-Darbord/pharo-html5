"
I remember what an attempt did with the elements of the page and why. `HTML5ArticleExplanation` reads me. A reader that only wants the article has no log.
"
Class {
	#name : 'HTML5ArticleLog',
	#superclass : 'Object',
	#instVars : [
		'dropped',
		'taken',
		'scores'
	],
	#category : 'HTML5-Article-Explanation',
	#package : 'HTML5-Article',
	#tag : 'Explanation'
}

{ #category : 'adding' }
HTML5ArticleLog >> drop: anElement because: aString [
	"For an element that a step made, the reason is that of the elements of the page in it."

	anElement original ifNotNil: [ :original | ^ dropped at: original put: aString ].
	anElement childrenDo: [ :each |
		each isElement ifTrue: [ each original ifNotNil: [ :original | dropped at: original put: aString ] ] ]
]

{ #category : 'initialization' }
HTML5ArticleLog >> initialize [

	super initialize.
	dropped := IdentityDictionary new.
	taken := IdentityDictionary new.
	scores := IdentityDictionary new
]

{ #category : 'accessing' }
HTML5ArticleLog >> reasonToDrop: anElement [

	^ dropped at: anElement ifAbsent: [ nil ]
]

{ #category : 'accessing' }
HTML5ArticleLog >> reasonToTake: anElement [

	^ taken at: anElement ifAbsent: [ nil ]
]

{ #category : 'accessing' }
HTML5ArticleLog >> scoreOf: anElement [

	^ scores at: anElement ifAbsent: [ nil ]
]

{ #category : 'adding' }
HTML5ArticleLog >> scoresOf: aCollection [

	aCollection do: [ :each | each original ifNotNil: [ :original | scores at: original put: each score ] ]
]

{ #category : 'adding' }
HTML5ArticleLog >> take: anElement because: aString [

	anElement original ifNotNil: [ :original | taken at: original put: aString ]
]
