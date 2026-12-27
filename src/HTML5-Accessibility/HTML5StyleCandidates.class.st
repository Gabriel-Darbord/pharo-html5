"
I am all declarations of one property for one element, the strongest first. HTML5Styles asks me only when the strongest has the value `revert` or `revert-layer`, because then a weaker one counts.

```smalltalk
| candidates block none back |
none := (HTML5StyleReader new readDeclarations: 'display: none') first.
block := (HTML5StyleReader new readDeclarations: 'display: block') first.
back := (HTML5StyleReader new readDeclarations: 'display: revert-layer') first.
candidates := HTML5StyleCandidates on: {
	              (#( 1 1 1 1 ) -> none).
	              (#( 1 2 1 2 ) -> block).
	              (#( 1 2 1 3 ) -> back) }.
candidates strongestWith: [ :each | each keyword ]. ""display: none""
```

Each declaration has a rank of four numbers. The first that differs decides. They are:

1. where the declaration is: 0 in the sheet of the browser, 1 in a sheet of the page or in an attribute of SVG such as `display`, 2 in the attribute `style`, and with the mark `!important` 4 in a sheet of the page, 5 in the attribute `style` and 6 in the sheet of the browser;
2. the place of its layer, below zero with the mark, and 0 for an attribute;
3. the weight of its selector;
4. its place in the page.
"
Class {
	#name : 'HTML5StyleCandidates',
	#superclass : 'Object',
	#instVars : [
		'pairs'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'testing' }
HTML5StyleCandidates class >> is: aRank below: anotherRank [

	aRank with: anotherRank do: [ :one :other | one = other ifFalse: [ ^ one < other ] ].
	^ false
]

{ #category : 'instance creation' }
HTML5StyleCandidates class >> on: someAssociations [
	"Each one is from a rank to a declaration. With the same rank, the last one is the strongest."

	^ self new
		  pairs: (someAssociations asArray reversed sort: [ :one :other | (self is: one key below: other key) not ]);
		  yourself
]

{ #category : 'accessing' }
HTML5StyleCandidates >> at: anInteger [
	"Answer the declaration at this place, or nil after the last one."

	^ anInteger <= pairs size ifTrue: [ (pairs at: anInteger) value ]
]

{ #category : 'initialization' }
HTML5StyleCandidates >> pairs: someAssociations [

	pairs := someAssociations
]

{ #category : 'accessing' }
HTML5StyleCandidates >> placeAfter: anInteger for: aWord [
	"Answer where to go on when the declaration at this place has this word. With revert, only the sheet of the browser counts. With revert-layer, neither the layer counts nor what is between its rules with the mark and those without. But an attribute style with the mark takes only itself away: https://www.w3.org/TR/css-cascade-5/#revert-layer"

	| rank isAttribute limit |
	rank := (pairs at: anInteger) key.
	isAttribute := aWord = 'revert-layer' and: [ rank first = 5 ].
	limit := aWord = 'revert'
		         ifTrue: [ #( 1 0 0 0 ) ]
		         ifFalse: [ self startOfLayer: rank ].
	anInteger + 1 to: pairs size do: [ :each |
			| other |
			other := (pairs at: each) key.
			((isAttribute and: [ other first = 4 ]) or: [ self class is: other below: limit ]) ifTrue: [ ^ each ] ].
	^ pairs size + 1
]

{ #category : 'private' }
HTML5StyleCandidates >> startOfLayer: aRank [
	"Answer a rank below all rules without the mark in the same layer, and above those of the layers before."

	(aRank first = 5 or: [ aRank first = 2 ]) ifTrue: [ ^ #( 2 0 0 0 ) ].
	(aRank first = 4 or: [ aRank first = 1 ]) ifTrue: [
			^ {
				  1.
				  aRank second abs.
				  0.
				  0 } ].
	^ #( 0 0 0 0 )
]

{ #category : 'accessing' }
HTML5StyleCandidates >> strongestWith: aBlock [
	"The block answers the value of a declaration in lowercase. Answer the strongest declaration that does not go back to a weaker one, or nil when none is left."

	| place |
	place := 1.
	[ place <= pairs size ] whileTrue: [
			| word |
			word := aBlock value: (self at: place).
			(HTML5StyleDeclaration wordsToGoBack includes: word) ifFalse: [ ^ self at: place ].
			place := self placeAfter: place for: word ].
	^ nil
]
