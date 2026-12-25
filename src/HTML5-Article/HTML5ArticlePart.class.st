"
I am a large part of a page, with what became of it: kept, left, or opened when something in me was kept and something was not. My `parts` are the large elements in me that need an answer of their own. A part that was kept can have parts in it that were left.

```smalltalk
| page part |
page := HTML5Parser parse: '<ul class=menu><li>', (String new: 200 withAll: $m), '</ul>
<article><p>', (String new: 600 withAll: $a), '</article>'.
part := (HTML5ArticleReader new explain: page) left first.
part element name. ""#ul""
part reason. ""'Its class or its id is that of something beside an article.'""
part length. ""200""
```
"
Class {
	#name : 'HTML5ArticlePart',
	#superclass : 'Object',
	#instVars : [
		'element',
		'length',
		'points',
		'state',
		'reason',
		'parts',
		'start'
	],
	#category : 'HTML5-Article-Explanation',
	#package : 'HTML5-Article',
	#tag : 'Explanation'
}

{ #category : 'enumerating' }
HTML5ArticlePart >> allPartsDo: aBlock [
	"Visit me and all the parts in me, in the order of the page."

	| waiting |
	waiting := OrderedCollection with: self.
	[ waiting isEmpty ] whileFalse: [
			waiting removeLast in: [ :part |
					aBlock value: part.
					part parts reverseDo: [ :each | waiting addLast: each ] ] ]
]

{ #category : 'initialization' }
HTML5ArticlePart >> be: aSymbol because: aString [

	state := aSymbol.
	reason := aString
]

{ #category : 'accessing' }
HTML5ArticlePart >> element [
	"Answer the element of the page."

	^ element
]

{ #category : 'initialization' }
HTML5ArticlePart >> element: anElement points: aNumber [
	"The element is a copy of the one of the page, without what is not for a reader."

	element := anElement original.
	length := anElement measure textLength.
	points := aNumber.
	start := self startOf: anElement
]

{ #category : 'initialization' }
HTML5ArticlePart >> initialize [

	super initialize.
	parts := OrderedCollection new.
	state := #opened
]

{ #category : 'testing' }
HTML5ArticlePart >> isKept [

	^ state == #kept
]

{ #category : 'testing' }
HTML5ArticlePart >> isLeft [

	^ state == #left
]

{ #category : 'accessing' }
HTML5ArticlePart >> length [
	"Answer how many characters of text are in the part."

	^ length
]

{ #category : 'accessing' }
HTML5ArticlePart >> parts [

	^ parts
]

{ #category : 'accessing' }
HTML5ArticlePart >> points [
	"Answer the points of the element as a candidate for the article, or nil when it was none."

	^ points
]

{ #category : 'printing' }
HTML5ArticlePart >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: state;
		space;
		print: element;
		nextPut: $)
]

{ #category : 'accessing' }
HTML5ArticlePart >> reason [
	"Answer why the part was kept or left, or nil when it is a part of something that was kept, or was opened."

	^ reason
]

{ #category : 'accessing' }
HTML5ArticlePart >> start [
	"Answer the first words of the part, on one line."

	^ start
]

{ #category : 'private' }
HTML5ArticlePart >> startOf: anElement [
	"Read no more than is needed, because the parts around this one read the same text."

	| node line |
	node := anElement.
	line := ''.
	[ node isNil or: [ line size > 80 ] ] whileFalse: [
			node isText ifTrue: [ line := HTML5ArticleText oneLine: line , ' ' , (node data first: (node data size min: 1000)) ].
			node := node nextNodeInside: anElement ].
	^ line size > 80
		  ifTrue: [ (line first: 77) trimRight , '...' ]
		  ifFalse: [ line ]
]

{ #category : 'accessing' }
HTML5ArticlePart >> state [
	"Answer #kept, #left or #opened."

	^ state
]
