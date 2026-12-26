"
I damage pages, and the check must still give an answer. I take the pages of the W3C cases, cut pieces out of them, copy pieces to other places, and put in tags and attributes that refer to each other. The random numbers start from a fixed seed, so each run has the same pages.

I also check pages that are very deep, or that name the same text many times.
"
Class {
	#name : 'HTML5DamagedPagesTest',
	#superclass : 'TestCase',
	#instVars : [
		'random',
		'texts'
	],
	#category : 'HTML5-Accessibility-Tests-Checking',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Checking'
}

{ #category : 'private' }
HTML5DamagedPagesTest >> checkMany: aString in: aNumber [

	| page |
	page := String streamContents: [ :stream |
			        (aString beginsWith: '<t') ifTrue: [ stream nextPutAll: '<table>' ].
			        aNumber timesRepeat: [ stream nextPutAll: aString ] ].
	self denyEmpty: (self reportOf: page) text
]

{ #category : 'private' }
HTML5DamagedPagesTest >> checkReport: aReport of: aString [
	"The report can be written, each rule says something, and each selector finds its element."

	self
		assert: aString -> (aReport results collect: [ :each | each rule ] as: IdentitySet) size
		equals: aString -> aReport rules size.
	self denyEmpty: aReport text.
	aReport faults do: [ :each |
			| root |
			root := each element.
			[ root parent isNil ] whileFalse: [ root := root parent ].
			self assert: aString -> (root querySelectorAll: each selector) equals: aString -> { each element } ]
]

{ #category : 'private' }
HTML5DamagedPagesTest >> damage: aString [

	| text |
	text := aString.
	(random nextIntegerBetween: 1 and: 8) timesRepeat: [
			| start stop piece place |
			start := random nextIntegerBetween: 1 and: text size + 1.
			stop := start + (random nextIntegerBetween: 0 and: 80) min: text size.
			piece := random nextInteger: 4.
			piece = 1 ifTrue: [ text := (text first: start - 1) , (text allButFirst: stop) ].
			place := random nextIntegerBetween: 0 and: text size.
			piece = 2 ifTrue: [ text := (text first: place) , (text copyFrom: start to: stop) , (text allButFirst: place) ].
			piece > 2 ifTrue: [ text := (text first: place) , (self pieces atRandom: random) , (text allButFirst: place) ] ].
	^ text
]

{ #category : 'accessing' }
HTML5DamagedPagesTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'private' }
HTML5DamagedPagesTest >> pieces [
	"What a page can have wrong around names, roles, tables and styles."

	^ #( ' id=a ' ' id=b ' ' aria-labelledby="a b a" ' ' aria-labelledby=b ' ' aria-describedby=a ' ' aria-owns="a b" '
	     ' aria-owns=b ' ' for=a ' ' role="none button" ' ' role=table ' ' role=row ' ' role=columnheader ' ' role=list '
	     ' role=listitem ' ' tabindex=0 ' ' hidden ' ' aria-hidden=true ' ' headers="a b" ' ' colspan=99999 ' ' rowspan=0 '
	     ' lang=x-y ' ' style="display:none;rotate:;letter-spacing:1px!important'
	     '<table>' '</table>' '<tr>' '<td id=a>' '<th scope=col>' '<label id=b>' '</label>' '<input>' '<select><option>'
	     '</select>' '<svg>' '<title>' '</svg>' '<style>@media (orientation: portrait) { * { rotate: 90deg'
	     '<style>:has(' '</style>' '<div>' '</div>' '<a href>' '<h1>' '<details><summary>' '<template shadowrootmode=open>'
	     '<slot>' '</template>' '"' '''' '<' '>' '<!--' '&' '<frameset>' '<body aria-hidden=true>' )
]

{ #category : 'private' }
HTML5DamagedPagesTest >> reportOf: aString [

	^ (HTML5Parser new
		   allowDeclarativeShadowRoots: true;
		   parse: aString) accessibilityReport
]

{ #category : 'running' }
HTML5DamagedPagesTest >> setUp [

	super setUp.
	random := Random seed: 107.
	texts := HTML5AccessibilityCases new cases collect: [ :each | each at: 'text' ]
]

{ #category : 'tests' }
HTML5DamagedPagesTest >> testDamagedPages [

	2000 timesRepeat: [
			| page |
			page := self damage: (texts atRandom: random).
			self
				checkReport: ([ self reportOf: page ]
						 on: Error
						 do: [ :error | self fail: error messageText asString , ': ' , page ])
				of: page ]
]

{ #category : 'tests' }
HTML5DamagedPagesTest >> testDeepPages [
	"Each tag is in the one before."

	#( '<div>' '<b>' '<div id=a aria-labelledby=a tabindex=0>' '<div role=list>' '<ul><li>' '<table><tr><td>' '<svg>' '<label>'
	   '<label id=a aria-labelledby=a>' '<h1 id=a aria-owns=a>' '<div style="font-size:2em">' '<div lang=xx>' ) do: [ :each |
		self checkMany: each in: 2000 ].
	"The name of each has all the text in it."
	self checkMany: '<div role=heading>x' in: 300
]

{ #category : 'tests' }
HTML5DamagedPagesTest >> testManyReferences [
	"Each of the elements names all of them, and also itself. The last pages have elements that own each other, or that are in each other."

	| ids |
	ids := ' ' join: ((1 to: 60) collect: [ :each | 'i' , each asString ]).
	#( 'aria-labelledby' '</div>' 60 'aria-owns' '</div>' 1 'aria-owns' '' 1 'aria-labelledby' '' 1 )
		groupsOf: 3
		atATimeDo: [ :name :end :expected |
				| page |
				page := String streamContents: [ :stream |
						        1 to: 60 do: [ :each |
								        stream nextPutAll: ('<div role=button id=i{1} {2}="{3}">x{4}' format: {
											         each.
											         name.
											         ids.
											         end }) ] ].
				self assert: ((self reportOf: page) results count: [ :each | each rule == HTML5ButtonNameRule ]) equals: expected ]
]

{ #category : 'tests' }
HTML5DamagedPagesTest >> testWidePages [
	"The tags stand one after the other."

	#( '<p id=a>x</p>' '<label for=a>x</label><input id=a>' '<li>x' '<tr><td headers=a id=a>x' '<img>' '<b role=listitem></b>'
	   '<button aria-labelledby=a id=a>x</button>' '<style>p { color: red }</style>' ) do: [ :each | self checkMany: each in: 2000 ].
	self checkMany: '<td><th>x' in: 500
]
