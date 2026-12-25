"
I test how the name of the site is taken out of a title.
"
Class {
	#name : 'HTML5ArticleTitleTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Article-Tests-Units',
	#package : 'HTML5-Article-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5ArticleTitleTest >> assertTitle: aString is: another [

	self assert: (HTML5ArticleTitle of: (HTML5Parser parse: '<title>' , aString , '</title>')) title equals: another
]

{ #category : 'tests' }
HTML5ArticleTitleTest >> testCut [

	#( 'Bread | Kitchen' 'Kitchen: Bread' 'Bread — KITCHEN' 'Bread' )
		with: #( 'Bread' 'Kitchen: Bread' 'Bread' 'Bread' )
		do: [ :title :cut | self assert: title -> (HTML5ArticleTitle cut: 'Kitchen' from: title) equals: title -> cut ].
	#( 'Kitchen' 'x Kitchen' ' - Kitchen' '' ) do: [ :each | self assert: (HTML5ArticleTitle cut: 'Kitchen' from: each) equals: each ]
]

{ #category : 'tests' }
HTML5ArticleTitleTest >> testHeading [
	"The title of the page says little, and the page has one main heading."

	| heading |
	heading := '<h1>How to bake
	bread at home</h1>'.
	self
		assert: (HTML5ArticleTitle of: (HTML5Parser parse: '<title>Kitchen</title>' , heading)) title
		equals: 'How to bake bread at home'.
	self assert: (HTML5ArticleTitle of: (HTML5Parser parse: '<title>Kitchen</title><h1>One</h1>' , heading)) title equals: 'Kitchen'
]

{ #category : 'tests' }
HTML5ArticleTitleTest >> testSeparatorNeedsSpaces [

	#( 'A well-known way to bake bread' 'Bread and/or cake for the whole family' ) do: [ :each | self assertTitle: each is: each ]
]

{ #category : 'tests' }
HTML5ArticleTitleTest >> testShortTitleStaysWhole [

	#( 'Bread | The Kitchen' '' 'x' '|' ' | ' ': ' '- - -' ) do: [ :each | self assertTitle: each is: each trimBoth ]
]

{ #category : 'tests' }
HTML5ArticleTitleTest >> testSiteAtTheEnd [

	#( '|' '-' '–' '—' '\' '/' '>' '»' ) do: [ :each |
		self assertTitle: 'How to bake bread at home ' , each , ' The Kitchen' is: 'How to bake bread at home' ]
]

{ #category : 'tests' }
HTML5ArticleTitleTest >> testSiteAtTheStart [

	self assertTitle: 'Kitchen | How to bake bread at home' is: 'How to bake bread at home'.
	self assertTitle: 'Kitchen: how to bake bread at home' is: 'how to bake bread at home'
]
