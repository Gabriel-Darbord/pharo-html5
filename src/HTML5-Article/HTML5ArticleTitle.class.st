"
I take the title of the article out of the title of the page, which often has the name of the site too.

```smalltalk
(HTML5ArticleTitle of: (HTML5Parser parse: '<title>How to bake bread at home | The Kitchen</title>')) title. ""'How to bake bread at home'""
(HTML5ArticleTitle of: (HTML5Parser parse: '<title>Bread | The Kitchen</title>')) title. ""'Bread | The Kitchen'""
```

The part after the last separator goes, such as `|`, `-` or `>` with spaces around it. When less than three words are left, the part before the first separator goes instead. Without a separator, a colon can be one, but not when a heading has the whole title. A title that is very short or very long gives way to the only `h1` of the page.

When all this leaves four words or less, I do not trust it and answer the whole title of the page.
"
Class {
	#name : 'HTML5ArticleTitle',
	#superclass : 'Object',
	#instVars : [
		'document',
		'original',
		'title'
	],
	#category : 'HTML5-Article-Facts',
	#package : 'HTML5-Article',
	#tag : 'Facts'
}

{ #category : 'converting' }
HTML5ArticleTitle class >> cut: aName from: aTitle [
	"Answer the title without the name of the site at one of its ends, with the separator between them."

	| room |
	room := aTitle size - aName size - 3.
	room > 0 ifFalse: [ ^ aTitle ].
	((aTitle last: aName size) sameAs: aName) ifTrue: [
		(self isSeparator: (aTitle copyFrom: room + 1 to: room + 3)) ifTrue: [ ^ (aTitle first: room) trimBoth ] ].
	((aTitle first: aName size) sameAs: aName) ifTrue: [
		(self isSeparator: (aTitle copyFrom: aName size + 1 to: aName size + 3)) ifTrue: [ ^ (aTitle last: room) trimBoth ] ].
	^ aTitle
]

{ #category : 'testing' }
HTML5ArticleTitle class >> isSeparator: aString [
	"Answer whether this is a sign with a space on both sides."

	^ aString first == Character space and: [ aString last == Character space and: [ '|-–—\/>»·•:' includes: aString second ] ]
]

{ #category : 'instance creation' }
HTML5ArticleTitle class >> of: aDocument [

	^ self new
		  document: aDocument;
		  yourself
]

{ #category : 'initialization' }
HTML5ArticleTitle >> document: aDocument [

	document := aDocument.
	original := HTML5ArticleText oneLine: aDocument title
]

{ #category : 'private' }
HTML5ArticleTitle >> findTitle [

	| places short hasPath |
	places := self separatorsIn: original.
	short := places isEmpty
		         ifTrue: [
				         (original includesSubstring: ': ')
					         ifTrue: [ self partAfterColon ]
					         ifFalse: [ self headingOrTitle ] ]
		         ifFalse: [ self partWithoutSite: places ].
	short := HTML5ArticleText oneLine: short.
	(self wordsIn: short) > 4 ifTrue: [ ^ short ].
	hasPath := places anySatisfy: [ :each | '\/>»' includes: (original at: each) ].
	^ (hasPath and: [ (self wordsIn: short) = ((self wordsIn: original) - (places size * 2) - 1) ])
		  ifTrue: [ short ]
		  ifFalse: [ original ]
]

{ #category : 'private' }
HTML5ArticleTitle >> headingOrTitle [

	| headings |
	(original size between: 15 and: 150) ifTrue: [ ^ original ].
	headings := self headings: #( h1 ).
	^ headings size = 1
		  ifTrue: [ headings first ]
		  ifFalse: [ original ]
]

{ #category : 'private' }
HTML5ArticleTitle >> headings: anArray [
	"Answer the text of each heading. One that is in another one is a part of it."

	| node |
	^ Array streamContents: [ :stream |
			  node := document firstChild.
			  [ node isNil ] whileFalse: [
					  (node isElement and: [ node isHTML and: [ anArray includes: node name ] ])
						  ifTrue: [
								  stream nextPut: (HTML5ArticleText oneLine: node text).
								  node := node nextNodeAfterMyTreeInside: document ]
						  ifFalse: [ node := node nextNodeInside: document ] ] ]
]

{ #category : 'private' }
HTML5ArticleTitle >> isSeparator: aCharacter [

	^ '|-–—\/>»' includes: aCharacter
]

{ #category : 'private' }
HTML5ArticleTitle >> partAfterColon [
	"Many words before the first colon are more than the name of a site."

	| part |
	(self headings: #( h1 h2 )) detect: [ :each | each = original ] ifFound: [ :each | ^ each ].
	part := original allButFirst: (original lastIndexOf: $:).
	(self wordsIn: part) < 3 ifTrue: [ ^ original allButFirst: (original indexOf: $:) ].
	^ (self wordsIn: (original copyUpTo: $:)) > 5
		  ifTrue: [ original ]
		  ifFalse: [ part ]
]

{ #category : 'private' }
HTML5ArticleTitle >> partWithoutSite: anArray [

	| part |
	part := original first: anArray last - 2.
	(self wordsIn: part) < 3 ifFalse: [ ^ part ].
	^ original allButFirst: (original findFirst: [ :each | self isSeparator: each ])
]

{ #category : 'private' }
HTML5ArticleTitle >> separatorsIn: aString [
	"Answer the places of the separators that have a space on both sides."

	| last |
	last := 0.
	^ (2 to: aString size - 1) select: [ :index |
			  | isSeparator |
			  isSeparator := (self isSeparator: (aString at: index)) and: [
				                 (aString at: index - 1) == Character space and: [
					                 (aString at: index + 1) == Character space and: [ index - 1 > last ] ] ].
			  isSeparator ifTrue: [ last := index + 1 ].
			  isSeparator ]
]

{ #category : 'accessing' }
HTML5ArticleTitle >> title [

	^ title ifNil: [ title := self findTitle ]
]

{ #category : 'private' }
HTML5ArticleTitle >> wordsIn: aString [
	"A space at the start counts for a word, because it is there when something was cut off."

	^ (aString occurrencesOf: Character space) + 1
]
