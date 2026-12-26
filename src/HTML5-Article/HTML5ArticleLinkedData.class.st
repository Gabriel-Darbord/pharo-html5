"
I read what a page says about its article in JSON-LD, with the words of schema.org.

```smalltalk
| page data |
page := HTML5Parser parse: '<script type=application/ld+json>{""@context"": ""https://schema.org"", ""@type"": ""NewsArticle"",
	""headline"": ""Snow"", ""author"": [{""name"": ""Ada""}, {""name"": ""Bo""}]}</script>'.
data := HTML5ArticleLinkedData in: page.
data author. ""'Ada, Bo'""
data titles. ""#('Snow')""
data siteName. ""nil""
```

The first script with an article is the one that counts. The article can be the whole object, one in a list, or one in `@graph`. All that I answer is nil when the page does not have it, and a script that is not valid JSON says nothing.
"
Class {
	#name : 'HTML5ArticleLinkedData',
	#superclass : 'Object',
	#instVars : [
		'article'
	],
	#category : 'HTML5-Article-Facts',
	#package : 'HTML5-Article',
	#tag : 'Facts'
}

{ #category : 'instance creation' }
HTML5ArticleLinkedData class >> in: aDocument [

	^ self new
		  readFrom: aDocument;
		  yourself
]

{ #category : 'private' }
HTML5ArticleLinkedData >> articleAmong: anObject [
	"Answer the first article of a list, or nil. A page can write something else than a list."

	anObject isArray ifFalse: [ ^ nil ].
	^ anObject detect: [ :each | self isArticle: each ] ifNone: [ nil ]
]

{ #category : 'private' }
HTML5ArticleLinkedData >> articleIn: anObject [
	"Answer the object with the facts, or nil."

	| object |
	object := anObject isArray
		          ifTrue: [ self articleAmong: anObject ]
		          ifFalse: [ anObject ].
	(object isDictionary and: [ self isAboutSchema: (object at: '@context' ifAbsent: [ nil ]) ]) ifFalse: [ ^ nil ].
	(object includesKey: '@type') ifFalse: [ ^ self articleAmong: (object at: '@graph' ifAbsent: [ #(  ) ]) ].
	^ self articleAmong: { object }
]

{ #category : 'accessing' }
HTML5ArticleLinkedData >> author [
	"Answer the names of all the authors. Some pages write a name alone in place of an object."

	| value names |
	value := article at: 'author' ifAbsent: [ ^ nil ].
	names := (value isArray
		          ifTrue: [ value ]
		          ifFalse: [ { value } ]) collect: [ :each | self textOf: each orAt: 'name' ] thenReject: [ :each | each isNil ].
	^ names isEmpty
		  ifTrue: [ nil ]
		  ifFalse: [ ', ' join: names ]
]

{ #category : 'initialization' }
HTML5ArticleLinkedData >> initialize [

	super initialize.
	article := Dictionary new
]

{ #category : 'private' }
HTML5ArticleLinkedData >> isAboutSchema: aContext [

	| address |
	address := aContext isDictionary
		           ifTrue: [ aContext at: '@vocab' ifAbsent: [ nil ] ]
		           ifFalse: [ aContext ].
	^ address isString and: [ #( 'http://schema.org' 'https://schema.org' ) includes: (address withoutSuffix: '/') ]
]

{ #category : 'private' }
HTML5ArticleLinkedData >> isArticle: anObject [
	"An object can have more than one type."

	| type |
	anObject isDictionary ifFalse: [ ^ false ].
	type := anObject at: '@type' ifAbsent: [ ^ false ].
	^ (type isArray
		   ifTrue: [ type ]
		   ifFalse: [ { type } ]) anySatisfy: [ :each | each isString and: [ self isArticleType: each ] ]
]

{ #category : 'private' }
HTML5ArticleLinkedData >> isArticleType: aString [

	^ (aString beginsWith: 'Article') or: [
			  #( 'NewsArticle' 'AdvertiserContentArticle' 'Report' 'SatiricalArticle' 'ScholarlyArticle' 'SocialMediaPosting'
			     'BlogPosting' 'LiveBlogPosting' 'DiscussionForumPosting' 'TechArticle' 'APIReference' ) anySatisfy: [ :each |
				  aString includesSubstring: each ] ]
]

{ #category : 'accessing' }
HTML5ArticleLinkedData >> language [

	^ self textAt: 'inLanguage'
]

{ #category : 'accessing' }
HTML5ArticleLinkedData >> picture [
	"Answer the address of the first image. It is written as a text or as an object."

	| value |
	value := article at: 'image' ifAbsent: [ ^ nil ].
	(value isArray and: [ value isNotEmpty ]) ifTrue: [ value := value first ].
	^ self textOf: value orAt: 'url'
]

{ #category : 'accessing' }
HTML5ArticleLinkedData >> published [

	^ self textAt: 'datePublished'
]

{ #category : 'reading' }
HTML5ArticleLinkedData >> readFrom: aDocument [

	aDocument elementsDo: [ :each |
			((each isHTMLNamed: #script) and: [ (each attributeAt: 'type') = 'application/ld+json' ]) ifTrue: [
				(self articleIn: (self valueOf: each text)) ifNotNil: [ :found | ^ article := found ] ] ]
]

{ #category : 'accessing' }
HTML5ArticleLinkedData >> siteName [

	^ self textAt: 'name' in: (article at: 'publisher' ifAbsent: [ nil ])
]

{ #category : 'accessing' }
HTML5ArticleLinkedData >> summary [

	^ self textAt: 'description'
]

{ #category : 'private' }
HTML5ArticleLinkedData >> textAt: aString [

	^ self textAt: aString in: article
]

{ #category : 'private' }
HTML5ArticleLinkedData >> textAt: aString in: anObject [
	"Answer nil when there is no text."

	| value |
	anObject isDictionary ifFalse: [ ^ nil ].
	value := anObject at: aString ifAbsent: [ ^ nil ].
	value isString ifFalse: [ ^ nil ].
	value := HTML5ArticleText oneLine: value.
	^ value isEmpty
		  ifTrue: [ nil ]
		  ifFalse: [ value ]
]

{ #category : 'private' }
HTML5ArticleLinkedData >> textOf: aValue orAt: aString [
	"Answer the value when it is a text, or that text in it."

	^ self textAt: aString in: (aValue isString
			   ifTrue: [ Dictionary with: aString -> aValue ]
			   ifFalse: [ aValue ])
]

{ #category : 'accessing' }
HTML5ArticleLinkedData >> titles [
	"Answer the name and the headline, without those that are not there. Some sites give their own name as that of the article."

	^ {
		  (self textAt: 'name').
		  (self textAt: 'headline') } reject: [ :each | each isNil ]
]

{ #category : 'private' }
HTML5ArticleLinkedData >> valueOf: aString [
	"Old pages put the marks of a CDATA section around a script."

	| text |
	text := aString trimBoth.
	text := (text withoutPrefix: '<![CDATA[') withoutSuffix: ']]>'.
	^ HTML5ArticleJSON read: text ifInvalid: [ nil ]
]
