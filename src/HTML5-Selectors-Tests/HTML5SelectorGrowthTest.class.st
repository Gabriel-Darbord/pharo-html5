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
HTML5SelectorGrowthTest >> assertSteady: anArray on: aBlock [
	"The block makes a page of about so many elements."

	| small large |
	small := aBlock value: 2000.
	large := aBlock value: 40000.
	anArray do: [ :each |
			| selector shortest |
			selector := HTML5Selector on: each.
			shortest := [ :page | ((1 to: 3) collect: [ :time | [ selector allIn: page ] timeToRunWithoutGC ]) min ].
			self assert: each -> ((shortest value: large) <= (100 * ((shortest value: small) max: 1))) equals: each -> true ]
]

{ #category : 'accessing' }
HTML5SelectorGrowthTest >> defaultTimeLimit [
	"A slow computer needs more than the ten seconds of SUnit."

	^ 1 minute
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

	self
		assertSteady: #( 'div div div b' 'div:has(p)' 'div:has(b)' 'div:not(:has(> b)) div' ':is(p div) div' ':is(:is(p div) div) div'
			   'div:lang(fr)' 'div:dir(rtl)' 'p div, section div' )
		on: [ :size | self nestedPage: size ]
]

{ #category : 'tests' }
HTML5SelectorGrowthTest >> testWide [

	self
		assertSteady:
			#( ':nth-child(odd)' ':nth-last-child(3n)' ':nth-of-type(2n)' ':nth-last-of-type(5)' ':nth-child(2n of .a)'
			   ':nth-last-child(2n of .a)' ':last-of-type' ':only-of-type' 'i:has(~ .z)' 'i:has(+ .a)' 'i:has(~ :nth-child(5))'
			   '.z ~ i' '.a ~ .b ~ .z ~ i' ':is(.z ~ i) ~ i' 'div:has(.z)' )
		on: [ :size | self widePage: size ]
]

{ #category : 'private' }
HTML5SelectorGrowthTest >> widePage: anInteger [
	"All elements are children of one."

	^ HTML5Parser parse:
		  '<div>'
		  , (String new join: ((1 to: anInteger) collect: [ :each | '<i class=' , (#( 'a' 'b' 'c' ) at: each \\ 3 + 1) , '></i>' ]))
]
