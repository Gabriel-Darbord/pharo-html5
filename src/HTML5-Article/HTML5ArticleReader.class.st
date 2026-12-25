"
I find the article in a page, as the reader view of a browser does, and clean it. The page is not changed.

```smalltalk
| page article |
page := HTML5Parser parse: '<title>Bees - A Site</title><div id=menu><a href=/>Home</a></div>
<div class=post><h1>Bees</h1><p>A bee flies far, finds a flower, and comes home. <a href=more.html>More</a></div>'.
article := HTML5ArticleReader new
	           address: 'https://example.org/animals/bees.html';
	           read: page.
article text. ""'A bee flies far, finds a flower, and comes home. More'""
(article content firstElementNamed: 'a') attributeAt: 'href'. ""'https://example.org/animals/more.html'""
```

These are all my settings:

- `address:` is where the page comes from. With it, the addresses in the article become absolute;
- `leastLength:` is how long an article is, in characters. When I find less, I try again with one rule less, up to four times, and then answer the longest text that I found;
- `videoHosts:` are the hosts whose embedded videos stay;
- `keptClasses:` are the names that stay in the class attributes. All others go.

`explain:` answers for each large part of the page why it was kept or left. `isProbablyArticle:` is a fast test before the work.

I follow Readability.js of Mozilla: https://github.com/mozilla/readability at commit ab4027a, which is under the licence Apache-2.0.
"
Class {
	#name : 'HTML5ArticleReader',
	#superclass : 'Object',
	#instVars : [
		'address',
		'leastLength',
		'videoHosts',
		'keptClasses'
	],
	#category : 'HTML5-Article-Reading',
	#package : 'HTML5-Article',
	#tag : 'Reading'
}

{ #category : 'accessing' }
HTML5ArticleReader class >> usualVideoHosts [
	"Answer the hosts whose videos stay in an article. The host is what comes after the two slashes, without `www.`."

	^ #( 'dailymotion.com' 'youtube.com' 'youtube-nocookie.com' 'player.vimeo.com' 'v.qq.com' 'bilibili.com' 'live.bilibili.com'
	     'player.bilibili.com' 'archive.org' 'upload.wikimedia.org' 'player.twitch.tv' )
]

{ #category : 'settings' }
HTML5ArticleReader >> address: aString [

	address := aString
]

{ #category : 'testing' }
HTML5ArticleReader >> allowsVideo: anElement [
	"Answer whether the element shows something from an allowed host. Some pages keep the address in another attribute until a script needs it, so the others count when the element has no address of its own. An old object can also have it in an embed inside."

	| addresses |
	addresses := self ownAddressesOf: anElement.
	addresses ifNotEmpty: [ ^ addresses allSatisfy: [ :each | self isVideoAddress: each ] ].
	anElement attributesDo: [ :each | (self isVideoAddress: each value) ifTrue: [ ^ true ] ].
	^ (anElement isHTMLNamed: #object) and: [
		  anElement childElements anySatisfy: [ :each | (each isHTMLNamed: #embed) and: [ self allowsVideo: each ] ] ]
]

{ #category : 'private' }
HTML5ArticleReader >> articleOf: aSearch [

	| finisher attempt article |
	aSearch hasArticle ifFalse: [ ^ nil ].
	attempt := aSearch bestAttempt.
	finisher := HTML5ArticleFinisher new
		            base: (address ifNotNil: [ HTML5ArticleAddress from: address ]);
		            readBaseOf: aSearch document;
		            keptClasses: keptClasses;
		            yourself.
	article := HTML5Article new.
	article
		content: (finisher finish: attempt content) direction: attempt direction;
		takeFacts: aSearch facts author: aSearch author base: finisher.
	^ article
]

{ #category : 'reading' }
HTML5ArticleReader >> explain: aDocument [
	"Answer the article with the reasons why each large part of the page was kept or left."

	| search |
	search := HTML5ArticleSearch in: aDocument for: self.
	search beExplaining.
	^ HTML5ArticleExplanation of: (self articleOf: search) from: search
]

{ #category : 'initialization' }
HTML5ArticleReader >> initialize [

	super initialize.
	leastLength := 500.
	keptClasses := #(  ).
	videoHosts := self class usualVideoHosts
]

{ #category : 'private' }
HTML5ArticleReader >> isEmptyAddress: aString [
	"The page `about:blank` is empty, and stands for the one that a script brings."

	^ #( '' 'about:blank' ) includes: (HTML5Characters lowercase: aString trimBoth)
]

{ #category : 'reading' }
HTML5ArticleReader >> isProbablyArticle: aDocument [
	"Answer fast, and sometimes wrong, whether the page has an article."

	^ HTML5ArticleQuickTest new passes: aDocument
]

{ #category : 'testing' }
HTML5ArticleReader >> isVideoAddress: aString [
	"Answer whether this is an address on the web whose host is allowed."

	| start host |
	start := aString findString: '//'.
	start = 0 ifTrue: [ ^ false ].
	(#( '' 'http:' 'https:' ) includes: (HTML5Characters lowercase: (aString first: start - 1) trimBoth)) ifFalse: [ ^ false ].
	host := HTML5Characters lowercase: ((aString allButFirst: start + 1) copyUpTo: $/).
	^ videoHosts includes: (host withoutPrefix: 'www.')
]

{ #category : 'settings' }
HTML5ArticleReader >> keptClasses: aCollection [

	keptClasses := aCollection
]

{ #category : 'settings' }
HTML5ArticleReader >> leastLength [

	^ leastLength
]

{ #category : 'settings' }
HTML5ArticleReader >> leastLength: aNumber [

	leastLength := aNumber
]

{ #category : 'private' }
HTML5ArticleReader >> namesFilm: anElement [

	| name |
	(anElement isHTMLNamed: #param) ifFalse: [ ^ false ].
	name := anElement attributeAt: 'name'.
	^ name isNotNil and: [ #( 'movie' 'src' ) includes: (HTML5Characters lowercase: name trimBoth) ]
]

{ #category : 'private' }
HTML5ArticleReader >> ownAddressesOf: anElement [
	"Answer the addresses of what the element shows. An object can name its film twice: in `data`, and in a `param`."

	| values |
	values := OrderedCollection new.
	(anElement isHTMLNamed: #object)
		ifTrue: [
				values addLast: (anElement attributeAt: 'data').
				anElement childElements do: [ :each | (self namesFilm: each) ifTrue: [ values addLast: (each attributeAt: 'value') ] ] ]
		ifFalse: [ values addLast: (anElement attributeAt: 'src') ].
	^ values reject: [ :each | each isNil or: [ self isEmptyAddress: each ] ]
]

{ #category : 'reading' }
HTML5ArticleReader >> read: aDocument [
	"Answer the article, or nil when the page has none."

	^ self articleOf: (HTML5ArticleSearch in: aDocument for: self)
]

{ #category : 'settings' }
HTML5ArticleReader >> videoHosts: aCollection [

	videoHosts := aCollection
]
