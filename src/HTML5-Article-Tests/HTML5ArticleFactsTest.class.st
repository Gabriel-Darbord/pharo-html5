"
I test what a page says about itself: from which place each fact comes, and in which order the places are read.
"
Class {
	#name : 'HTML5ArticleFactsTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Article-Tests-Units',
	#package : 'HTML5-Article-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5ArticleFactsTest >> assert: aSelector is: aValue in: anArray [
	"Each element of the array is one more place for the fact, better than those before it. The first one says 'v1', the second one 'v2', and so on."

	| head |
	head := ''.
	anArray doWithIndex: [ :each :index |
			head := head , (each copyReplaceAll: '$' with: 'v' , index asString).
			self assert: each -> ((self factsOf: head) perform: aSelector) equals: each -> (aValue , index asString) ].
	"The place in the page does not matter, but only the kind of the element."
	head := String streamContents: [ :stream |
		        anArray size to: 1 by: -1 do: [ :index |
		        stream nextPutAll: ((anArray at: index) copyReplaceAll: '$' with: 'v' , index asString) ] ].
	self assert: ((self factsOf: head) perform: aSelector) equals: aValue , anArray size asString
]

{ #category : 'private' }
HTML5ArticleFactsTest >> factsOf: aString [

	^ HTML5ArticleFacts of: (HTML5Parser parse: aString)
]

{ #category : 'private' }
HTML5ArticleFactsTest >> linkedData: aString [

	^ '<script type="application/ld+json">{"@context":"https://schema.org","@type":"Article",' , aString , '}</script>'
]

{ #category : 'tests - order' }
HTML5ArticleFactsTest >> testAuthor [

	self assert: #author is: 'v' in: {
			'<meta property=article:author content=$>'.
			'<meta name=parsely-author content=$>'.
			'<meta name=author content=$>'.
			'<meta name=DC.creator content=$>'.
			(self linkedData: '"author":{"name":"$"}') }
]

{ #category : 'tests' }
HTML5ArticleFactsTest >> testAuthorInText [

	| page text |
	text := '<p>' , (String new: 600 withAll: $a) , ', and more.</p>'.
	#( '<p class=byline>By Ada</p>' '<a rel=author href=/ada>By Ada</a>' '<div itemprop="author">By <span itemprop=name>Ada</span></div>' )
		do: [ :each |
				page := HTML5Parser parse: '<article>' , each , text , '</article>'.
				self assert: each -> (#( 'By Ada' 'Ada' ) includes: page article author) equals: each -> true ].
	page := HTML5Parser parse: '<meta name=author content=Bo><article><p class=byline>By Ada</p>' , text , '</article>'.
	self assert: page article author equals: 'Bo'
]

{ #category : 'tests' }
HTML5ArticleFactsTest >> testAuthorWithAddress [
	"In Open Graph, the author can be the address of a page."

	self assert: (self factsOf: '<meta property=article:author content=https://example.org/ada>') author equals: nil
]

{ #category : 'tests' }
HTML5ArticleFactsTest >> testEntities [
	"Some programs escape a text twice. A name that they do not write can be what the text is about."

	self assert: (self factsOf: '<meta name=author content="A &amp;amp; B &amp;#38; C">') author equals: 'A & B & C'.
	self
		assert: (self factsOf: '<meta name=description content="When to use &amp;nbsp; in &amp;lt;p>">') summary
		equals: 'When to use &nbsp; in <p>'
]

{ #category : 'tests - order' }
HTML5ArticleFactsTest >> testLanguage [

	self assert: #language is: 'v' in: {
			'<meta property=og:locale content=$>'.
			'<meta name=dc:language content=$>'.
			(self linkedData: '"inLanguage":"$"').
			'<meta http-equiv=Content-Language content=$>'.
			'<html lang=$>' }.
	self assert: (self factsOf: '<meta property=og:locale content=en_US>') language equals: 'en-US'
]

{ #category : 'tests' }
HTML5ArticleFactsTest >> testLinkedDataForms [

	{ '{"@context":"http://schema.org/","@type":["Thing","NewsArticle"],"author":"Ada"}'.
	'[{"@context":"https://schema.org","@type":"Organization"},{"@context":"https://schema.org","@type":"BlogPosting","author":[{"name":"Ada"}]}]'.
	'{"@context":"https://schema.org","@graph":[{"@type":"WebPage"},{"@type":"Article","author":{"name":"Ada"}}]}'.
	'{"@context":{"@vocab":"https://schema.org/"},"@type":"Article","author":{"name":" Ada "}}' } do: [ :each |
		self assert: each -> (self factsOf: '<script type=application/ld+json>' , each , '</script>') author equals: each -> 'Ada' ]
]

{ #category : 'tests' }
HTML5ArticleFactsTest >> testLinkedDataWithSurprises [
	"The page can write anything. No fact is an object, and none is an error."

	#( '' 'null' '3' '[]' '{}' '"Article"' '[[[]]]' '{"@graph":3}' '{"@context":3,"@type":4}' '{"@context":"https://schema.org","@type":"Article"}'
	   '{"@context":"https://schema.org","@type":"Article","author":[null,3,{"name":[]}],"publisher":"x","image":[],"headline":{},"description":[1],"datePublished":5,"inLanguage":{"name":3}}'
	   '{"@context":"https://schema.org","@type":"Article","author":"x"' ) do: [ :each |
			| facts |
			facts := self factsOf: '<script type=application/ld+json>' , each , '</script>'.
			#( title author summary siteName published picture language ) do: [ :fact |
					| value |
					value := facts perform: fact.
					self assert: each -> fact -> (value isNil or: [ value isString ]) equals: each -> fact -> true ] ]
]

{ #category : 'tests' }
HTML5ArticleFactsTest >> testNothing [

	| facts |
	facts := self factsOf: ''.
	#( author summary siteName published picture language ) do: [ :each |
		self assert: each -> (facts perform: each) equals: each -> nil ].
	self assertEmpty: facts title
]

{ #category : 'tests - order' }
HTML5ArticleFactsTest >> testPicture [

	self assert: #picture is: 'v' in: {
			'<link rel=image_src href=$>'.
			'<meta name=twitter:image content=$>'.
			'<meta property=og:image content=$>'.
			(self linkedData: '"image":{"url":"$"}') }
]

{ #category : 'tests' }
HTML5ArticleFactsTest >> testPictureFromText [

	| reader |
	reader := HTML5ArticleReader new address: 'https://example.org/a/'.
	self
		assert: (reader read: (HTML5Parser parse: '<article><p>Text<img src=b.png><img src=c.png></article>')) picture
		equals: 'https://example.org/a/b.png'.
	self
		assert: (reader read: (HTML5Parser parse: '<meta property=og:image content=../d.png><article><p>Text')) picture
		equals: 'https://example.org/d.png'
]

{ #category : 'tests - order' }
HTML5ArticleFactsTest >> testPublished [

	self assert: #published is: 'v' in: {
			'<time datetime=$></time>'.
			'<time pubdate datetime=$></time>'.
			'<meta name=date content=$>'.
			'<meta name=dcterms.created content=$>'.
			'<meta name=DC.date.issued content=$>'.
			'<meta name=parsely-pub-date content=$>'.
			'<meta property=article:published_time content=$>'.
			(self linkedData: '"datePublished":"$"') }
]

{ #category : 'tests - order' }
HTML5ArticleFactsTest >> testSiteName [

	self assert: #siteName is: 'v' in: {
			'<meta property=og:site_name content=$>'.
			(self linkedData: '"publisher":{"name":"$"}') }
]

{ #category : 'tests - order' }
HTML5ArticleFactsTest >> testSummary [

	self assert: #summary is: 'v' in: {
			'<meta name=twitter:description content=$>'.
			'<meta name=description content=$>'.
			'<meta property=og:description content=$>'.
			'<meta name=DC.description content=$>'.
			(self linkedData: '"description":"$"') }
]

{ #category : 'tests' }
HTML5ArticleFactsTest >> testSummaryFromText [

	self
		assert: (HTML5Parser parse: '<article><p> The first
  one. <p>The second one.</article>') article summary
		equals: 'The first one.'
]

{ #category : 'tests - order' }
HTML5ArticleFactsTest >> testTitle [

	self assert: #title is: 'v' in: {
			'<title>$</title>'.
			'<meta name=parsely-title content=$>'.
			'<meta name=twitter:title content=$>'.
			'<meta name=title content=$>'.
			'<meta property=og:title content=$>'.
			'<meta name=dcterms.title content=$>'.
			'<meta name=dc:title content=$>'.
			(self linkedData: '"headline":"$"') }
]

{ #category : 'tests' }
HTML5ArticleFactsTest >> testTitleWithoutNameOfSite [

	#( 'Bees - The Garden' 'The Garden | Bees' 'Bees' ) do: [ :each |
			self
				assert:
				each
				-> (self factsOf: '<meta property=og:site_name content="The Garden"><meta property=og:title content="' , each , '">') title
				equals: each -> 'Bees' ].
	self
		assert: (self factsOf: '<meta property=og:site_name content="The Garden"><meta property=og:title content="The Garden">') title
		equals: 'The Garden'
]
