"
I test the search in a tree: where it can start, what it finds, and in which order.
"
Class {
	#name : 'HTML5SelectorTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Selectors-Tests-Units',
	#package : 'HTML5-Selectors-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5SelectorTest >> assert: aSelector in: aNode finds: anArray [
	"The array has the ids of the elements."

	| found |
	found := aNode querySelectorAll: aSelector.
	self assert: aSelector -> (found collect: [ :each | each id ] as: Array) equals: aSelector -> anArray.
	self assert: (aNode querySelector: aSelector) identicalTo: (found ifEmpty: [ nil ] ifNotEmpty: [ found first ])
]

{ #category : 'private' }
HTML5SelectorTest >> page [

	^ HTML5Parser parse: '<!DOCTYPE html><title>x</title><body id=body>
<ul id=u class="list big"><li id=l1><b id=b1>1</b><li id=l2 class=new><b id=b2>2</b><li id=l3 class="new last"></ul>
<p id=p1><a id=a1 href="https://a.b/">x</a><p id=p2><a id=a2 href=/map>y</a>'
]

{ #category : 'tests' }
HTML5SelectorTest >> testAttributes [

	| page |
	page := HTML5Parser parse:
		        '<i id=a title="one two" lang=en-GB data-x=A></i><i id=b title=ONE type=TEXT></i><i id=c title=""></i>'.
	self
		assert: '[title]' in: page finds: #( 'a' 'b' 'c' );
		assert: '[TITLE="ONE"]' in: page finds: #( 'b' );
		assert: '[title~=one]' in: page finds: #( 'a' );
		assert: '[title~=one i]' in: page finds: #( 'a' 'b' );
		assert: '[title~="one two"]' in: page finds: #(  );
		assert: '[title^=""], [title$=""], [title*=""], [title~=""]' in: page finds: #(  );
		assert: '[title=""]' in: page finds: #( 'c' );
		assert: '[lang|=en]' in: page finds: #( 'a' );
		assert: '[type=text]' in: page finds: #( 'b' );
		assert: '[type=text s]' in: page finds: #(  );
		assert: '[data-x=a]' in: page finds: #(  );
		assert: '[title$=wo]' in: page finds: #( 'a' );
		assert: '[title*="e t"]' in: page finds: #( 'a' )
]

{ #category : 'tests' }
HTML5SelectorTest >> testBrowserStates [
	"They are right, but no page says them in its source."

	| page |
	page := self page.
	#( ':hover' ':focus' ':active' ':visited' ':target' ':host' ':playing' 'a::before' ) do: [ :each |
		self assertEmpty: (page querySelectorAll: each) ].
	self assert: 'a:not(:visited)' in: page finds: #( 'a1' 'a2' )
]

{ #category : 'tests' }
HTML5SelectorTest >> testClosest [

	| page bold |
	page := self page.
	bold := page querySelector: '#b2'.
	self assert: (bold closest: 'b') identicalTo: bold.
	self assert: (bold closest: 'ul, li') id equals: 'l2'.
	self assert: (bold closest: 'body > *') id equals: 'u'.
	self assert: (bold closest: '.last') isNil.
	self assert: (bold closest: ':scope') identicalTo: bold.
	self assert: (bold closest: ':has(> :scope)') id equals: 'l2'
]

{ #category : 'tests' }
HTML5SelectorTest >> testCombinators [

	| page |
	page := self page.
	self
		assert: 'ul b' in: page finds: #( 'b1' 'b2' );
		assert: 'ul > b' in: page finds: #(  );
		assert: 'li > b' in: page finds: #( 'b1' 'b2' );
		assert: 'li + li' in: page finds: #( 'l2' 'l3' );
		assert: '#l1 ~ li' in: page finds: #( 'l2' 'l3' );
		assert: 'ul ~ p a' in: page finds: #( 'a1' 'a2' );
		assert: 'ul li + .new > b' in: page finds: #( 'b2' )
]

{ #category : 'tests' }
HTML5SelectorTest >> testElement [
	"The selector is for the whole tree, but only the elements inside are found."

	| page list |
	page := self page.
	list := page querySelector: 'ul'.
	self
		assert: 'body li' in: list finds: #( 'l1' 'l2' 'l3' );
		assert: 'ul' in: list finds: #(  );
		assert: ':scope > li:first-child' in: list finds: #( 'l1' );
		assert: 'p' in: list finds: #(  )
]

{ #category : 'tests' }
HTML5SelectorTest >> testElementWithoutParent [

	| element |
	element := HTML5Element named: 'div'.
	element addChild: (HTML5Element named: 'p').
	self assert: (element matches: 'div:first-child:last-child:nth-child(1):only-of-type').
	self assert: (element querySelectorAll: 'div > p') size equals: 1.
	self assert: (element firstChild closest: 'div') identicalTo: element.
	self deny: (element matches: '* > div')
]

{ #category : 'tests' }
HTML5SelectorTest >> testForeignElements [
	"The names of SVG and MathML have capital letters, and HTML names have none."

	| page |
	page := HTML5Parser parse:
		        '<svg id=s viewBox="0 0 1 1"><linearGradient id=g></linearGradient><foreignObject id=f><P id=p></P></foreignObject></svg><math id=m><mi id=i></mi></math>'.
	self
		assert: 'linearGradient' in: page finds: #( 'g' );
		assert: 'lineargradient, LINEARGRADIENT, SVG' in: page finds: #(  );
		assert: 'P, foreignObject > p' in: page finds: #( 'p' );
		assert: '[viewBox]' in: page finds: #( 's' );
		assert: '[viewbox]' in: page finds: #(  );
		assert: 'math > mi' in: page finds: #( 'i' )
]

{ #category : 'tests' }
HTML5SelectorTest >> testFragment [

	| fragment |
	fragment := HTML5Parser parseFragment: '<p id=a><b id=b></b></p><p id=c></p>'.
	self
		assert: 'p' in: fragment finds: #( 'a' 'c' );
		assert: 'p > b' in: fragment finds: #( 'b' );
		assert: 'p:first-child' in: fragment finds: #( 'a' );
		assert: 'p + p:last-child' in: fragment finds: #( 'c' );
		assert: ':root, :scope, :scope > p' in: fragment finds: #(  )
]

{ #category : 'tests' }
HTML5SelectorTest >> testHas [

	| page |
	page := self page.
	self
		assert: 'li:has(b)' in: page finds: #( 'l1' 'l2' );
		assert: 'li:has(+ .last)' in: page finds: #( 'l2' );
		assert: 'li:has(~ .last)' in: page finds: #( 'l1' 'l2' );
		assert: 'ul:has(> .new > b)' in: page finds: #( 'u' );
		assert: 'ul:has(> b)' in: page finds: #(  );
		assert: 'ul:not(:has(p)):has(b, i)' in: page finds: #( 'u' );
		assert: 'body:has(ul + p a[href^=https])' in: page finds: #( 'body' );
		assert: 'li:has(ul b)' in: page finds: #(  );
		assert: 'li:has(:is(ul b))' in: page finds: #( 'l1' 'l2' )
]

{ #category : 'tests' }
HTML5SelectorTest >> testLateMatch [
	"The first try can be wrong: the right ancestor or sibling is another one."

	| page |
	page := HTML5Parser parse:
		        '<div id=a class=x><section><div class=y><div class=x><i id=i></i></div></div></section></div><p class=k><p class=m><p class=k><p><p id=p>'.
	self
		assert: 'section .x i' in: page finds: #( 'i' );
		assert: '.x > section .x i' in: page finds: #( 'i' );
		assert: '.k + .m ~ p + #p' in: page finds: #( 'p' );
		assert: '.k + p ~ #p' in: page finds: #( 'p' )
]

{ #category : 'tests' }
HTML5SelectorTest >> testMatches [

	| page item |
	page := self page.
	item := page querySelector: '#l2'.
	self assert: (item matches: 'ul > .new:nth-child(2)').
	self deny: (item matches: '.last').
	self assert: (item matches: ':scope').
	self assert: (item matches: (HTML5Selector on: 'li'))
]

{ #category : 'tests' }
HTML5SelectorTest >> testNth [

	| page all |
	page := HTML5Parser parse: '<div>' , (String streamContents: [ :stream |
				         1 to: 9 do: [ :each |
						         stream << '<' << (#( 'i' 'b' 'i' ) at: each - 1 \\ 3 + 1) << ' id=' << each asString << '></'
						         << (#( 'i' 'b' 'i' ) at: each - 1 \\ 3 + 1) << '>' ] ]).
	all := #( 'div > :nth-child(odd)' #( 1 3 5 7 9 ) 'div > :nth-child(-n+2)' #( 1 2 ) 'div > :nth-child(3n-1)'
	          #( 2 5 8 ) 'div > :nth-child(-2n+5)' #( 1 3 5 ) 'div > :nth-last-child(2)' #( 8 ) 'div > :nth-last-child(n+8)'
	          #( 1 2 ) 'i:nth-of-type(2)' #( 3 ) 'i:nth-last-of-type(2)' #( 7 ) 'b:first-of-type, b:last-of-type'
	          #( 2 8 ) ':nth-child(2 of b)' #( 5 ) ':nth-last-child(2 of b)' #( 5 ) ':nth-last-child(-n+2 of i, #\38)'
	          #( 8 9 ) 'div > :nth-child(0)' #(  ) 'b:nth-child(n+5)' #( 5 8 ) ).
	all pairsDo: [ :selector :places | self assert: selector in: page finds: (places collect: [ :each | each asString ]) ]
]

{ #category : 'tests' }
HTML5SelectorTest >> testOrderAndDuplicates [
	"The order is that of the document, not that of the list, and no element comes twice."

	self assert: 'p, .new, li, ul > li, b, *#l2' in: self page finds: #( 'l1' 'b1' 'l2' 'b2' 'l3' 'p1' 'p2' )
]

{ #category : 'tests' }
HTML5SelectorTest >> testQuirksMode [

	| page |
	page := HTML5Parser parse: '<p class="A" id="X" title=T>'.
	self assert: page quirksMode equals: #quirks.
	self assert: '.a#x' in: page finds: #( 'X' ).
	self assert: '[class=a], [title=t]' in: page finds: #(  ).
	page := HTML5Parser parse: '<!DOCTYPE html><p class="A" id="X">'.
	self assert: '.a, #x' in: page finds: #(  ).
	self assert: '.A#X' in: page finds: #( 'X' )
]

{ #category : 'tests' }
HTML5SelectorTest >> testReuse [
	"A selector keeps nothing of the last search."

	| selector page |
	selector := HTML5Selector on: 'li:nth-child(2 of .new), li:has(b):lang(fr), li:disabled'.
	page := self page.
	self assert: selector in: page finds: #( 'l3' ).
	(page querySelector: '#l3') attributeAt: 'class' put: 'old'.
	self assert: selector in: page finds: #(  ).
	(page querySelector: '#l1') attributeAt: 'lang' put: 'fr-CA'.
	self assert: selector in: page finds: #( 'l1' ).
	self assertEmpty: (selector allIn: (HTML5Parser parse: ''))
]

{ #category : 'tests' }
HTML5SelectorTest >> testShadowTree [

	| page host |
	page := HTML5Parser new
		        allowDeclarativeShadowRoots: true;
		        parse: '<div id=h class=X><template shadowrootmode=open><p id=p class=X></p></template><b id=b></b></div>'.
	host := page querySelector: 'div'.
	self assert: 'p' in: page finds: #(  ).
	self assert: 'div p, :host p, :root' in: host shadowRoot finds: #(  ).
	self assert: 'p:first-child.x' in: host shadowRoot finds: #( 'p' )
]

{ #category : 'tests' }
HTML5SelectorTest >> testTemplate [
	"What is in a template is another tree."

	| page template |
	page := HTML5Parser parse: '<template id=t><p id=p></p></template>'.
	self assert: 'p' in: page finds: #(  ).
	self assert: 'template:empty' in: page finds: #( 't' ).
	self assert: 'template:has(p)' in: page finds: #(  ).
	template := page querySelector: 'template'.
	self assert: 'p' in: template content finds: #( 'p' )
]
