"
I am the article of a page, with what the page says about it. HTML5ArticleReader makes me.

```smalltalk
| article |
article := (HTML5Parser parse: '<html lang=en><title>Bees | A Site</title><meta property=og:site_name content=""A Site"">
<meta name=author content=""A. Keeper""><meta property=article:published_time content=2024-05-01T10:00Z>
<div id=menu>Home</div><article><h1>Bees</h1><p>A bee flies far, and comes home.<p>It dances.</article>') article.
article title. ""'Bees'""
article author. ""'A. Keeper'""
article siteName. ""'A Site'""
article language. ""'en'""
article publishedDate. ""2024-05-01T10:00:00+00:00""
article summary. ""'A bee flies far, and comes home.'""
article text lines. ""#('A bee flies far, and comes home.' 'It dances.')""
article content name. ""#div""
```

`content` is the article as a tree, `html` is the same as HTML, and `text` is its text only. A fact is nil when the page does not say it. HTML5ArticleFacts has the places where I look for each fact, in their order.

The HTML is clean but not safe: a page from a stranger can still have a script in an attribute, for example.
"
Class {
	#name : 'HTML5Article',
	#superclass : 'Object',
	#instVars : [
		'title',
		'author',
		'published',
		'siteName',
		'summary',
		'picture',
		'language',
		'direction',
		'content'
	],
	#category : 'HTML5-Article-Reading',
	#package : 'HTML5-Article',
	#tag : 'Reading'
}

{ #category : 'accessing' }
HTML5Article >> author [
	"Answer the name of the author, or the names of more with a comma between them, or nil."

	^ author
]

{ #category : 'accessing' }
HTML5Article >> content [
	"Answer a div with the article in it. It is a tree of its own, and nothing in it is a node of the page."

	^ content
]

{ #category : 'initialization' }
HTML5Article >> content: anElement direction: aString [

	content := anElement.
	direction := aString
]

{ #category : 'accessing' }
HTML5Article >> direction [
	"Answer 'ltr' or 'rtl' when the page says it, or nil."

	^ direction
]

{ #category : 'private' }
HTML5Article >> firstImage [
	"Answer the address of the first image that is not written in the page itself, or nil."

	| image |
	image := content firstElementSelect: [ :each |
			         (each isHTMLNamed: #img) and: [
				         (each attributeAt: 'src') isEmptyOrNil not and: [ ((each attributeAt: 'src') beginsWith: 'data:') not ] ] ].
	^ image ifNotNil: [ image attributeAt: 'src' ]
]

{ #category : 'private' }
HTML5Article >> firstParagraph [
	"Answer the text of the first paragraph that has one, or nil. An article often starts with a paragraph that has only an image."

	| node |
	node := content firstChild.
	[ node isNil ] whileFalse: [
			node := (node isElement and: [ node isHTMLNamed: #p ])
				        ifTrue: [
						        | line |
						        line := HTML5ArticleText oneLine: node text.
						        line isEmpty ifFalse: [ ^ line ].
						        node nextNodeAfterMyTreeInside: content ]
				        ifFalse: [ node nextNodeInside: content ] ].
	^ nil
]

{ #category : 'accessing' }
HTML5Article >> html [
	"Answer the HTML of the content. It is clean, but not made safe: a page can hide a script in it."

	^ content html
]

{ #category : 'accessing' }
HTML5Article >> language [
	"Answer the language as the page names it, such as 'en' or 'pt-BR', or nil."

	^ language
]

{ #category : 'accessing' }
HTML5Article >> picture [
	"Answer the address of the picture that stands for the article, or nil."

	^ picture
]

{ #category : 'accessing' }
HTML5Article >> published [
	"Answer when the article came out, as the page writes it, or nil."

	^ published
]

{ #category : 'accessing' }
HTML5Article >> publishedDate [
	"Answer when the article came out as a DateAndTime, or nil when the page does not say it in the form of ISO 8601."

	^ published ifNotNil: [ HTML5ArticleDate from: published ]
]

{ #category : 'accessing' }
HTML5Article >> siteName [

	^ siteName
]

{ #category : 'accessing' }
HTML5Article >> summary [
	"Answer what the page says that the article is about. Without that, it is the first paragraph."

	^ summary
]

{ #category : 'initialization' }
HTML5Article >> takeFacts: aFacts author: aString base: aFinisher [

	title := aFacts title.
	author := aString.
	published := aFacts published.
	siteName := aFacts siteName.
	summary := aFacts summary ifNil: [ self firstParagraph ].
	language := aFacts language.
	picture := aFacts picture ifNil: [ self firstImage ] ifNotNil: [ :address | aFinisher absolute: address ]
]

{ #category : 'accessing' }
HTML5Article >> text [
	"Answer the text of the content, with a line for each paragraph."

	^ HTML5ArticleLines of: content
]

{ #category : 'accessing' }
HTML5Article >> title [
	"Answer the title without the name of the site. It is empty when the page has none."

	^ title
]
