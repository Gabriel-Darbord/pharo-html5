"
I look for the article of one page. I make an attempt with all the rules. When it finds less text than the reader asks for, I make another one with one rule less, see `HTML5ArticleAttempt`. When all four find too little, the longest text is the answer, and there is no article when even that one is empty.

```smalltalk
| page search |
page := HTML5Parser parse: '<title>News</title><div class=comment>All of the text of this page is in an element with a wrong name.</div>'.
search := HTML5ArticleSearch in: page for: HTML5ArticleReader new.
search bestAttempt content text. ""'All of the text of this page is in an element with a wrong name.'""
```

I keep what the attempts share: the names I have judged, the title of the page, and the author, with the line of the page that names them. Each attempt leaves that line out.
"
Class {
	#name : 'HTML5ArticleSearch',
	#superclass : 'Object',
	#instVars : [
		'document',
		'reader',
		'names',
		'facts',
		'titleWords',
		'author',
		'isExplaining',
		'best',
		'authorLine'
	],
	#category : 'HTML5-Article-Steps',
	#package : 'HTML5-Article',
	#tag : 'Steps'
}

{ #category : 'instance creation' }
HTML5ArticleSearch class >> in: aDocument for: aReader [

	^ self new
		  document: aDocument reader: aReader;
		  yourself
]

{ #category : 'testing' }
HTML5ArticleSearch >> allowsVideo: anElement [

	^ reader allowsVideo: anElement
]

{ #category : 'accessing' }
HTML5ArticleSearch >> author [
	"Answer the name of the author, or nil."

	^ self facts author ifNil: [ author ifNil: [ self facts authorWithoutVocabulary ] ]
]

{ #category : 'private' }
HTML5ArticleSearch >> author: aString in: anElement [
	"The element of the page is the line that names the author."

	author := aString.
	authorLine := anElement
]

{ #category : 'initialization' }
HTML5ArticleSearch >> beExplaining [
	"Each attempt gets a log."

	isExplaining := true
]

{ #category : 'searching' }
HTML5ArticleSearch >> bestAttempt [
	"Answer the first attempt that finds enough text, or else the one with the longest text."

	^ best ifNil: [ best := self findBestAttempt ]
]

{ #category : 'accessing' }
HTML5ArticleSearch >> document [

	^ document
]

{ #category : 'initialization' }
HTML5ArticleSearch >> document: aDocument reader: aReader [

	document := aDocument.
	reader := aReader.
	names := HTML5ArticleNames new.
	isExplaining := false
]

{ #category : 'accessing' }
HTML5ArticleSearch >> facts [
	"Answer what the page says about itself."

	^ facts ifNil: [ facts := HTML5ArticleFacts of: document ]
]

{ #category : 'private' }
HTML5ArticleSearch >> findBestAttempt [

	| longest |
	1 to: 4 do: [ :number |
			| attempt |
			attempt := self newAttempt: number.
			attempt run.
			attempt textLength >= reader leastLength ifTrue: [ ^ attempt ].
			(longest isNil or: [ attempt textLength > longest textLength ]) ifTrue: [ longest := attempt ] ].
	^ longest
]

{ #category : 'testing' }
HTML5ArticleSearch >> hasArticle [

	^ document body isNotNil and: [ self bestAttempt textLength > 0 ]
]

{ #category : 'testing' }
HTML5ArticleSearch >> isAuthorLine: anElement [

	^ authorLine isNotNil and: [ authorLine == anElement ]
]

{ #category : 'accessing' }
HTML5ArticleSearch >> names [

	^ names
]

{ #category : 'testing' }
HTML5ArticleSearch >> needsAuthor [
	"Answer whether nothing has said yet who wrote the article."

	^ author isNil and: [ self facts author isNil ]
]

{ #category : 'private' }
HTML5ArticleSearch >> newAttempt: aNumber [
	"The first attempt has all the rules, and each one after it has one less."

	^ (HTML5ArticleAttempt in: self)
		  leavesUnlikelyNames: aNumber < 2;
		  weighsNames: aNumber < 3;
		  cleansByCounts: aNumber < 4;
		  log: (isExplaining ifTrue: [ HTML5ArticleLog new ]);
		  yourself
]

{ #category : 'accessing' }
HTML5ArticleSearch >> title [

	^ self facts title
]

{ #category : 'accessing' }
HTML5ArticleSearch >> titleWords [

	^ titleWords ifNil: [ titleWords := HTML5ArticleWords of: self title ]
]
