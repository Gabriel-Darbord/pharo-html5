"
I test what is said about the large parts of a page, and the pane of the inspector that shows them.
"
Class {
	#name : 'HTML5ArticleExplanationTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Article-Tests-Units',
	#package : 'HTML5-Article-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5ArticleExplanationTest >> page [

	| words |
	words := String new join: (Array new: 15 withAll: 'Some words, and more words, make a sentence. ').
	^ HTML5Parser parse:
		  ('<body><nav class=menu>#</nav><div id=all><div class=story><p>#</p><p>#</p><p>#</p><aside>#</aside></div><p id=next>#</p></div><footer>#</footer>'
			   copyReplaceAll: '#'
			   with: words)
]

{ #category : 'private' }
HTML5ArticleExplanationTest >> stateOf: aString in: anExplanation [
	"Answer the state of the part with this class, id or name."

	^ (anExplanation parts detect: [ :each |
			   {
				   (each element attributeAt: 'class').
				   each element id.
				   each element name } includes: aString ]) state
]

{ #category : 'tests' }
HTML5ArticleExplanationTest >> testElementsAreThoseOfThePage [

	| page |
	page := self page.
	(HTML5ArticleReader new explain: page) parts do: [ :each | self assert: each element root identicalTo: page ]
]

{ #category : 'tests' }
HTML5ArticleExplanationTest >> testEveryAnswerHasAReason [

	| explanation |
	explanation := HTML5ArticleReader new explain: self page.
	self denyEmpty: explanation left.
	explanation left , explanation kept do: [ :each |
			self assert: each -> each reason isNil equals: each -> false.
			self assert: each length >= 100 ]
]

{ #category : 'tests' }
HTML5ArticleExplanationTest >> testNoArticle [

	#( '' '<frameset><frame>' '<p>' ) do: [ :each |
			| explanation |
			explanation := HTML5ArticleReader new explain: (HTML5Parser parse: each).
			self assert: explanation article equals: nil.
			self assertEmpty: explanation kept.
			self assert: (explanation left collect: [ :part | part reason ]) equals: #( 'Nothing in it is an article.' ) ]
]

{ #category : 'tests' }
HTML5ArticleExplanationTest >> testPane [

	| table texts |
	table := self page inspectorArticle: SpPresenter new.
	self assert: (table columns collect: [ :each | each title ] as: Array) equals: #( 'Part' 'State' 'Reason' 'Text' ).
	texts := (table children value: table roots first) collect: [ :part |
		         (table columns first: 2) collect: [ :column | (column evaluation value: part) asString ] as: Array ].
	self assert: texts asArray equals: #( #( '<nav class="menu">' 'left' ) #( '<div id="all">' 'opened' )
	   #( '<footer>' 'left' ) )
]

{ #category : 'tests' }
HTML5ArticleExplanationTest >> testPaneOfPageWithoutArticle [

	| table |
	table := (HTML5Parser parse: '<frameset><frame>') inspectorArticle: SpPresenter new.
	self assert: (table roots collect: [ :each | each state ] as: Array) equals: #( left ).
	self assertEmpty: (table children value: table roots first)
]

{ #category : 'tests' }
HTML5ArticleExplanationTest >> testSameArticle [

	| page reader |
	page := self page.
	reader := HTML5ArticleReader new.
	self assert: (reader explain: page) article html equals: (reader read: page) html
]

{ #category : 'tests' }
HTML5ArticleExplanationTest >> testStart [
	"A part shows its first words on one line, and says when there are more."

	| parts words |
	words := String new: 100 withAll: $b.
	parts := (HTML5ArticleReader new explain: (HTML5Parser parse: '<div class=menu> A
 <b>list</b><!-- no --><p></p>of <i>' , words , '</i></div><article><p>' , (String new: 600 withAll: $a) , '</p></article>')) left.
	self assert: parts first start equals: 'A list of ' , (words first: 67) , '...'.
	parts := (HTML5ArticleReader new explain: (HTML5Parser parse: '<p> </p>')) left.
	self assert: parts first start equals: ''
]

{ #category : 'tests' }
HTML5ArticleExplanationTest >> testStates [

	| explanation |
	explanation := HTML5ArticleReader new explain: self page.
	{
		('menu' -> #left).
		('all' -> #opened).
		('story' -> #kept).
		('aside' -> #left).
		('next' -> #kept).
		('footer' -> #left) } do: [ :each | self assert: each key -> (self stateOf: each key in: explanation) equals: each ].
	self assert: explanation body state equals: #opened
]
