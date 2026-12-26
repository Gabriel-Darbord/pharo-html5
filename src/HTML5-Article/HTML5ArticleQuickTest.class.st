"
I say whether a page probably has an article, without looking for it. I go through the page once and stop as soon as there is enough text.

Each `p`, `pre` and `article`, and each `div` with a `br` in it, gives points when it has at least 140 characters: the square root of how many more it has. The page has an article when the sum is more than 20. One paragraph of 541 characters is enough, and so are four of 170. Hidden elements, elements with unlikely names and paragraphs in lists do not count.

```smalltalk
| line |
line := '<p>' , (String new: 170 withAll: $a).
HTML5ArticleQuickTest new passes: (HTML5Parser parse: line , line , line , line). ""true""
HTML5ArticleQuickTest new passes: (HTML5Parser parse: line , line). ""false""
```

The answer can be wrong. `HTML5ArticleReader>>read:` takes much longer and is the one to trust.
"
Class {
	#name : 'HTML5ArticleQuickTest',
	#superclass : 'Object',
	#instVars : [
		'names',
		'position',
		'lastWord',
		'itemDepth',
		'open',
		'waiting',
		'score',
		'visibility'
	],
	#category : 'HTML5-Article-Reading',
	#package : 'HTML5-Article',
	#tag : 'Reading'
}

{ #category : 'private' }
HTML5ArticleQuickTest >> counts: anElement [

	^ (self isParagraph: anElement) and: [ ((visibility isHidden: anElement) or: [ names isUnlikely: anElement ]) not ]
]

{ #category : 'private' }
HTML5ArticleQuickTest >> enter: aNode [

	aNode isText ifTrue: [ ^ self read: aNode data ].
	aNode isElement ifFalse: [ ^ self ].
	(aNode isHTMLNamed: #li) ifTrue: [ itemDepth := itemDepth + 1 ].
	(self counts: aNode) ifTrue: [ waiting addLast: (open addLast: aNode -> nil) ]
]

{ #category : 'initialization' }
HTML5ArticleQuickTest >> initialize [

	super initialize.
	names := HTML5ArticleNames new.
	visibility := HTML5ArticleVisibility new.
	position := lastWord := itemDepth := score := 0.
	open := OrderedCollection new.
	waiting := OrderedCollection new
]

{ #category : 'private' }
HTML5ArticleQuickTest >> isParagraph: anElement [

	anElement isHTML ifFalse: [ ^ false ].
	(anElement isNamed: #p) ifTrue: [ ^ itemDepth = 0 ].
	(anElement isNamed: #div) ifTrue: [
			anElement childrenDo: [ :each | (each isElement and: [ each isHTMLNamed: #br ]) ifTrue: [ ^ true ] ].
			^ false ].
	^ (anElement isNamed: #pre) or: [ anElement isNamed: #article ]
]

{ #category : 'private' }
HTML5ArticleQuickTest >> isSkipped: aNode [
	"Answer whether the text in the node is not for a reader."

	^ aNode isElement and: [ aNode isHTML and: [ #( script style noscript ) includes: aNode name ] ]
]

{ #category : 'private' }
HTML5ArticleQuickTest >> leave: aNode [
	"The length of an element is that from its first word to its last one."

	| length |
	(aNode isElement and: [ aNode isHTMLNamed: #li ]) ifTrue: [ itemDepth := itemDepth - 1 ].
	(open isNotEmpty and: [ open last key == aNode ]) ifFalse: [ ^ self ].
	open removeLast value ifNil: [ ^ waiting removeLast ] ifNotNil: [ :start | length := lastWord - start + 1 ].
	length >= 140 ifTrue: [ score := score + (length - 140) sqrt ]
]

{ #category : 'private' }
HTML5ArticleQuickTest >> moreLengthOf: aString [
	"A Chinese or a Japanese character says as much as three letters."

	aString isByteString ifTrue: [ ^ 0 ].
	^ (aString count: [ :each | HTML5ArticleText isWord: each ]) * 2
]

{ #category : 'testing' }
HTML5ArticleQuickTest >> passes: aDocument [

	| node next |
	node := aDocument firstChild.
	[ node isNil ] whileFalse: [
			self enter: node.
			next := (self isSkipped: node) ifFalse: [ node firstChild ].
			[ next isNil and: [ node isNotNil and: [ node ~~ aDocument ] ] ] whileTrue: [
					self leave: node.
					score > 20 ifTrue: [ ^ true ].
					next := node nextSibling.
					node := node parent ].
			node := next ].
	^ false
]

{ #category : 'private' }
HTML5ArticleQuickTest >> read: aString [
	"The elements that wait for their first word have it now."

	| first more |
	first := aString findFirst: [ :each | (HTML5ArticleText isSpace: each) not ].
	first = 0 ifTrue: [ ^ position := position + aString size ].
	waiting do: [ :each | each value: position + first ].
	waiting removeAll.
	more := self moreLengthOf: aString.
	lastWord := position + more + (aString findLast: [ :each | (HTML5ArticleText isSpace: each) not ]).
	position := position + more + aString size
]
