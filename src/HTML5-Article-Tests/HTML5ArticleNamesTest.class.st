"
I test what classes, ids and attributes say about an element: that it is unlikely, that it is hidden.
"
Class {
	#name : 'HTML5ArticleNamesTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Article-Tests-Units',
	#package : 'HTML5-Article-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5ArticleNamesTest >> element: aString [

	^ (HTML5Parser parse: aString) body firstChild
]

{ #category : 'tests' }
HTML5ArticleNamesTest >> testFootnotes [

	#( '<ol class=footnotes>' '<div class="x post-footnotes y">' '<p class=MsoFootnoteText>' '<section role=doc-endnotes>'
	   '<aside epub:type=footnote>' '<li id=footnote-1>' '<li id="footnote_a">' '<div class=footnotes__list>'
	   '<div class=easy-footnotes-wrapper>' '<div class="has-footnotes footnotes">' ) do: [ :each |
		self assert: each -> (HTML5ArticleNames new isAboutFootnotes: (self element: each)) equals: each -> true ].
	#( '<div>' '<div class=notes>' '<div class=has-footnotes>' '<div id=text-and-footnotes>' '<div class=hasFootnotes>'
	   '<div class=footnotes-enabled>' '<div class="no-footnotes">' '<p class=footnote-ref>' '<div class=footnoted>'
	   '<div class=weekendnotes>' '<a class=footnote>' '<div title=footnotes>' ) do: [ :each |
		self assert: each -> (HTML5ArticleNames new isAboutFootnotes: (self element: each)) equals: each -> false ]
]

{ #category : 'tests' }
HTML5ArticleNamesTest >> testHidden [

	#( '<p hidden>' '<p hidden=x>' '<p style=display:none>' '<p style="color:red;DISPLAY: None !important">'
	   '<p style=visibility:hidden>' '<p aria-hidden=true>' ) do: [ :each |
		self assert: each -> (HTML5ArticleVisibility new isHidden: (self element: each)) equals: each -> true ].
	#( '<p>' '<p style="">' '<p style=display>' '<p style=display:block>' '<p style="display:none;display:block">'
	   '<p style="x-display:none">' '<p aria-hidden=false>' '<img aria-hidden=true class=mwe-math-fallback-image-inline>' ) do: [
		:each | self assert: each -> (HTML5ArticleVisibility new isHidden: (self element: each)) equals: each -> false ]
]

{ #category : 'tests' }
HTML5ArticleNamesTest >> testSharing [

	#( '<div class=share>' '<div class="post-share-buttons">' '<div id=share_top>' '<div class=sharedaddy>' ) do: [ :each |
		self assert: each -> (HTML5ArticleNames new isAboutSharing: (self element: each)) equals: each -> true ].
	#( '<div>' '<div class=shares>' '<div class=shareholders>' ) do: [ :each |
		self assert: each -> (HTML5ArticleNames new isAboutSharing: (self element: each)) equals: each -> false ]
]

{ #category : 'tests' }
HTML5ArticleNamesTest >> testUnlikely [

	#( '<div class=sidebar>' '<div id=Footer>' '<div class="x page-comments y">' '<div class=ad-break>' ) do: [ :each |
		self assert: each -> (HTML5ArticleNames new isUnlikely: (self element: each)) equals: each -> true ].
	#( '<div>' '<div class=text>' '<div class="sidebar main">' '<div class=sidebar id=article>' '<svg class=sidebar>' ) do: [ :each |
		self assert: each -> (HTML5ArticleNames new isUnlikely: (self element: each)) equals: each -> false ]
]

{ #category : 'tests' }
HTML5ArticleNamesTest >> testWeight [

	{
		('<div>' -> 0).
		('<div class=story>' -> 25).
		('<div class=story id=post-1>' -> 50).
		('<div class=promo>' -> -25).
		('<div class="story promo">' -> 0).
		('<div class=hid>' -> -25).
		('<div class=orchid>' -> 0) } do: [ :each |
		self assert: each key -> (HTML5ArticleNames new weightOf: (self element: each key)) equals: each ]
]
