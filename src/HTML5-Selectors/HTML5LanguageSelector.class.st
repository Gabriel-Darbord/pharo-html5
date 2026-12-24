"
I am `:lang()`: I match an element by the language of its text. The page says it with the attribute `lang` of the element or of an ancestor, or with a `meta` element.

```smalltalk
((HTML5Parser parse: '<p lang=en-GB>1<p lang=fr>2') querySelector: ':lang(en)') text. ""'1'""
```
"
Class {
	#name : 'HTML5LanguageSelector',
	#superclass : 'HTML5PseudoClassSelector',
	#instVars : [
		'ranges'
	],
	#category : 'HTML5-Selectors-Pseudo-classes',
	#package : 'HTML5-Selectors',
	#tag : 'Pseudo-classes'
}

{ #category : 'private' }
HTML5LanguageSelector class >> ranges: anArray [

	^ (self named: 'lang')
		  ranges: anArray;
		  yourself
]

{ #category : 'private - matching' }
HTML5LanguageSelector >> matches: anElement in: aSearch [

	| language subtags |
	language := aSearch states languageOf: anElement.
	subtags := self subtagsOf: language.
	^ ranges anySatisfy: [ :each |
			  (each key isEmpty or: [ language isEmpty ])
				  ifTrue: [ each key isEmpty and: [ language isEmpty ] ]
				  ifFalse: [ self range: (self subtagsOf: each key) matches: subtags ] ]
]

{ #category : 'printing' }
HTML5LanguageSelector >> printArgumentOn: aStream [

	ranges
		do: [ :each |
				each value
					ifTrue: [ self class printString: each key on: aStream ]
					ifFalse: [ self class printIdentifier: each key on: aStream ] ]
		separatedBy: [ aStream nextPutAll: ', ' ]
]

{ #category : 'private' }
HTML5LanguageSelector >> range: wanted matches: actual [
	"This is the extended filtering of RFC 4647: en-GB matches en-Latn-GB, and *-CH matches de-CH. It can go over a part of the language, but not over one of a single letter, such as the x of fr-x-old."

	| index |
	(wanted isNil or: [ actual isNil ]) ifTrue: [ ^ false ].
	(wanted first = '*' or: [ wanted first = actual first ]) ifFalse: [ ^ false ].
	index := 2.
	wanted allButFirstDo: [ :each |
			each = '*' ifFalse: [
					[
						index > actual size ifTrue: [ ^ false ].
						(actual at: index) = each ] whileFalse: [
							(actual at: index) size = 1 ifTrue: [ ^ false ].
							index := index + 1 ].
					index := index + 1 ] ].
	^ true
]

{ #category : 'initialization' }
HTML5LanguageSelector >> ranges: anArray [
	"Each is a text, with true when it was in quotes."

	ranges := anArray
]

{ #category : 'private' }
HTML5LanguageSelector >> subtagsOf: aString [
	"Answer the parts of a language in small letters, or nil when it is none: a part has 1 to 8 letters or digits."

	| parts |
	parts := $- split: (HTML5Characters lowercase: aString).
	^ (parts allSatisfy: [ :part |
			   (part size between: 1 and: 8) and: [
				   part = '*' or: [ part allSatisfy: [ :each | (each between: $a and: $z) or: [ each between: $0 and: $9 ] ] ] ] ]) ifTrue: [
		  parts ]
]
