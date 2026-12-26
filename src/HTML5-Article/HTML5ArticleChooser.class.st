"
I give points to the elements of the body and take the best one, with the neighbours that belong to it.

1. Each paragraph with at least 25 characters gives points to the five elements around it: one for being there, one for each part between commas, and one for each hundred characters, up to three. The parent gets all of them, its parent half, and those around them less and less.
2. An element starts with the points of its name, such as 5 for a `div` and -3 for a list, and with those that `HTML5ArticleNames` gives to its class and id.
3. The points are lowered by the part of the text that is in links.
4. The best element can be too small. An element around it takes its place when three others of the best five are in that one too, when its points are higher, or when it has nothing else in it.
5. A neighbour comes too when it has a fifth of the points of the best one, when it is a paragraph that reads like text, or when its name says that it has the footnotes.
6. A row or a cell of a table with heads stands for the whole table, because that is a table of data. Of a table without heads, which is there for the layout, only the best part is taken.

When nothing has points, or the body has the most, all that is in the body is taken.

```smalltalk
| text page body chooser |
text := '<p>A line of the text, with a comma and some more words.</p>'.
page := HTML5Parser parse: '<ul><li>Menu</ul><div>' , text , text , '</div>'.
body := HTML5ArticleElement copyOf: page body.
chooser := HTML5ArticleChooser in: (HTML5ArticleAttempt in: (HTML5ArticleSearch in: page for: HTML5ArticleReader new)).
(chooser chooseIn: body scored: (body elementsNamed: 'p')) html = ('<div><div>' , text , text , '</div></div>'). ""true""
chooser top score. ""11.0""
```
"
Class {
	#name : 'HTML5ArticleChooser',
	#superclass : 'HTML5ArticleStep',
	#instVars : [
		'body',
		'candidates',
		'best',
		'top',
		'isWholeBody',
		'content'
	],
	#category : 'HTML5-Article-Steps',
	#package : 'HTML5-Article',
	#tag : 'Steps'
}

{ #category : 'private - gathering' }
HTML5ArticleChooser >> bonusOf: anElement [
	"The parts of an article often have the same class."

	^ (top classAttribute isNotEmpty and: [ anElement classAttribute = top classAttribute ])
		  ifTrue: [ top score * 0.2 ]
		  ifFalse: [ 0 ]
]

{ #category : 'running' }
HTML5ArticleChooser >> chooseIn: anElement scored: aCollection [
	"Answer a new element that has the article in it. What it has left the body."

	body := anElement.
	aCollection do: [ :each | self givePointsOf: each ].
	candidates do: [ :each |
			each score: each score * (1 - each linkDensity).
			self rank: each ].
	attempt logScoresOf: candidates.
	self chooseTop.
	self noteDirection.
	self gather.
	^ content
]

{ #category : 'private - choosing' }
HTML5ArticleChooser >> chooseTop [

	isWholeBody := best isEmpty or: [ best first == body ].
	isWholeBody ifTrue: [ ^ self takeWholeBody ].
	top := best first.
	self widenToOthers.
	top score ifNil: [ self startScoreOf: top ].
	self widenToBetter.
	self widenToTable.
	self widenToSame.
	top score ifNil: [ self startScoreOf: top ]
]

{ #category : 'private - gathering' }
HTML5ArticleChooser >> gather [

	content := HTML5ArticleElement named: 'div'.
	top parent childElements do: [ :each |
			(self reasonToTake: each)
				ifNil: [ attempt logDrop: each because: 'It is beside the best element, but has few points and does not read like text.' ]
				ifNotNil: [ :reason | self take: each because: reason ] ]
]

{ #category : 'private - points' }
HTML5ArticleChooser >> givePointsOf: anElement [

	| points node level measure |
	measure := anElement measure.
	measure textLength < 25 ifTrue: [ ^ self ].
	points := 2 + measure commas + (measure textLength // 100 min: 3).
	node := anElement parent.
	level := 0.
	[ node isNil or: [ level = 5 ] ] whileFalse: [
			node score ifNil: [
					self startScoreOf: node.
					candidates addLast: node ].
			node score: node score + (points / (self shareAt: level)) asFloat.
			node := node parent.
			level := level + 1 ]
]

{ #category : 'private - gathering' }
HTML5ArticleChooser >> hasSentence: aString [

	^ aString last == $. or: [ aString includesSubstring: '. ' ]
]

{ #category : 'initialization' }
HTML5ArticleChooser >> initialize [

	super initialize.
	candidates := OrderedCollection new.
	best := OrderedCollection new.
	isWholeBody := false
]

{ #category : 'private - gathering' }
HTML5ArticleChooser >> isParagraphOfText: anElement [
	"A short paragraph needs the end of a sentence."

	| length |
	(anElement isHTMLNamed: #p) ifFalse: [ ^ false ].
	length := anElement measure textLength.
	length > 80 ifTrue: [ ^ anElement linkDensity < (1 / 4) ].
	^ (length between: 1 and: 79) and: [ anElement linkDensity = 0 and: [ self hasSentence: anElement lineOfText ] ]
]

{ #category : 'private - gathering' }
HTML5ArticleChooser >> isTableWithHeads: anElement [
	"The article of some pages is a table of data. A table for the layout of a page has no heads, but one inside it can have them."

	^ (anElement isHTMLNamed: #table) and: [ anElement measure tableHeads > 0 and: [ anElement measure tables = 0 ] ]
]

{ #category : 'testing' }
HTML5ArticleChooser >> isWholeBody [
	"Answer whether the best element is a new one with all that was in the body."

	^ isWholeBody
]

{ #category : 'private - gathering' }
HTML5ArticleChooser >> noteDirection [
	"The direction of the text is that of the nearest element that has one."

	attempt directionFrom: {
			top parent.
			top } , top parent ancestors
]

{ #category : 'private - points' }
HTML5ArticleChooser >> rank: anElement [
	"Keep the best five. Of two with the same points, the first one is the better."

	| index |
	index := best findFirst: [ :each | anElement score > each score ].
	index = 0
		ifTrue: [ best size < 5 ifTrue: [ best addLast: anElement ] ]
		ifFalse: [
				best add: anElement beforeIndex: index.
				best size > 5 ifTrue: [ best removeLast ] ]
]

{ #category : 'private - gathering' }
HTML5ArticleChooser >> reasonToTake: anElement [
	"Answer nil for a neighbour that does not belong to the article."

	| score |
	anElement == top ifTrue: [ ^ 'It has the most points.' ].
	score := anElement score ifNotNil: [ :points | points + (self bonusOf: anElement) ].
	(score isNotNil and: [ score >= (top score * 0.2 max: 10) ]) ifTrue: [ ^ 'It is beside the best element and has enough points.' ].
	(self isParagraphOfText: anElement) ifTrue: [ ^ 'It is beside the best element and reads like text.' ].
	(attempt names isAboutFootnotes: anElement) ifTrue: [ ^ 'It has the footnotes.' ].
	^ nil
]

{ #category : 'private - points' }
HTML5ArticleChooser >> shareAt: aLevel [
	"Answer by how much the points are divided for an element so far from the paragraph."

	aLevel = 0 ifTrue: [ ^ 1 ].
	aLevel = 1 ifTrue: [ ^ 2 ].
	^ aLevel * 3
]

{ #category : 'private - points' }
HTML5ArticleChooser >> startScoreOf: anElement [

	anElement score: (anElement kind baseScore + (attempt weightOf: anElement)) asFloat
]

{ #category : 'private - gathering' }
HTML5ArticleChooser >> take: anElement because: aString [

	attempt logTake: anElement because: aString.
	(anElement kind staysInArticle or: [ self isTableWithHeads: anElement ]) ifFalse: [ anElement rename: 'div' ].
	content moveNode: anElement before: nil
]

{ #category : 'private - choosing' }
HTML5ArticleChooser >> takeWholeBody [

	attempt logTake: body because: 'No part of it has more points than all of it.'.
	top := HTML5ArticleElement named: 'div'.
	body moveChildrenTo: top.
	body link: top before: nil.
	self startScoreOf: top
]

{ #category : 'accessing' }
HTML5ArticleChooser >> top [
	"Answer the best element."

	^ top
]

{ #category : 'private - choosing' }
HTML5ArticleChooser >> widenToBetter [
	"The elements around a paragraph share its points. When they rise on the way up, there is more text beside the top element."

	| node last least |
	node := top parent.
	last := top score.
	least := last / 3.
	[ node == body ] whileFalse: [
			node score ifNotNil: [ :score |
					score < least ifTrue: [ ^ self ].
					score > last ifTrue: [ ^ top := node ].
					last := score ].
			node := node parent ]
]

{ #category : 'private - choosing' }
HTML5ArticleChooser >> widenToOthers [
	"Take the first element around the top one that has three others with almost the same points in it."

	| others node |
	top score > 0 ifFalse: [ ^ self ].
	others := best allButFirst
		          select: [ :each | each score / top score >= 0.75 ]
		          thenCollect: [ :each | each ancestors asIdentitySet ].
	others size < 3 ifTrue: [ ^ self ].
	node := top parent.
	[ node == body ] whileFalse: [
			(others count: [ :each | each includes: node ]) >= 3 ifTrue: [ ^ top := node ].
			node := node parent ]
]

{ #category : 'private - choosing' }
HTML5ArticleChooser >> widenToSame [
	"An element with nothing but the top one in it can have neighbours that belong to the article."

	[ top parent ~~ body and: [ top parent onlyChildElement isNotNil ] ] whileTrue: [ top := top parent ]
]

{ #category : 'private - choosing' }
HTML5ArticleChooser >> widenToTable [
	"A row alone says little when the table is one of data."

	| node |
	node := top.
	[ #( td tr tbody ) anySatisfy: [ :each | node isHTMLNamed: each ] ] whileTrue: [ node := node parent ].
	(self isTableWithHeads: node) ifTrue: [ top := node ]
]
