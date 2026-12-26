"
I know what the class and the id of an element say about it. People give the parts of a page names such as `sidebar`, `comments` or `article-body`.

```smalltalk
| names menu text |
names := HTML5ArticleNames new.
menu := (HTML5Parser parse: '<div class=side-menu>') body firstChild.
text := (HTML5Parser parse: '<div class=article-body>') body firstChild.
names isUnlikely: (HTML5ArticleElement copyOf: menu). ""true""
names isUnlikely: (HTML5ArticleElement copyOf: text). ""false""
names weightOf: (HTML5ArticleElement copyOf: text). ""25""
```

A word counts wherever it is in the name, and capital letters do not matter. The words are in the protocol `words`. They are those of Readability and the ones for footnotes, and all are English: a page with names in another language is judged by its text.

For footnotes I read the whole name, because an element with an article can say that it has some: `footnotes` and `post-footnotes` are footnotes, and `has-footnotes` is not.

I remember the answer for each name, because a page uses the same ones again and again.
"
Class {
	#name : 'HTML5ArticleNames',
	#superclass : 'Object',
	#instVars : [
		'unlikely',
		'promising',
		'weights',
		'footnotes'
	],
	#category : 'HTML5-Article-Steps',
	#package : 'HTML5-Article',
	#tag : 'Steps'
}

{ #category : 'words' }
HTML5ArticleNames >> authorWords [

	^ #( 'byline' 'author' 'dateline' 'writtenby' 'p-author' )
]

{ #category : 'words' }
HTML5ArticleNames >> badWords [

	^ #( '-ad-' 'hidden' 'banner' 'combx' 'comment' 'com-' 'contact' 'footer' 'gdpr' 'masthead' 'media' 'meta' 'outbrain' 'promo'
	     'related' 'scroll' 'share' 'shoutbox' 'sidebar' 'skyscraper' 'sponsor' 'shopping' 'tags' 'widget' )
]

{ #category : 'private' }
HTML5ArticleNames >> classOf: anElement [
	"The class of a drawing or of a formula says nothing about an article."

	^ (anElement isHTML ifTrue: [ anElement attributeAt: 'class' ]) ifNil: [ '' ]
]

{ #category : 'private' }
HTML5ArticleNames >> do: anElement haveAnyOf: anArray [

	^ (self does: (self classOf: anElement) haveAnyOf: anArray) or: [ self does: (self idOf: anElement) haveAnyOf: anArray ]
]

{ #category : 'private' }
HTML5ArticleNames >> does: aString haveAnyOf: anArray [

	| name |
	aString isEmpty ifTrue: [ ^ false ].
	name := HTML5Characters lowercase: aString.
	^ anArray anySatisfy: [ :each | name includesSubstring: each ]
]

{ #category : 'words' }
HTML5ArticleNames >> footnoteBoxWords [
	"What can come after the word for a footnote in the name of an element that has nothing else in it."

	^ #( 'area' 'block' 'body' 'box' 'container' 'content' 'contents' 'definition' 'definitions' 'entry' 'group' 'holder' 'inner'
	     'item' 'items' 'list' 'note' 'notes' 'section' 'text' 'wrap' 'wrapper' )
]

{ #category : 'words' }
HTML5ArticleNames >> footnoteOwnerWords [
	"One of these before the word for a footnote says that the element has more than footnotes, or none."

	^ #( 'and' 'enable' 'has' 'have' 'hide' 'no' 'or' 'show' 'support' 'supports' 'with' 'without' )
]

{ #category : 'words' }
HTML5ArticleNames >> footnoteWords [

	^ #( 'footnote' 'footnotes' 'endnote' 'endnotes' )
]

{ #category : 'words' }
HTML5ArticleNames >> goodWords [

	^ #( 'article' 'body' 'content' 'entry' 'hentry' 'h-entry' 'main' 'page' 'pagination' 'post' 'text' 'blog' 'story' )
]

{ #category : 'private' }
HTML5ArticleNames >> idOf: anElement [

	^ anElement id ifNil: [ '' ]
]

{ #category : 'initialization' }
HTML5ArticleNames >> initialize [

	super initialize.
	unlikely := Dictionary new.
	promising := Dictionary new.
	weights := Dictionary new.
	footnotes := Dictionary new
]

{ #category : 'testing' }
HTML5ArticleNames >> isAboutAuthor: anElement [
	"Answer whether the element says that it has the name of the author."

	| property |
	(anElement attributeAt: 'rel') = 'author' ifTrue: [ ^ true ].
	property := anElement attributeAt: 'itemprop'.
	(property isNotNil and: [ property includesSubstring: 'author' ]) ifTrue: [ ^ true ].
	^ self do: anElement haveAnyOf: self authorWords
]

{ #category : 'testing' }
HTML5ArticleNames >> isAboutFootnotes: anElement [
	"Answer whether the element says that it is a footnote or a list of them. A link to one has such a name too, but it is no block."

	(anElement isHTML and: [ #( aside div footer section ol ul dl li p table ) includes: anElement name ]) ifFalse: [ ^ false ].
	^ #( 'role' 'class' 'id' 'epub:type' ) anySatisfy: [ :each |
		  (anElement attributeAt: each) ifNil: [ false ] ifNotNil: [ :name | self isFootnoteName: name ] ]
]

{ #category : 'testing' }
HTML5ArticleNames >> isAboutSharing: anElement [
	"Answer whether the element is made of buttons that send the page to others."

	^ (self isSharingName: (self classOf: anElement)) or: [ self isSharingName: (self idOf: anElement) ]
]

{ #category : 'private' }
HTML5ArticleNames >> isFootnoteName: aString [

	^ footnotes at: aString ifAbsentPut: [
			  (aString includesSubstring: 'note' caseSensitive: false) and: [
				  aString substrings anySatisfy: [ :each | self isFootnoteWord: each ] ] ]
]

{ #category : 'private' }
HTML5ArticleNames >> isFootnoteWord: aString [
	"`footnotes`, `post-footnotes` and `FootnoteList` are names of footnotes. `has-footnotes`, `text-and-footnotes` and `footnotes-enabled` are names of something else."

	| parts index |
	parts := self partsOf: aString.
	index := parts findFirst: [ :each | self footnoteWords includes: each ].
	index = 0 ifTrue: [ ^ false ].
	((parts first: index - 1) includesAny: self footnoteOwnerWords) ifTrue: [ ^ false ].
	^ (parts allButFirst: index) allSatisfy: [ :each |
		  each size = 1 or: [ (self footnoteBoxWords includes: each) or: [ each anySatisfy: [ :character | character isDigit ] ] ] ]
]

{ #category : 'private' }
HTML5ArticleNames >> isHid: aString [
	"Many words have these three letters in them, so they count only as a word."

	^ (aString includesSubstring: 'hid' caseSensitive: false) and: [
		  (aString substrings: ' ') anySatisfy: [ :each | each sameAs: 'hid' ] ]
]

{ #category : 'private' }
HTML5ArticleNames >> isPromisingName: aString [

	^ promising at: aString ifAbsentPut: [ self does: aString haveAnyOf: self promisingWords ]
]

{ #category : 'private' }
HTML5ArticleNames >> isSharingName: aString [

	(aString includesSubstring: 'share' caseSensitive: false) ifFalse: [ ^ false ].
	^ ((HTML5Characters lowercase: aString) collect: [ :each |
			   (each asInteger < 128 and: [ each isAlphaNumeric ])
				   ifTrue: [ each ]
				   ifFalse: [ Character space ] ]) substrings includesAny: #( 'share' 'sharedaddy' )
]

{ #category : 'testing' }
HTML5ArticleNames >> isUnlikely: anElement [
	"Answer whether the names say that this is not a part of an article, and none of them says that it may be."

	| class id |
	class := self classOf: anElement.
	id := self idOf: anElement.
	^ ((self isUnlikelyName: class) or: [ self isUnlikelyName: id ]) and: [
		  ((self isPromisingName: class) or: [ self isPromisingName: id ]) not ]
]

{ #category : 'private' }
HTML5ArticleNames >> isUnlikelyName: aString [

	^ unlikely at: aString ifAbsentPut: [ self does: aString haveAnyOf: self unlikelyWords ]
]

{ #category : 'private' }
HTML5ArticleNames >> partsOf: aString [
	"Answer the words of a name in small letters. A capital letter after a small one starts a word."

	| wasSmall |
	wasSmall := false.
	^ (String streamContents: [ :stream |
			   aString do: [ :each |
					   (wasSmall and: [ each isUppercase ]) ifTrue: [ stream space ].
					   wasSmall := each isLowercase.
					   stream nextPut: (each isAlphaNumeric
							    ifTrue: [ each asLowercase ]
							    ifFalse: [ Character space ]) ] ]) substrings
]

{ #category : 'words' }
HTML5ArticleNames >> promisingWords [

	^ #( 'and' 'article' 'body' 'column' 'content' 'main' 'mathjax' 'shadow' )
]

{ #category : 'words' }
HTML5ArticleNames >> unlikelyWords [

	^ #( '-ad-' 'ai2html' 'banner' 'breadcrumbs' 'combx' 'comment' 'community' 'cover-wrap' 'disqus' 'extra' 'footer' 'gdpr' 'header'
	     'legends' 'menu' 'related' 'remark' 'replies' 'rss' 'shoutbox' 'sidebar' 'skyscraper' 'social' 'sponsor' 'supplemental'
	     'ad-break' 'agegate' 'pagination' 'pager' 'popup' 'yom-remote' )
]

{ #category : 'accessing' }
HTML5ArticleNames >> weightOf: anElement [
	"Answer the points for the names: 25 for a good class or id, -25 for a bad one, and 0 for one that is both or neither."

	^ (self weightOfName: (self classOf: anElement)) + (self weightOfName: (self idOf: anElement))
]

{ #category : 'private' }
HTML5ArticleNames >> weightOfName: aString [

	^ weights at: aString ifAbsentPut: [
			  ((self does: aString haveAnyOf: self goodWords)
				   ifTrue: [ 25 ]
				   ifFalse: [ 0 ]) - (((self does: aString haveAnyOf: self badWords) or: [ self isHid: aString ])
				   ifTrue: [ 25 ]
				   ifFalse: [ 0 ]) ]
]
