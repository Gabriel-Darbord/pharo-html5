"
I write an element as plain text, with a line for each paragraph, heading, item and row of a table, and a tab between two cells. White space is folded as a browser does it, and it stays in a `pre`. Images leave nothing in the text.

```smalltalk
| content |
content := HTML5Parser parseFragment: '<h2>One</h2><ul><li>a  <b>b</b><li>c</ul>' in: 'div'.
(HTML5ArticleLines of: content) lines. ""#('One' 'a b' 'c')""
```
"
Class {
	#name : 'HTML5ArticleLines',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'isStarted',
		'isAfterSpace',
		'breaks',
		'preformatted'
	],
	#category : 'HTML5-Article-Reading',
	#package : 'HTML5-Article',
	#tag : 'Reading'
}

{ #category : 'accessing' }
HTML5ArticleLines class >> lineNames [
	"Answer the names of the elements that a browser begins on a new line."

	^ #( address article aside blockquote caption center dd details dir div dl dt fieldset figcaption figure footer form h1 h2 h3 h4
	     h5 h6 header hr legend li main menu nav ol p pre section summary table tbody tfoot thead tr ul )
]

{ #category : 'converting' }
HTML5ArticleLines class >> of: aNode [
	"Answer the text in the node."

	^ self new textOf: aNode
]

{ #category : 'private' }
HTML5ArticleLines >> endCell [

	self writeBreaks.
	stream tab.
	isStarted := true.
	breaks := 0.
	isAfterSpace := false
]

{ #category : 'private' }
HTML5ArticleLines >> endLine [
	"The next word begins a new line. There is no line before the first word, and there are no two for one place."

	breaks := breaks max: 1.
	isAfterSpace := false
]

{ #category : 'private' }
HTML5ArticleLines >> enter: aNode [

	aNode isText ifTrue: [ ^ self write: aNode data ].
	(aNode isElement and: [ aNode isHTML ]) ifFalse: [ ^ self ].
	(self startsLine: aNode) ifTrue: [ self endLine ].
	(aNode isNamed: #br) ifTrue: [
			breaks := breaks + 1.
			isAfterSpace := false ].
	(aNode isNamed: #pre) ifTrue: [ preformatted := preformatted + 1 ]
]

{ #category : 'testing' }
HTML5ArticleLines >> hasCellAfter: aNode [

	| next |
	next := aNode nextSibling.
	[ next isNil or: [ next isElement ] ] whileFalse: [ next := next nextSibling ].
	^ next isNotNil
]

{ #category : 'initialization' }
HTML5ArticleLines >> initialize [

	super initialize.
	isStarted := isAfterSpace := false.
	breaks := preformatted := 0
]

{ #category : 'private' }
HTML5ArticleLines >> leave: aNode [

	(aNode isElement and: [ aNode isHTML ]) ifFalse: [ ^ self ].
	(self startsLine: aNode) ifTrue: [ self endLine ].
	(aNode isNamed: #pre) ifTrue: [ preformatted := preformatted - 1 ].
	(((aNode isNamed: #td) or: [ aNode isNamed: #th ]) and: [ self hasCellAfter: aNode ]) ifTrue: [ self endCell ]
]

{ #category : 'testing' }
HTML5ArticleLines >> startsLine: anElement [

	^ self class lineNames includes: anElement name
]

{ #category : 'converting' }
HTML5ArticleLines >> textOf: aNode [

	^ String streamContents: [ :out |
			  | node next |
			  stream := out.
			  node := aNode.
			  [ node isNil ] whileFalse: [
					  self enter: node.
					  next := node firstChild.
					  [ next isNil and: [ node isNotNil ] ] whileTrue: [
							  self leave: node.
							  node == aNode
								  ifTrue: [ node := nil ]
								  ifFalse: [
										  next := node nextSibling.
										  node := node parent ] ].
					  node := next ] ]
]

{ #category : 'private' }
HTML5ArticleLines >> write: aString [

	preformatted > 0 ifTrue: [ ^ self writeAll: aString ].
	aString do: [ :each |
			(HTML5Characters whitespace includes: each)
				ifTrue: [ isAfterSpace := isStarted and: [ breaks = 0 ] ]
				ifFalse: [ self writeCharacter: each ] ]
]

{ #category : 'private' }
HTML5ArticleLines >> writeAll: aString [

	aString isEmpty ifTrue: [ ^ self ].
	self writeBreaks.
	isStarted := true.
	isAfterSpace := false.
	stream nextPutAll: aString
]

{ #category : 'private' }
HTML5ArticleLines >> writeBreaks [

	isStarted ifTrue: [ breaks timesRepeat: [ stream lf ] ].
	breaks := 0
]

{ #category : 'private' }
HTML5ArticleLines >> writeCharacter: aCharacter [

	self writeBreaks.
	isAfterSpace ifTrue: [ stream space ].
	isAfterSpace := false.
	isStarted := true.
	stream nextPut: aCharacter
]
