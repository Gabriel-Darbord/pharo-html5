"
I am a text in the copy of a page that the search of an article works on. I count my characters once, the first time that somebody asks.

```smalltalk
| text |
text := HTML5ArticleText with: ' One,  two '.
text textLength. ""8""
text spaceBefore. ""1""
text commas. ""1""
(HTML5ArticleText with: '  ') isBlank. ""true""
```
"
Class {
	#name : 'HTML5ArticleText',
	#superclass : 'HTML5Text',
	#instVars : [
		'textLength',
		'spaceBefore',
		'spaceAfter',
		'commas',
		'plainCommas'
	],
	#category : 'HTML5-Article-Tree',
	#package : 'HTML5-Article',
	#tag : 'Tree'
}

{ #category : 'testing' }
HTML5ArticleText class >> isComma: aCharacter [
	"Answer whether this is a comma of one of the scripts of the world. All of them say that a text has long sentences."

	| code |
	code := aCharacter asInteger.
	code < 128 ifTrue: [ ^ code = 44 ].
	^ code >= 16r60C and: [ #( 16r60C 16r2E32 16r2E34 16r2E41 16r3001 16rFE10 16rFE11 16rFE50 16rFF0C ) includes: code ]
]

{ #category : 'testing' }
HTML5ArticleText class >> isSpace: aCharacter [
	"Answer whether this is white space in JavaScript, which has more than that of HTML: a no-break space is one."

	| code |
	code := aCharacter asInteger.
	code < 128 ifTrue: [ ^ code = 32 or: [ code between: 9 and: 13 ] ].
	^ code = 160 or: [
			  code >= 16r1680 and: [
				  (code between: 16r2000 and: 16r200A) or: [ #( 16r1680 16r2028 16r2029 16r202F 16r205F 16r3000 16rFEFF ) includes: code ] ] ]
]

{ #category : 'testing' }
HTML5ArticleText class >> isWord: aCharacter [
	"Answer whether this is a character of Chinese or Japanese, which have no spaces and say a word or a syllable with each."

	| code |
	code := aCharacter asInteger.
	code < 16r3040 ifTrue: [ ^ false ].
	^ (code between: 16r3040 and: 16r30FF) or: [
		  (code between: 16r3400 and: 16r9FFF) or: [ (code between: 16rF900 and: 16rFAFF) or: [ code between: 16r20000 and: 16r3FFFF ] ] ]
]

{ #category : 'converting' }
HTML5ArticleText class >> oneLine: aString [
	"Answer the string without white space at its ends, and with one space for each other run of it."

	^ String new: aString size streamContents: [ :stream |
			  | isAfterSpace |
			  isAfterSpace := false.
			  aString do: [ :each |
					  (self isSpace: each)
						  ifTrue: [ isAfterSpace := true ]
						  ifFalse: [
								  (isAfterSpace and: [ stream position > 0 ]) ifTrue: [ stream space ].
								  isAfterSpace := false.
								  stream nextPut: each ] ] ]
]

{ #category : 'private' }
HTML5ArticleText >> addTo: aMeasure [

	aMeasure addText: self
]

{ #category : 'accessing' }
HTML5ArticleText >> commas [
	"Answer the number of commas of all scripts."

	textLength ifNil: [ self count ].
	^ commas
]

{ #category : 'private' }
HTML5ArticleText >> count [
	"A run of white space between two words counts for one."

	| space |
	spaceBefore := textLength := commas := plainCommas := space := 0.
	self data do: [ :each |
			(self class isSpace: each)
				ifTrue: [ space := space + 1 ]
				ifFalse: [
						space > 0 ifTrue: [
								textLength = 0
									ifTrue: [ spaceBefore := space ]
									ifFalse: [ textLength := textLength + 1 ].
								space := 0 ].
						textLength := textLength + 1.
						(self class isComma: each) ifTrue: [
								commas := commas + 1.
								each == $, ifTrue: [ plainCommas := plainCommas + 1 ] ] ] ].
	textLength = 0
		ifTrue: [
				spaceBefore := space.
				spaceAfter := 0 ]
		ifFalse: [ spaceAfter := space ]
]

{ #category : 'accessing' }
HTML5ArticleText >> data: aString [

	super data: aString.
	textLength := nil
]

{ #category : 'testing' }
HTML5ArticleText >> isBlank [

	^ self textLength = 0
]

{ #category : 'testing' }
HTML5ArticleText >> isPhrasing [

	^ true
]

{ #category : 'testing' }
HTML5ArticleText >> isSpace [
	"Answer whether I am nothing but room between two things."

	^ self isBlank
]

{ #category : 'testing' }
HTML5ArticleText >> isWord [
	"Answer whether I have text to read."

	^ self isBlank not
]

{ #category : 'accessing' }
HTML5ArticleText >> plainCommas [
	"Answer the number of commas of ASCII."

	textLength ifNil: [ self count ].
	^ plainCommas
]

{ #category : 'accessing' }
HTML5ArticleText >> shortText [
	"Answer my characters on one line. An `HTML5ArticleMeasure` asks for them when they are few."

	^ self class oneLine: self data
]

{ #category : 'accessing' }
HTML5ArticleText >> spaceAfter [

	textLength ifNil: [ self count ].
	^ spaceAfter
]

{ #category : 'accessing' }
HTML5ArticleText >> spaceBefore [
	"Answer how much white space comes first. For a blank text it is all of it."

	textLength ifNil: [ self count ].
	^ spaceBefore
]

{ #category : 'accessing' }
HTML5ArticleText >> textLength [
	"Answer the length without white space at the ends, and with one character for each other run of it."

	textLength ifNil: [ self count ].
	^ textLength
]
