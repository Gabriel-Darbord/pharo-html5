"
I am one try to find the article of a page. I take a copy of the body through the steps: `HTML5ArticlePreparation`, `HTML5ArticleSifter`, `HTML5ArticleChooser` and `HTML5ArticleCleaner`.

Three rules can be too hard for a page, and `HTML5ArticleSearch` starts a new attempt without them, one after the other:

- `leavesUnlikelyNames`: elements with names such as `sidebar` or `comment` are left before the search;
- `weighsNames`: names such as `article` or `widget` change the points of an element;
- `cleansByCounts`: a list, a table, a form or a `div` in the article is left when its links, images and inputs are many for its text.

```smalltalk
| page attempt |
page := HTML5Parser parse: '<div class=menu><a href=/>Home</a></div><div><p>The text of the page, long enough to be one.</div>'.
attempt := HTML5ArticleAttempt in: (HTML5ArticleSearch in: page for: HTML5ArticleReader new).
attempt run.
attempt content text. ""'The text of the page, long enough to be one.'""
attempt textLength. ""44""
```
"
Class {
	#name : 'HTML5ArticleAttempt',
	#superclass : 'Object',
	#instVars : [
		'search',
		'leavesUnlikelyNames',
		'weighsNames',
		'cleansByCounts',
		'body',
		'content',
		'direction',
		'log',
		'names'
	],
	#category : 'HTML5-Article-Steps',
	#package : 'HTML5-Article',
	#tag : 'Steps'
}

{ #category : 'instance creation' }
HTML5ArticleAttempt class >> in: aSearch [

	^ self new
		  search: aSearch;
		  yourself
]

{ #category : 'private - steps' }
HTML5ArticleAttempt >> author: aString in: anElement [

	search author: aString in: anElement original
]

{ #category : 'accessing' }
HTML5ArticleAttempt >> body [
	"Answer the tree that the steps work on."

	^ body
]

{ #category : 'accessing' }
HTML5ArticleAttempt >> cleansByCounts [

	^ cleansByCounts
]

{ #category : 'accessing' }
HTML5ArticleAttempt >> cleansByCounts: aBoolean [

	cleansByCounts := aBoolean
]

{ #category : 'accessing' }
HTML5ArticleAttempt >> content [
	"Answer the element that has the article in it."

	^ content
]

{ #category : 'accessing' }
HTML5ArticleAttempt >> direction [
	"Answer the value of the dir attribute that holds for the article, or nil."

	^ direction
]

{ #category : 'private - steps' }
HTML5ArticleAttempt >> directionFrom: aCollection [
	"Take the direction of the first element that says one. The html element is around all of them."

	direction := (aCollection copyWith: search document rootElement)
		             detect: [ :each | (each attributeAt: 'dir') isEmptyOrNil not ]
		             ifFound: [ :each | each attributeAt: 'dir' ]
		             ifNone: [ nil ]
]

{ #category : 'initialization' }
HTML5ArticleAttempt >> initialize [

	super initialize.
	leavesUnlikelyNames := weighsNames := cleansByCounts := true
]

{ #category : 'private - steps' }
HTML5ArticleAttempt >> isAuthorLine: anElement [
	"Answer whether an attempt has found the author in this element."

	^ search isAuthorLine: anElement original
]

{ #category : 'accessing' }
HTML5ArticleAttempt >> leavesUnlikelyNames [

	^ leavesUnlikelyNames
]

{ #category : 'accessing' }
HTML5ArticleAttempt >> leavesUnlikelyNames: aBoolean [

	leavesUnlikelyNames := aBoolean
]

{ #category : 'accessing' }
HTML5ArticleAttempt >> log [

	^ log
]

{ #category : 'accessing' }
HTML5ArticleAttempt >> log: aLog [

	log := aLog
]

{ #category : 'private - log' }
HTML5ArticleAttempt >> logDrop: anElement because: aString [

	log ifNotNil: [ log drop: anElement because: aString ]
]

{ #category : 'private - log' }
HTML5ArticleAttempt >> logScoresOf: aCollection [

	log ifNotNil: [ log scoresOf: aCollection ]
]

{ #category : 'private - log' }
HTML5ArticleAttempt >> logTake: anElement because: aString [

	log ifNotNil: [ log take: anElement because: aString ]
]

{ #category : 'accessing' }
HTML5ArticleAttempt >> names [

	^ names
]

{ #category : 'accessing' }
HTML5ArticleAttempt >> names: anObject [

	names := anObject
]

{ #category : 'private - steps' }
HTML5ArticleAttempt >> needsAuthor [

	^ search needsAuthor
]

{ #category : 'running' }
HTML5ArticleAttempt >> prepare [

	body := (HTML5ArticlePreparation in: self) copyOfBodyOf: search document.
	(body elementsNamedAnyOf: #( object embed iframe )) do: [ :each | (search allowsVideo: each) ifTrue: [ each beVideo ] ]
]

{ #category : 'running' }
HTML5ArticleAttempt >> run [

	| sifter chooser |
	self prepare.
	sifter := HTML5ArticleSifter in: self.
	sifter sift: body.
	chooser := HTML5ArticleChooser in: self.
	content := chooser chooseIn: body scored: sifter scored.
	(HTML5ArticleCleaner in: self) clean: content.
	(chooser isWholeBody and: [ chooser top parent == content ]) ifTrue: [ content := chooser top ]
]

{ #category : 'initialization' }
HTML5ArticleAttempt >> search: aSearch [

	search := aSearch.
	names := search names
]

{ #category : 'accessing' }
HTML5ArticleAttempt >> textLength [
	"Answer how long the article is, without white space that shows nothing."

	^ content measure textLength
]

{ #category : 'private - steps' }
HTML5ArticleAttempt >> title [

	^ search title
]

{ #category : 'private - steps' }
HTML5ArticleAttempt >> titleWords [

	^ search titleWords
]

{ #category : 'accessing' }
HTML5ArticleAttempt >> weighsNames [

	^ weighsNames
]

{ #category : 'accessing' }
HTML5ArticleAttempt >> weighsNames: aBoolean [

	weighsNames := aBoolean
]

{ #category : 'private - steps' }
HTML5ArticleAttempt >> weightOf: anElement [

	^ weighsNames
		  ifTrue: [ names weightOf: anElement ]
		  ifFalse: [ 0 ]
]
