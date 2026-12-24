"
I test that the time of a search grows with the page, and not with its square. A page with 20 times more elements may take up to 100 times longer, because the computer can be busy; with the square it would take 400 times longer.
"
Class {
	#name : 'HTML5SelectorGrowthTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Selectors-Tests-Units',
	#package : 'HTML5-Selectors-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5SelectorGrowthTest >> assertSteady: aSelector on: aBlock [
	"The block makes a page of about so many elements."

	| selector small large times |
	selector := HTML5Selector on: aSelector.
	small := aBlock value: 2000.
	large := aBlock value: 40000.
	times := {
		         small.
		         large } collect: [ :page |
		         (1 to: 3) inject: SmallInteger maxVal into: [ :least :each | least min: [ selector allIn: page ] timeToRunWithoutGC ] ].
	self assert: aSelector -> (times second <= (100 * (times first max: 1))) equals: aSelector -> true
]

{ #category : 'private' }
HTML5SelectorGrowthTest >> nestedPage: anInteger [
	"Elements in elements, 200 deep, many times."

	| tower |
	tower := (String new join: (Array new: 200 withAll: '<div>')) , '<b></b>' , (String new join: (Array new: 200 withAll: '</div>')).
	^ HTML5Parser parse: (String new join: (Array new: anInteger // 200 withAll: tower))
]

{ #category : 'tests' }
HTML5SelectorGrowthTest >> testNested [

	#( 'div div div b' 'div:has(p)' 'div:has(b)' 'div:not(:has(> b)) div' ':is(p div) div' ':is(:is(p div) div) div'
	   'div:lang(fr)' 'div:dir(rtl)' 'p div, section div' ) do: [ :each |
		self assertSteady: each on: [ :size | self nestedPage: size ] ]
]

{ #category : 'tests' }
HTML5SelectorGrowthTest >> testWide [

	#( ':nth-child(odd)' ':nth-last-child(3n)' ':nth-of-type(2n)' ':nth-last-of-type(5)' ':nth-child(2n of .a)'
	   ':nth-last-child(2n of .a)' ':last-of-type' ':only-of-type' 'i:has(~ .z)' 'i:has(+ .a)' 'i:has(~ :nth-child(5))'
	   '.z ~ i' '.a ~ .b ~ .z ~ i' ':is(.z ~ i) ~ i' 'div:has(.z)' ) do: [ :each |
		self assertSteady: each on: [ :size | self widePage: size ] ]
]

{ #category : 'private' }
HTML5SelectorGrowthTest >> widePage: anInteger [
	"All elements are children of one."

	^ HTML5Parser parse:
		  '<div>'
		  , (String new join: ((1 to: anInteger) collect: [ :each | '<i class=' , (#( 'a' 'b' 'c' ) at: each \\ 3 + 1) , '></i>' ]))
]
