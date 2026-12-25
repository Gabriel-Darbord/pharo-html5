"
I test the numbers that are counted in an element. They must be right after each change of the tree.
"
Class {
	#name : 'HTML5ArticleMeasureTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Article-Tests-Units',
	#package : 'HTML5-Article-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5ArticleMeasureTest >> assertRightIn: anElement [
	"Count again, in the simple and slow way."

	anElement elementsDo: [ :each |
			| measure text line |
			measure := each measure.
			text := each text.
			line := HTML5ArticleText oneLine: text.
			self assert: measure fullLength equals: text size.
			self assert: measure textLength equals: line size.
			self assert: measure shortText equals: (line size > 20 ifFalse: [ line ]).
			self assert: measure trimmedLength equals: (text trimBoth: [ :char | HTML5ArticleText isSpace: char ]) size.
			self assert: measure plainCommas equals: (text occurrencesOf: $,).
			self assert: measure paragraphs equals: (each elementsNamed: 'p') size.
			self assert: measure images equals: (each elementsNamed: 'img') size.
			self assert: measure items equals: (each elementsNamed: 'li') size.
			self assert: measure tables equals: (each elementsNamed: 'table') size.
			self assert: measure headingLength equals: ((each elementsSelect: [ :inner | #( h1 h2 h3 h4 h5 h6 ) includes: inner name ])
					 inject: 0
					 into: [ :sum :inner | sum + (HTML5ArticleText oneLine: inner text) size ]) ]
]

{ #category : 'private' }
HTML5ArticleMeasureTest >> element: aString [

	^ HTML5ArticleElement copyOf: (HTML5Parser parse: aString) body
]

{ #category : 'private' }
HTML5ArticleMeasureTest >> page [

	^ '<div> <p>One,  two </p> <h2> A  <i> head </i></h2>
<ul><li>1<li> 2 <ul><li>3</ul></ul></div><table><tr><td><img src=a> x<td> </table><p> </p><a href=/>go, <b>there</b></a>  '
]

{ #category : 'tests' }
HTML5ArticleMeasureTest >> testCounts [

	self assertRightIn: (self element: self page)
]

{ #category : 'tests' }
HTML5ArticleMeasureTest >> testCountsAfterEachChange [
	"Each change must make the elements around it count again."

	| elements |
	elements := [ :root | root elementsSelect: [ :each | true ] ].
	1 to: (elements value: (self element: self page)) size do: [ :index |
			{
				[ :each | each remove ].
				[ :each | each rename: 'p' ].
				[ :each | each replaceWith: (HTML5ArticleElement named: 'img') ].
				[ :each | each link: (HTML5ArticleText with: ' new, text ') before: each firstChild ] } do: [ :change |
					| root |
					root := self element: self page.
					root measure.
					change value: ((elements value: root) at: index).
					self assertRightIn: root ] ]
]

{ #category : 'tests' }
HTML5ArticleMeasureTest >> testLinkDensity [

	{
		('<p>none' -> 0).
		('<p><a href=/>four</a>four' -> (1 / 2)).
		('<p><a href=#x>four</a>four' -> (3 / 20)).
		('<p>' -> 0) } do: [ :each | self assert: each key -> (self element: each key) firstChild linkDensity equals: each ]
]
