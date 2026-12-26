"
I say why the large parts of a page are in the article or not. A part is large when it has 100 characters of text or more. `HTML5ArticleReader>>explain:` makes me.

```smalltalk
| page explanation |
page := HTML5Parser parse: '<div class=sidebar>', (String new: 200 withAll: $m), '</div>
<article><p>', (String new: 600 withAll: $a), '</article>'.
explanation := HTML5ArticleReader new explain: page.
explanation kept collect: [ :each | each element name ]. ""#(#article)""
explanation left collect: [ :each | each reason ]. ""#('Its class or its id is that of something beside an article.')""
explanation rules. ""'All the rules were used.'""
```

`body` is the part for all of the page, with the others in it. The inspector shows it on each document.
"
Class {
	#name : 'HTML5ArticleExplanation',
	#superclass : 'Object',
	#instVars : [
		'article',
		'attempt',
		'log',
		'body',
		'ways',
		'starts'
	],
	#category : 'HTML5-Article-Explanation',
	#package : 'HTML5-Article',
	#tag : 'Explanation'
}

{ #category : 'accessing' }
HTML5ArticleExplanation class >> leastLength [
	"Answer how many characters a part has at least."

	^ 100
]

{ #category : 'instance creation' }
HTML5ArticleExplanation class >> of: anArticle from: aSearch [

	^ self new
		  article: anArticle search: aSearch;
		  yourself
]

{ #category : 'accessing' }
HTML5ArticleExplanation >> article [
	"Answer the article, or nil when the page has none."

	^ article
]

{ #category : 'initialization' }
HTML5ArticleExplanation >> article: anArticle search: aSearch [

	| copy |
	article := anArticle.
	aSearch document body ifNil: [ ^ self ].
	attempt := aSearch bestAttempt.
	log := attempt log.
	copy := HTML5ArticlePreparation new readableCopyOf: aSearch document body.
	self findStartsIn: copy.
	article ifNotNil: [ ^ self explain: copy ].
	body := self partOf: copy.
	body be: #left because: 'Nothing in it is an article.'
]

{ #category : 'accessing' }
HTML5ArticleExplanation >> body [
	"Answer the part for all of the page, or nil when the page has no body."

	^ body
]

{ #category : 'private' }
HTML5ArticleExplanation >> explain: aCopy [
	"The copy has the text for a reader and nothing else, and its elements know those of the page."

	| waiting |
	self findWaysIn: aCopy.
	body := self partOf: aCopy.
	waiting := OrderedCollection new.
	self
		judge: body
		for: aCopy
		isInKept: false
		waiting: waiting.
	[ waiting isEmpty ] whileFalse: [
			| element part |
			waiting removeLast in: [ :pair |
					element := pair key.
					part := self partOf: element.
					pair value parts addLast: part.
					self
						judge: part
						for: element
						isInKept: pair value isKept
						waiting: waiting ] ]
]

{ #category : 'private' }
HTML5ArticleExplanation >> findStartsIn: aCopy [
	"Give each element the first words of its text. From the last node to the first, all that is in an element is known before the element itself, so each text is read once."

	| nodes |
	starts := IdentityDictionary new.
	nodes := OrderedCollection new.
	aCopy descendantsDo: [ :each | nodes addLast: each ].
	nodes reverseDo: [ :each |
			| line |
			line := each isText
				        ifTrue: [ HTML5ArticleText oneLine: each data ]
				        ifFalse: [ self startOf: each ].
			line isEmpty ifFalse: [ starts at: each parent put: (self start: line before: (self startOf: each parent)) ] ]
]

{ #category : 'private' }
HTML5ArticleExplanation >> findWaysIn: aCopy [
	"An element is on the way when something in it was kept, or something large in it was left."

	ways := IdentitySet new.
	aCopy elementsDo: [ :each |
			((log reasonToTake: each original) isNotNil or: [ (self isLarge: each) and: [ (log reasonToDrop: each original) isNotNil ] ])
				ifTrue: [
						| node |
						node := each parent.
						[ node isNil or: [ ways includes: node ] ] whileFalse: [
								ways add: node.
								node := node parent ] ] ]
]

{ #category : 'private' }
HTML5ArticleExplanation >> isLarge: anElement [

	^ anElement measure textLength >= self class leastLength
]

{ #category : 'private' }
HTML5ArticleExplanation >> judge: aPart for: anElement isInKept: aBoolean waiting: anOrderedCollection [
	"Say what became of the element, and let those in it wait that need an answer of their own."

	| isOnWay |
	(log reasonToDrop: anElement original) ifNotNil: [ :reason | ^ aPart be: #left because: reason ].
	isOnWay := ways includes: anElement.
	(log reasonToTake: anElement original)
		ifNil: [
				aBoolean ifTrue: [ aPart be: #kept because: nil ].
				(aBoolean or: [ isOnWay ]) ifFalse: [ ^ aPart be: #left because: 'It is not beside the best element.' ] ]
		ifNotNil: [ :reason | aPart be: #kept because: reason ].
	isOnWay ifFalse: [ ^ self ].
	anElement childElements reverseDo: [ :each |
		(self needsAnswer: each in: aPart) ifTrue: [ anOrderedCollection addLast: each -> aPart ] ]
]

{ #category : 'accessing' }
HTML5ArticleExplanation >> kept [
	"Answer the parts that are in the article. One that is in another one is not named."

	^ self parts select: [ :each | each isKept and: [ each reason isNotNil ] ]
]

{ #category : 'accessing' }
HTML5ArticleExplanation >> left [
	"Answer the parts that are not in the article."

	^ self parts select: [ :each | each isLeft ]
]

{ #category : 'private' }
HTML5ArticleExplanation >> needsAnswer: anElement in: aPart [

	(ways includes: anElement) ifTrue: [ ^ true ].
	(log reasonToTake: anElement original) ifNotNil: [ ^ true ].
	^ (self isLarge: anElement) and: [ aPart isKept not or: [ (log reasonToDrop: anElement original) isNotNil ] ]
]

{ #category : 'private' }
HTML5ArticleExplanation >> partOf: anElement [

	^ HTML5ArticlePart new
		  element: anElement points: (log scoreOf: anElement original) start: (self startOf: anElement);
		  yourself
]

{ #category : 'accessing' }
HTML5ArticleExplanation >> parts [
	"Answer all the parts in the order of the page, in an array."

	^ Array streamContents: [ :stream | body ifNotNil: [ body allPartsDo: [ :each | stream nextPut: each ] ] ]
]

{ #category : 'printing' }
HTML5ArticleExplanation >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: self kept size;
		nextPutAll: ' kept, ';
		print: self left size;
		nextPutAll: ' left)'
]

{ #category : 'accessing' }
HTML5ArticleExplanation >> rules [
	"Answer which rules the attempt did without, after others had found too little."

	attempt ifNil: [ ^ 'The page has no body.' ].
	attempt leavesUnlikelyNames ifTrue: [ ^ 'All the rules were used.' ].
	attempt weighsNames ifTrue: [ ^ 'Too little was found, so names did not exclude an element.' ].
	attempt cleansByCounts ifTrue: [ ^ 'Too little was found, so names did not count at all.' ].
	^ 'Too little was found, so names did not count, and nothing was left out for its links or its little text.'
]

{ #category : 'private' }
HTML5ArticleExplanation >> start: aString before: another [
	"Answer no more than a part shows, and one character to say that there is more."

	| line |
	line := (aString size > HTML5ArticlePart longestStart or: [ another isEmpty ])
		        ifTrue: [ aString ]
		        ifFalse: [ aString , ' ' , another ].
	^ line first: (line size min: HTML5ArticlePart longestStart + 1)
]

{ #category : 'private' }
HTML5ArticleExplanation >> startOf: anElement [

	^ starts at: anElement ifAbsent: [ '' ]
]
