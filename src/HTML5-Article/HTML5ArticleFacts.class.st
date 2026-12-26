"
I read what a page says about itself. For each fact I look in these places, and the first one that has it wins:

- title: the JSON-LD of the page; then the meta elements dc:title, dcterm:title, dcterms:title, og:title, weibo:article:title, weibo:webpage:title, title, twitter:title, parsely-title; then the title element, cut by HTML5ArticleTitle. The name of the site is taken off its ends;
- author: JSON-LD; dc:creator, dcterm:creator, dcterms:creator, author, parsely-author; the property article:author when it is not an address; then the line of the text that has it; then a property that is only called author;
- summary: JSON-LD; dc:description, dcterm:description, dcterms:description, og:description, weibo:article:description, weibo:webpage:description, description, twitter:description; then the first paragraph of the article;
- site name: the publisher in JSON-LD; og:site_name;
- date: JSON-LD; article:published_time, parsely-pub-date, og:published_time, dc:date, dc:date:issued, dcterms:date, dcterms:issued, dcterms:created, date, pubdate, publishdate; then an element with the itemprop datePublished or a time element with pubdate; then the first time element;
- picture: JSON-LD; og:image, og:image:url, og:image:secure_url, twitter:image, twitter:image:src; the link image_src; then the first image of the article;
- language: the lang attribute of the html element, then its xml:lang; the http-equiv content-language; JSON-LD; dc:language, dcterms:language, og:locale.

A name with a point, such as DC.title, is the same as one with a colon. When a page has a meta element twice, the last one counts.

```smalltalk
| facts |
facts := HTML5ArticleFacts of: (HTML5Parser parse: '<title>Bees</title><meta name=author content=""A. Keeper""><meta name=DC.creator content=""B. Keeper"">').
facts author. ""'B. Keeper'""
facts title. ""'Bees'""
facts published. ""nil""
```

The author in the text and the first paragraph come from the search for the article, and not from me.
"
Class {
	#name : 'HTML5ArticleFacts',
	#superclass : 'Object',
	#instVars : [
		'document',
		'linkedData',
		'metas',
		'title'
	],
	#category : 'HTML5-Article-Facts',
	#package : 'HTML5-Article',
	#tag : 'Facts'
}

{ #category : 'instance creation' }
HTML5ArticleFacts class >> of: aDocument [

	^ self new
		  document: aDocument;
		  yourself
]

{ #category : 'accessing' }
HTML5ArticleFacts >> author [
	"Answer nil when the page does not say it. The address of a page about the author is no name."

	| author |
	author := self first: linkedData author orMeta: #( 'dc:creator' 'dcterm:creator' 'dcterms:creator' 'author' 'parsely-author' ).
	author ifNotNil: [ ^ author ].
	author := metas at: 'article:author' ifAbsent: [ ^ nil ].
	^ (HTML5ArticleAddress from: author) ifNil: [ self withoutEntities: author ] ifNotNil: [ nil ]
]

{ #category : 'accessing' }
HTML5ArticleFacts >> authorWithoutVocabulary [
	"Answer the author from a property that is in no vocabulary, or nil. It counts less than a name in the text."

	^ self first: nil orMeta: #( 'property author' )
]

{ #category : 'initialization' }
HTML5ArticleFacts >> document: aDocument [

	document := aDocument.
	linkedData := HTML5ArticleLinkedData in: aDocument.
	metas := Dictionary new.
	self readMetas
]

{ #category : 'private' }
HTML5ArticleFacts >> first: aValue orMeta: anArray [
	"Answer the value, or that of the first of these meta elements that the page has, or nil."

	aValue ifNotNil: [ ^ self withoutEntities: aValue ].
	anArray do: [ :each | metas at: each ifPresent: [ :value | ^ self withoutEntities: value ] ].
	^ nil
]

{ #category : 'private' }
HTML5ArticleFacts >> isEscapeIn: aString at: anIndex [
	"Answer whether the ampersand here starts one of the escapes that programs write. A name such as `&nbsp;` can be what a text is about."

	^ #( '#' 'amp;' 'lt;' 'gt;' 'quot;' 'apos;' ) anySatisfy: [ :each | aString includesSubstring: each at: anIndex + 1 ]
]

{ #category : 'private' }
HTML5ArticleFacts >> keysOf: aMeta [
	"Answer the names of what the element says."

	| keys |
	keys := OrderedCollection new.
	(aMeta attributeAt: 'property') ifNotNil: [ :property | keys addAll: (self keysOfProperty: property) ].
	(aMeta attributeAt: 'name') ifNotNil: [ :name | keys addAll: (self keysOfName: name) ].
	(aMeta attributeAt: 'http-equiv') ifNotNil: [ :name | keys add: 'http ' , (HTML5Characters lowercase: name) ].
	^ keys
]

{ #category : 'private' }
HTML5ArticleFacts >> keysOfName: aString [
	"The name `dc.title` is the same as `dc:title`. What Open Graph says about an article is only right as a property: as a name it is often an old author."

	| key |
	key := (HTML5Characters lowercase: aString)
		       select: [ :each | (HTML5Characters whitespace includes: each) not ]
		       thenCollect: [ :each |
				       each == $.
					       ifTrue: [ $: ]
					       ifFalse: [ each ] ].
	^ (key beginsWith: 'article:')
		  ifTrue: [ #(  ) ]
		  ifFalse: [ { key } ]
]

{ #category : 'private' }
HTML5ArticleFacts >> keysOfProperty: aString [
	"A property can have more than one name. Some sites write `og:article:author` for `article:author`."

	^ ((HTML5Characters lowercase: aString) substrings: HTML5Characters whitespace) collect: [ :each |
			  each = 'author'
				  ifTrue: [ 'property author' ]
				  ifFalse: [
						  (each beginsWith: 'og:article:')
							  ifTrue: [ each allButFirst: 3 ]
							  ifFalse: [ each ] ] ]
]

{ #category : 'accessing' }
HTML5ArticleFacts >> language [
	"Open Graph writes `en_US` for `en-US`."

	| root language |
	root := document rootElement.
	#( 'lang' 'xml:lang' ) do: [ :each | (root attributeAt: each) ifNotNil: [ :value | value isEmpty ifFalse: [ ^ value ] ] ].
	language := metas
		            at: 'http content-language'
		            ifAbsent: [ self first: linkedData language orMeta: #( 'dc:language' 'dcterms:language' 'og:locale' ) ].
	^ language ifNotNil: [ (language copyUpTo: $,) copyReplaceAll: '_' with: '-' ]
]

{ #category : 'private' }
HTML5ArticleFacts >> longTitle [
	"The name of the site can be at one end of it."

	^ (self
		   first: self titleOfLinkedData
		   orMeta:
			   #( 'dc:title' 'dcterm:title' 'dcterms:title' 'og:title' 'weibo:article:title' 'weibo:webpage:title' 'title' 'twitter:title'
			      'parsely-title' )) ifNil: [ (HTML5ArticleTitle of: document) title ]
]

{ #category : 'accessing' }
HTML5ArticleFacts >> picture [
	"Answer an address as the page writes it, or nil."

	^ self
		  first: linkedData picture
		  orMeta: #( 'og:image' 'og:image:url' 'og:image:secure_url' 'twitter:image' 'twitter:image:src' 'link image_src' )
]

{ #category : 'accessing' }
HTML5ArticleFacts >> published [
	"Answer the date as the page writes it, or nil."

	^ (self
		   first: linkedData published
		   orMeta:
			   #( 'article:published_time' 'parsely-pub-date' 'og:published_time' 'dc:date' 'dc:date:issued' 'dcterms:date' 'dcterms:issued'
			      'dcterms:created' 'date' 'pubdate' 'publishdate' )) ifNil: [ self publishedInText ]
]

{ #category : 'private' }
HTML5ArticleFacts >> publishedInText [
	"The first element that says it has the date of the article is the best. Without it, the first time in the page is taken."

	| sure others |
	sure := OrderedCollection new.
	others := OrderedCollection new.
	document elementsDo: [ :each |
			((each attributeAt: 'itemprop') = 'datePublished' or: [ (each isHTMLNamed: #time) and: [ each includesAttribute: 'pubdate' ] ])
				ifTrue: [ sure addLast: each ]
				ifFalse: [ (each isHTMLNamed: #time) ifTrue: [ others addLast: each ] ] ].
	sure , others do: [ :each |
			#( 'datetime' 'content' ) do: [ :name |
				(each attributeAt: name) ifNotNil: [ :value | value trimBoth ifNotEmpty: [ :date | ^ date ] ] ] ].
	^ nil
]

{ #category : 'private' }
HTML5ArticleFacts >> readMeta: aMeta [

	| content |
	content := HTML5ArticleText oneLine: ((aMeta attributeAt: 'content') ifNil: [ ^ self ]).
	content isEmpty ifTrue: [ ^ self ].
	(self keysOf: aMeta) do: [ :key | metas at: key put: content ]
]

{ #category : 'private' }
HTML5ArticleFacts >> readMetas [
	"When a page says a thing twice, the last one counts. Of the links with a picture it is the first."

	document elementsDo: [ :each |
			(each isHTMLNamed: #meta) ifTrue: [ self readMeta: each ].
			((each isHTMLNamed: #link) and: [ (each attributeAt: 'rel') = 'image_src' ]) ifTrue: [
				(each attributeAt: 'href') ifNotNil: [ :address | metas at: 'link image_src' ifAbsentPut: [ address ] ] ] ]
]

{ #category : 'accessing' }
HTML5ArticleFacts >> siteName [

	^ self first: linkedData siteName orMeta: #( 'og:site_name' )
]

{ #category : 'accessing' }
HTML5ArticleFacts >> summary [

	^ self
		  first: linkedData summary
		  orMeta: #( 'dc:description' 'dcterm:description' 'dcterms:description' 'og:description' 'weibo:article:description'
			     'weibo:webpage:description' 'description' 'twitter:description' )
]

{ #category : 'accessing' }
HTML5ArticleFacts >> title [
	"Answer a string, which is empty when the page has no title."

	^ title ifNil: [ title := self withoutSiteName: self longTitle ]
]

{ #category : 'private' }
HTML5ArticleFacts >> titleOfLinkedData [
	"Some sites give their own name as that of the article. The title of the page then says which one is right."

	| titles page |
	titles := linkedData titles.
	titles isEmpty ifTrue: [ ^ nil ].
	titles size = 1 ifTrue: [ ^ titles first ].
	page := (HTML5ArticleTitle of: document) title.
	^ titles detect: [ :each | (HTML5ArticleWords of: each) areRepeatedIn: page ] ifNone: [ titles first ]
]

{ #category : 'private' }
HTML5ArticleFacts >> withoutEntities: aString [
	"Many sites escape their texts twice, so that `&amp;` is left after the page was parsed."

	| text |
	(aString includes: $&) ifFalse: [ ^ aString ].
	text := String streamContents: [ :stream |
			        aString doWithIndex: [ :each :index |
					        each == $<
						        ifTrue: [ stream nextPutAll: '&lt;' ]
						        ifFalse: [ stream nextPut: each ].
					        (each == $& and: [ (self isEscapeIn: aString at: index) not ]) ifTrue: [ stream nextPutAll: 'amp;' ] ] ].
	^ (HTML5Parser parseFragment: text in: 'div') text
]

{ #category : 'private' }
HTML5ArticleFacts >> withoutSiteName: aString [

	^ self siteName ifNil: [ aString ] ifNotNil: [ :name | HTML5ArticleTitle cut: name from: aString ]
]
