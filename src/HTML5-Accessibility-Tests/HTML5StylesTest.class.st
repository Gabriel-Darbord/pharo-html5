"
I test the reader of style sheets, and what the styles of a page say about its elements.
"
Class {
	#name : 'HTML5StylesTest',
	#superclass : 'HTML5AccessibilityTestCase',
	#category : 'HTML5-Accessibility-Tests-Styles',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Styles'
}

{ #category : 'private' }
HTML5StylesTest >> assertContents: pairs [
	"Each pair is the style of p::before and the text that it adds to the paragraph, or nil."

	pairs pairsDo: [ :style :expected |
			| page |
			page := HTML5Parser parse: ('<style>p::before\{{1}\}</style><p title=T>' format: { style }).
			self
				assert: style -> ((HTML5Styles on: page) contentOf: (page firstElementNamed: 'p') pseudo: 'before')
				equals: style -> expected ]
]

{ #category : 'tests' }
HTML5StylesTest >> testBoxesOfTheBrowser [

	self
		assertAll: #( '<p data-test>' true '<p hidden data-test>' false '<p hidden style="display:block" data-test>'
			   true '<dialog data-test>' false '<div popover data-test>' false '<input type=hidden style="display:block" data-test>'
			   false '<svg><defs><g data-test>' false '<svg display=none><g data-test>' false '<svg><g hidden data-test>' true '<svg><foreignObject><p hidden data-test>' false '<div hidden=until-found><p data-test>'
			   false '<template><p data-test></template><p data-test>' true )
		with: [ :node | node styles isRendered: node element ]
]

{ #category : 'tests' }
HTML5StylesTest >> testBrokenRules [
	"A browser drops what it cannot read, and goes on behind it."

	#( 'a { display: none' 1 'a:nothing { display: none } b { display: none }' 1 'a { display: nothing; display none; ; visibility: hidden }'
	   1 '} a { display: none }' 0 '<!-- a { display: none } -->' 1 'a' 0 '' 0 '@charset "x"; a { display: none }'
	   1 '@font-face { display: none } a { display: none }' 1 'a { width: var(--x) }' 0 ) pairsDo: [ :sheet :expected |
		self assert: sheet -> (HTML5StyleReader new readSheet: sheet) size equals: sheet -> expected ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testCirclesOfVariables [
	"All variables in a circle have no value, also with a text after a comma. One that only asks for them has its own text."

	self
		assertAll:
			#( '<p style="--a:var(--a); display:var(--a, none)" data-test>' false '<p style="--a:var(--b, block); --b:var(--a, block); display:var(--a, none)" data-test>'
			   false '<p style="--a:var(--b, block); --b:var(--a, block); display:var(--b, none)" data-test>'
			   false '<p style="--a:var(--b) var(--c, block); --b:var(--a); --c:var(--b, block); display:var(--c, none)" data-test>'
			   false '<p style="--a:var(--b); --b:var(--a); --c:var(--b, none); display:var(--c)" data-test>'
			   false '<div style="--a:none"><p style="--b:var(--a); display:var(--b)" data-test>'
			   false )
		with: [ :node | node styles isRendered: node element ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testCirclesStayWithoutValue [
	"The same variables are asked for more than once."

	self assertContents: #( '--a:var(--b);--b:var(--a,"x");--c:var(--b);display:var(--a,block);content:var(--c)'
		   nil '--a:var(--b);--b:var(--a,"x");--c:var(--a,"y");display:var(--b,block);content:var(--c)'
		   'y' )
]

{ #category : 'tests - cascade' }
HTML5StylesTest >> testConditions [

	self
		assertAll:
			#( '<style>@media print{p{display:none}}</style><p data-test>' true '<style media=print>p{display:none}</style><p data-test>'
			   true '<style>@media screen and (min-width:600px){p{display:none}}</style><p data-test>'
			   false '<style>@media (max-width:600px){p{display:none}}</style><p data-test>'
			   true '<style>@supports (display:grid){p{display:none}}</style><p data-test>'
			   false '<style type=text/less>p{display:none}</style><p data-test>'
			   true )
		with: [ :node | node styles isRendered: node element ]
]

{ #category : 'tests' }
HTML5StylesTest >> testConditionsOfSupport [
	"What a browser cannot read is false, and the whole condition is false when its form is wrong."

	#( '(display: grid)' true '(display: bogus)' false 'not (display: grid)' false 'NOT (display: bogus)' true '(gap: 1px)'
	   true '(--a: b)' true '(display: grid !important)' true '(color: var(--a))' true '(color: var(a))' false '(display:)'
	   false '(display)' false 'not (display)' true '(display: grid) and (display: bogus)' false '(display: grid) or (display: bogus)'
	   true '(display: bogus) or (not (display: bogus))' true '((display: grid) and (gap: 1px)) or (display: bogus)'
	   true '(display: grid) and (gap: 1px) or (color: red)' false '(display: grid) (gap: 1px)' false '(display: grid) and'
	   false 'not (display: bogus) and (gap: 1px)' false 'not not (gap: 1px)' false 'selector(a > b)' true 'selector(a:nothing)'
	   false 'not selector(a:nothing)' true 'font-tech(variations)' true 'nothing(a)' false 'not(display: bogus)'
	   false 'display: grid' false '' false 'bogus (display: grid)' false 'and (display: grid)' false 'or (gap: 1px) or (gap: 1px)'
	   false '(bogus (display: grid))' false 'not (bogus (display: grid))' true '(display: grid) bogus (gap: 1px)'
	   false '(display: grid flex)' false 'not (letter-spacing: 1s)' true '(word-spacing: 1em)' true '(content: linear-gradient(red, blue))' true '(content: bogus-gradient(red, blue))' false '(content: counters(n))' false '(content: counters(n, "."))' true '(content: attr(title type(<number>)))' true ) pairsDo: [ :condition :expected |
		self assert: condition -> (HTML5StyleReader new isSupported: condition) equals: condition -> expected ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testContents [
	"A browser drops a value of content that it cannot read, and then the one before counts. A value that is wrong because of a variable leaves nothing."

	self assertContents:
		#( 'content:"x"' 'x' 'content:"x" "y"' 'xy' 'content:"x" / "y"' 'y' 'content:"x" / ""' '' 'content:none' nil 'content:normal'
		   nil 'content:url(a.png)' nil 'content:url("a.png")' nil 'content:url("a.png") / "y" "z"' 'yz' 'content:URL(a.png) "x"'
		   'x' 'content:counters(a, ".") "x"' 'x' 'content:open-quote "x" close-quote' 'x' 'content:attr(title)' 'T' 'content:attr(title, "x")'
		   'T' 'content:attr(class)' '' 'content:attr(class, "x")' 'x' 'content:attr(class, attr(title))'
		   'T' 'content:linear-gradient(red, blue) / "x"' 'x' 'content:"a";content:5px "x"' 'a' 'content:"a";content:none "x"'
		   'a' 'content:"a";content:"x", "y"' 'a' 'content:"a";content:/ "x"' 'a' 'content:"a";content:"x" /'
		   'a' 'content:"a";content:"x" / "y" / "z"' 'a' 'content:"a";content:"x" / url(b.png)' 'a' 'content:"a";content:bogus'
		   'a' 'content:"a";content:bogus("x")' 'a' 'content:"a";content:("x")' 'a' 'content:"a";content:attr(5)'
		   'a' '--x:5px;content:var(--x) "x"' nil 'content:"a";--x:5px;content:var(--x) "x"' nil '--x:"x";content:var(--x) / var(--x) "y"'
		   'xy' '--x:none;content:var(--x)' nil 'content:var(--x, "x")' 'x' )
]

{ #category : 'tests' }
HTML5StylesTest >> testContentsOfFunctions [
	"A browser drops a function that it does not know, and one with wrong arguments. A counter is right, but I do not know its text."

	self assertContents: #( 'content:"a";content:bogus-gradient(red, blue) / "x"'
		   'a' 'content:"a";content:linear-gradient() / "x"' 'a' 'content:repeating-conic-gradient(red, blue) / "x"'
		   'x' 'content:"a";content:counter(n) "x"' 'x' 'content:"a";content:counter(n, lower-roman) "x"'
		   'x' 'content:"a";content:counter(n, symbols("*")) "x"' 'x' 'content:counter(n, none)' '' 'content:"a";content:counter() "x"'
		   'a' 'content:"a";content:counter(none) "x"' 'a' 'content:"a";content:counter(n m) "x"' 'a' 'content:"a";content:counter(n, ".") "x"'
		   'a' 'content:"a";content:counter(n, a, b) "x"' 'a' 'content:"a";content:counters(n) "x"'
		   'a' 'content:"a";content:counters(n, a) "x"' 'a' 'content:"a";content:counters(n ".") "x"'
		   'a' 'content:"a";content:counters(n, ".") "x"' 'x' 'content:"a";content:counters(n, ".", decimal) "x"'
		   'x' 'content:"a";content:counters(n, ".", decimal, a) "x"' 'a' 'content:"x" no-close-quote' 'x' )
]

{ #category : 'tests - reader' }
HTML5StylesTest >> testCutSheets [
	"A sheet can end at every place. The reader makes the best of it."

	| sheet |
	sheet := '@charset "a"; @import url("b.css") layer(x) supports(display: grid) print; @import (; @import url(c.css); @layer a, b.c;
@media (min-width: 3px) { p > a:not(.b) { display: none !important; --A: var(--b, none) } @supports not (a: b) { u { display: none } } }
@supports (selector(a > b) or (not (c: d !important))) and (e: f) { s { display: none } }
@layer q { @layer r { i { visibility: hidden } } } b { display: var( --A ) var(--b, var(--c)); c: "x" }'.
	0 to: sheet size do: [ :each |
			HTML5StyleReader new readSheet: (sheet first: each).
			HTML5StyleReader new readSheet: (sheet allButFirst: each).
			HTML5StyleReader new readDeclarations: (sheet allButFirst: each).
			HTML5StyleReader new isSupported: (sheet allButFirst: each).
			HTML5StyleReader new readValue: (sheet allButFirst: each) ]
]

{ #category : 'tests' }
HTML5StylesTest >> testDamagedContents [
	"No value of content stops the check, however wrong it is."

	| random parts |
	random := Random seed: 75477.
	parts := #( '"var(--x)"' 'var(' 'var(--x)' 'var(--x,' 'attr(' 'attr(a' 'type(<number>#)' 'type(<string>+' 'counter(' 'counters(n,'
	            'url(' 'url("var(")' 'env(' 'calc(1' ')' ',' '/' '"' '''' ' ' '|' '#' '{' '}' '(' ';' 'content:' '--x:' '&' '\' '5px'
	            'none' 'revert' 'open-quote' 'linear-gradient(' ).
	3000 timesRepeat: [
			| sheet page styles |
			sheet := String streamContents: [ :stream |
					         stream nextPutAll: 'p::before{--x:"b";content:'.
					         (random nextInteger: 9) timesRepeat: [ stream nextPutAll: (parts atRandom: random) ] ].
			page := HTML5Parser parse: ('<style>{1}</style><p a="1,">' format: { sheet }).
			styles := (HTML5Styles on: page) readAs: #showing.
			[ styles contentOf: (page firstElementNamed: 'p') pseudo: 'before' ]
				on: Error
				do: [ :error |
						self fail: ('{1}: {2}' format: {
									 sheet.
									 error description }) ] ]
]

{ #category : 'tests' }
HTML5StylesTest >> testDeepNesting [
	"A selector in many others is read in a short time."

	#( '&{' '& &{' ':is(&,&){' '.x &{' ) do: [ :open |
			| page styles |
			page := HTML5Parser parse: (String streamContents: [ :stream |
						         stream nextPutAll: '<style>p{'.
						         60 timesRepeat: [ stream nextPutAll: open ].
						         stream nextPutAll: 'display:none</style><p>One</p><b>Two</b>' ]).
			styles := HTML5Styles on: page.
			self assert: (styles isRendered: (page firstElementNamed: 'b')).
			self assert: open -> (styles isRendered: (page firstElementNamed: 'p')) equals: open -> (open ~= '&{') ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testFixedFontSize [
	"Only a style attribute with the mark is stronger than each sheet."

	self
		assertAll:
			#( '<p data-test>' false '<p style="font-size:20px" data-test>' false '<p style="font-size:20px!important" data-test>'
			   true '<p style="font:20px serif!important" data-test>' true '<style>p{font-size:20px!important}</style><p data-test>'
			   false '<p style="font-size:2em!important" data-test>' false '<body style="font-size:20px!important"><p style="font-size:2em!important" data-test>'
			   true '<body style="font-size:20px!important"><p style="font-size:2rem!important" data-test>'
			   false '<html style="font-size:2rem!important"><p style="font-size:2rem!important" data-test>'
			   true )
		with: [ :node | node styles hasFixedFontSize: node element ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testFontSize [

	self
		assertAll: #( '<p data-test>' 16 '<h1 data-test>' 32 '<div style="font-size:20px"><p style="font-size:150%" data-test>'
			   30 '<div style="font-size:20px"><p style="font-size:2rem" data-test>'
			   32 '<p style="font-size:10vw" data-test>' nil '<p style="font:italic 12px/1.5 serif" data-test>'
			   12 '<div style="font-size:20px"><p style="font-size:initial" data-test>'
			   16 '<div style="font-size:20px"><p style="font-size:unset" data-test>'
			   20 )
		with: [ :node | node styles fontSizeOf: node element ]
]

{ #category : 'tests - cascade' }
HTML5StylesTest >> testGoBackToAnotherLayer [
	"With revert-layer, the rules of the layer do not count, and with revert those of the page do not."

	self
		assertAll: #( '<style>@layer a{@layer b{p{display:none}} @layer c{p{display:revert-layer}}}</style><p data-test>'
			   false '<style>@layer a{@layer b{p{display:none}} p{display:revert-layer}}</style><p data-test>'
			   false '<style>@layer a{p{display:none}} @layer b{p{display:block} p{display:revert-layer}}</style><p data-test>'
			   false '<style>@layer a{p{display:none}} @layer b{p{display:revert-layer}} @layer c{p{display:revert-layer}}</style><p data-test>'
			   false '<style>@layer a{p{display:none}} p{display:block} p{display:revert-layer}</style><p data-test>'
			   false '<style>@layer a{p{display:none}} @layer b{p{display:block}} @layer c{p{display:revert-layer}}</style><p data-test>'
			   true '<style>@layer a{p{display:revert-layer}} </style><p hidden data-test>'
			   false '<style>p{display:none}</style><p style="display:revert-layer" data-test>'
			   false '<style>p{display:none}</style><p style="display:revert" data-test>'
			   true '<style>p{display:block} p{display:revert}</style><p hidden data-test>'
			   false '<style>@layer a{p{display:none}} @layer b{p{display:revert-layer!important}} p{display:block}</style><p data-test>'
			   false '<style>p{display:none!important}</style><p style="display:revert-layer!important" data-test>'
			   false '<style>p{display:block}</style><p style="display:none;display:revert-layer!important" data-test>'
			   true '<style>p{display:none}</style><p style="display:var(--x, revert-layer)" data-test>'
			   false '<style>@layer a{p{display:none}} @layer b{p{display:var(--x, revert-layer)}}</style><p data-test>'
			   false '<style>@layer a{p{--x:none}} @layer b{p{--x:revert-layer}} p{display:var(--x)}</style><p data-test>'
			   false '<style>@layer a{p{--x:none}} @layer b{p{--x:var(--y, revert-layer)}} p{display:var(--x)}</style><p data-test>'
			   false '<svg><g display="none" style="display:revert-layer" data-test>'
			   false '<svg><g display="none" style="display:revert" data-test>' true )
		with: [ :node | node styles isRendered: node element ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testHiddenContents [

	self assertContents: #( 'visibility:collapse;content:"x"' nil '--s:collapse;visibility:var(--s);content:"x"'
		   nil 'visibility:HIDDEN;content:"x"' nil 'visibility:visible;content:"x"' 'x' 'display:none;content:"x"'
		   nil )
]

{ #category : 'tests - sheets' }
HTML5StylesTest >> testImportedRules [
	"The rules of an imported sheet come before those of the sheet around. Here the page has the first sheet, and the others are given."

	#( '@import "hide.css"; p { display: block }' true '@import "hide.css";' false '@import "show.css"; p { display: none }'
	   false '@import "hide.css"; @import "show.css";' true '@import "show.css"; @import "hide.css";'
	   false '@import "hide.css" print;' true '@import "hide.css" screen;' false '@import "twice.css";' true '@import "circle.css";'
	   false '@import "hide.css" layer; p { display: block }' true '@layer a, b; @import "hide.css" layer(b); @layer a { p { display: block } }'
	   false '@layer a, b; @import "hide.css" layer(a); @layer b { p { display: block } }'
	   true 'p { display: block } @import "hide.css";' true ) pairsDo: [ :sheet :expected |
			| page styles |
			page := HTML5Parser parse: '<style>' , sheet , '</style><p>x'.
			styles := HTML5Styles on: page.
			styles
				at: 'hide.css' putSheet: 'p { display: none }';
				at: 'show.css' putSheet: 'p { display: block }';
				at: 'twice.css' putSheet: '@import "hide.css"; p { display: block }';
				at: 'circle.css' putSheet: '@import "circle.css"; @import "hide.css";'.
			self assert: sheet -> (styles isRendered: (page firstElementNamed: 'p')) equals: sheet -> expected.
			self assertEmpty: styles unreadSheets ]
]

{ #category : 'tests - reader' }
HTML5StylesTest >> testImports [

	#( '@import "a.css"; @import url(b.css) print; a { display: none }'
	   #( 'a.css' 'b.css' ) '@IMPORT url( a.css ); @import url("b.css")' #( 'a.css' 'b.css' ) '@charset "x"; @layer a; @import "a.css" layer(a) supports(display: grid) print;'
	   #( 'a.css' ) '@import(' #(  ) '@import url' #(  ) '@import;' #(  ) '@import "";' #(  ) '@import("a.css");' #(  ) '@import "a.css" supports(not (display: grid));'
	   #(  ) 'a { display: none } @import "a.css";' #(  ) '@media print { @import "a.css"; }' #(  ) '@import "a.css"; @layer a; @import "b.css";'
	   #( 'a.css' ) 'a:nothing { display: none } @import "a.css";' #( 'a.css' ) ) pairsDo: [ :sheet :expected |
			| reader |
			reader := HTML5StyleReader new.
			reader readSheet: sheet.
			self assert: sheet -> reader unread equals: sheet -> expected ]
]

{ #category : 'tests - sheets' }
HTML5StylesTest >> testImportsWithConditions [
	"The words in the brackets of supports() can also be a declaration without brackets."

	#( 'supports(display: grid)' false 'supports(display: bogus)' true 'supports(not (display: bogus))'
	   false 'supports(not (display: grid))' true 'supports((display: grid) and (gap: 1px))'
	   false 'supports((display: grid) and (display: bogus))' true 'layer(a) supports(display: bogus) screen'
	   true 'layer(a) supports(display: grid) screen' false ) pairsDo: [ :conditions :expected |
			| page styles |
			page := HTML5Parser parse: ('<style>@import "hide.css" {1};</style><p>x' format: { conditions }).
			styles := HTML5Styles on: page.
			styles at: 'hide.css' putSheet: 'p { display: none }'.
			self assert: conditions -> (styles isRendered: (page firstElementNamed: 'p')) equals: conditions -> expected ]
]

{ #category : 'tests - cascade' }
HTML5StylesTest >> testLayersInLayers [
	"A layer in a layer has its place in the layer around, and the rules of the layer around are stronger. With the mark all of this turns around."

	self
		assertAll: #( '<style>@layer a,b; @layer a{@layer c{p{display:none}}} @layer b{p{display:block}}</style><p data-test>'
			   true '<style>@layer a,b; @layer b{@layer c{p{display:none}}} @layer a{p{display:block}}</style><p data-test>'
			   false '<style>@layer a{p{display:none} @layer c{p{display:block}}}</style><p data-test>'
			   false '<style>@layer a{p{display:none!important} @layer c{p{display:block!important}}}</style><p data-test>'
			   true '<style>@layer a.c, b; @layer a{@layer c{p{display:none}}} @layer b{p{display:block}}</style><p data-test>'
			   true '<style>@layer a.c, a.b; @layer a.b{p{display:none}} @layer a{@layer c{p{display:block}}}</style><p data-test>'
			   false '<style>@layer a{@layer b,c; @layer c{p{display:none}}} @layer a.b{p{display:block}}</style><p data-test>'
			   false '<style>@layer c; @layer a{@layer c{p{display:none}}} @layer c{p{display:block}}</style><p data-test>'
			   false '<style>@layer a{p{display:block}} @layer a, b{p{display:none}}</style><p data-test>'
			   true '<style>@media print{@layer b;} @layer a{p{display:block}} @layer b{p{display:none}}</style><p data-test>'
			   false )
		with: [ :node | node styles isRendered: node element ]
]

{ #category : 'tests - sheets' }
HTML5StylesTest >> testLayersOfImports [
	"The layers in an imported sheet are in the layer of the import."

	#( '@layer base, theme; @import "inner.css" layer(base); @layer theme { p { display: block } }'
	   true '@layer base, theme; @import "inner.css" layer(theme); @layer base { p { display: block } }'
	   false '@import "inner.css" layer; @layer theme { p { display: block } }'
	   true '@import "inner.css"; @layer widgets { p { display: block } }'
	   true '@import "inner.css" layer(a); @layer a.other { p { display: block } }'
	   true '@layer a.other; @import "inner.css" layer(a); @layer a.other { p { display: block } }'
	   false ) pairsDo: [ :sheet :expected |
			| page styles |
			page := HTML5Parser parse: '<style>' , sheet , '</style><p>x'.
			styles := HTML5Styles on: page.
			styles at: 'inner.css' putSheet: '@layer widgets { p { display: none } }'.
			self assert: sheet -> (styles isRendered: (page firstElementNamed: 'p')) equals: sheet -> expected ]
]

{ #category : 'tests' }
HTML5StylesTest >> testLengths [

	#( '1.5px' true '.5em' true '-3px' true '0' true '3' false 'px' false 'calc(1px + 2em)' true '1px 2px' false '' false '1s' false
	   '0s' false '1bogus' false '2deg' false '10%' true '1REM' true '2dvh' true '3cqmin' true 'calc(1s)' false 'calc(2 * 3)'
	   false 'calc(1px + 1s)' false 'calc(2px * sin(30deg))' true 'max(1px, 2%)' true 'max(1px) 2px' false 'calc(1px' true 'rotate(1px)'
	   false 'calc(1px) + (2px)' false ) pairsDo: [ :text :expected |
		self assert: text -> (HTML5StyleLength isLength: text) equals: text -> expected ]
]

{ #category : 'tests' }
HTML5StylesTest >> testListsInAttributes [
	"A list needs its commas or its spaces in the right places. With a comma, the type is right, but the property content can have none."

	| lists |
	lists := #( '<number>#' ',' nil '<number>#' '1 2' nil '<number>#' '1,,2' nil '<number>#' '1,' nil '<number>#' ',1' nil '<number>#'
	            '' nil '<number>#' '1' #wrong '<number>#' '1, 2' #wrong '<number>#' '1, a' nil '<number>#' 'calc(1), 2' #wrong '<number>#'
	            'calc(1,2)' #unknown '<number>#' 'min(1, 2) 3' nil '<number>+' '1 2' #wrong '<number>+' '1, 2' nil '<number>+'
	            'calc(1) calc(2)' #unknown '<number>' '1 2' nil '<number>' 'calc(1) 2' nil '<number>' 'calc(1' #unknown '<color>#'
	            ',' nil '<color>#' 'red,' nil '<color>#' 'rgb(1, 2, 3), red' #unknown '<color>' 'red blue' nil '<color>' ',' nil '<transform-list>'
	            'scale(1) scale(2)' #unknown '<string>#' '"a"' #text '<string>#' '"a", "b"' #wrong '<string>+' '"a" "b"' #text '<string> | <number>#'
	            '1,' nil '<string> | <number>' '1' #wrong ).
	lists groupsOf: 3 atATimeDo: [ :syntax :value :expected |
			| found |
			found := (HTML5StyleAttributeType on: ('type({1})' format: { syntax })) read: value.
			self
				assert: {
						syntax.
						value.
						(found ifNotNil: [ found key ]) }
				equals: {
						syntax.
						value.
						expected } ].
	self assert: ((HTML5StyleAttributeType on: 'type(<string>+)') read: '"a" "b"') value equals: 'ab'.
	#( 'type(<number>#)' true 'type( <number> | auto )' true 'type(" <number> ")' true 'type(< number>)' false 'type(<number> #)'
	   false 'type(<transform-list>#)' false 'type( )' false 'type(" ")' false 'type(<number>|)' false 'type(<url>)' false )
		pairsDo: [ :text :expected | self assert: text -> (HTML5StyleAttributeType on: text) isRight equals: text -> expected ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testLongChainsOfVariables [
	"A long way from one variable to the next is no circle, and a circle can be long."

	#( 3 1100 6000 ) do: [ :size |
			#( 'none' false 'var(--v2)' true ) pairsDo: [ :last :expected |
					| page |
					page := HTML5Parser parse: (String streamContents: [ :stream |
								         stream nextPutAll: '<p style="display:var(--v1, block);'.
								         1 to: size - 1 do: [ :each |
										         stream nextPutAll: ('--v{1}:var(--v{2});' format: {
													          each.
													          (each + 1) }) ].
								         stream nextPutAll: ('--v{1}:{2}">' format: {
											          size.
											          last }) ]).
					self assert: size -> ((HTML5Styles on: page) isRendered: (page firstElementNamed: 'p')) equals: size -> expected ] ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testLongContents [
	"A text of a variable counts like one that the sheet writes itself."

	#( 9999 '--l:"{1}Save";content:var(--l)' 10000 '--l:"{1}Save";content:var(--l)' 200000 '--l:"{1}Save";content:var(--l)'
	   20000 '--l:url({1});content:var(--l) / "Save"' ) pairsDo: [ :size :style |
			| page found |
			page := HTML5Parser parse:
				        ('<style>p::before\{{1}\}</style><p>' format: { (style format: { (String new: size withAll: $a) }) }).
			found := (HTML5Styles on: page) contentOf: (page firstElementNamed: 'p') pseudo: 'before'.
			self assert: size -> (found last: 4) equals: size -> 'Save' ]
]

{ #category : 'tests' }
HTML5StylesTest >> testLongNesting [
	"What the rules around add to a selector counts, also for the selectors without an ampersand. The text that stands for the right one is short, and it finds at least as much."

	| page button |
	page := HTML5Parser parse: '<div class=x><button class=x></button></div>'.
	button := page firstElementNamed: 'button'.
	#( 6000 12000 ) do: [ :size |
			| outer |
			outer := '{1}, .x' format: { (String new: size withAll: $a) }.
			{
				((1 to: 120) collect: [ :each | 'button' ]).
				#( '&&' ).
				#( '.x & &' '&&' ).
				#( ':not(&) &' ).
				#( '> &' ) } do: [ :parts |
					| nesting |
					nesting := HTML5StyleNesting outer: outer parts: parts.
					self deny: nesting isExact.
					self assert: nesting text size < 10000.
					self assert: ((HTML5Selector on: nesting text) matches: button) ] ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testLongValues [
	"Variables in variables can make a very long text. It is wrong for display, but it is a value, so the text after the comma does not count."

	| page |
	page := HTML5Parser parse: (String streamContents: [ :stream |
				         stream nextPutAll: '<p style="display:var(--v1, none);'.
				         1 to: 60 do: [ :each |
						         stream nextPutAll: ('--v{1}:var(--v{2}) var(--v{2});' format: {
									          each.
									          (each + 1) }) ].
				         stream nextPutAll: '--v61:block">' ]).
	self assert: ((HTML5Styles on: page) isRendered: (page firstElementNamed: 'p'))
]

{ #category : 'tests' }
HTML5StylesTest >> testNamesOfVariables [
	"A capital letter in the name of a variable makes another variable. The rest has no such difference."

	self
		assertAll: #( '<p style="--Box:none; --box:block; display:var(--Box)" data-test>'
			   false '<p style="--Box:none; --box:block; display:var(--box)" data-test>'
			   true '<p style="--Box:none; display:var(--box)" data-test>' true '<style>p { DISPLAY: VAR(--Box) } div { --Box: NONE }</style><div><p data-test>'
			   false '<p style="--Box:VAR(--In); --In:none; display:var(--Box)" data-test>'
			   false '<div style="--Box:none"><p style="--Box:inherit; display:var(--Box)" data-test>'
			   false '<div style="--Box:none"><p style="--Box:initial; display:var(--Box)" data-test>'
			   true )
		with: [ :node | node styles isRendered: node element ]
]

{ #category : 'tests' }
HTML5StylesTest >> testNesting [
	"Each selector of the list gets the selector around, also one without an ampersand."

	#( #( 'b' ) ':is(p) b' #( '&' ) ':is(p)' #( '&.x' ) ':is(p).x' #( '.x &' ) '.x :is(p)' #( '&&' ) ':is(p):is(p)' #( 'b' '& i' )
	   ':is(p) b, :is(p) i' #( '> b' ) ':is(p) > b' #( '> &' ) ':is(p) > :is(p)' #( '[title="&"]' ) ':is(p) [title="&"]'
	   #( ':not(&)' ) ':not(:is(p))' #( 'b' '' ) '' ) pairsDo: [ :parts :expected |
			| nesting |
			nesting := HTML5StyleNesting outer: 'p' parts: parts.
			self assert: nesting isExact.
			self assert: parts -> nesting text equals: parts -> expected ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testOnlyDeclarationsThatCount [
	"A declaration that another one replaces makes no circle, also when a name or a text after a comma has the word revert in it."

	self
		assertAll: #( '<style>p{--x:var(--x);--revert:none;--x:var(--revert);display:var(--x,block)}</style><p data-test>'
			   false '<style>@layer a{p{--x:var(--x)}} @layer b{p{--ok:none;--x:var(--ok,revert-layer)}} p{display:var(--x,block)}</style><p data-test>'
			   false '<style>@layer a{p{--x:var(--x)}} @layer b{p{--x:var(--ok,revert-layer)}} p{display:var(--x,none)}</style><p data-test>'
			   false '<style>@layer a{p{--x:var(--y);--y:none}} @layer b{p{--x:var(--ok,revert-layer)}} p{display:var(--x,block)}</style><p data-test>'
			   false '<style>@layer a{p{--x:var(--y)}} @layer b{p{--x:var(--ok,revert-layer);--y:var(--x)}} p{display:var(--x,none)}</style><p data-test>'
			   false )
		with: [ :node | node styles isRendered: node element ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testOpacity [
	"The opacity is a number or a percentage, and not a length."

	self
		assertAll:
			#( '<p style="opacity:0" data-test>' false '<p style="opacity:0%" data-test>' false '<p style="opacity:0px" data-test>'
			   true '<p style="opacity:0;opacity:1px" data-test>' false '<p style="--o:0;opacity:var(--o)" data-test>'
			   false '<p style="--o:0px;opacity:var(--o)" data-test>' true '<p style="opacity:0;opacity:calc(1 / 2)" data-test>'
			   true '<p style="opacity:0;opacity:bogus" data-test>' false )
		with: [ :node | node styles isVisible: node element ]
]

{ #category : 'tests - cascade' }
HTML5StylesTest >> testOrder [
	"Each sheet hides the paragraph or not."

	self
		assertAll:
			#( '<style>p{display:none}</style><p data-test>' false '<style>p{display:none} p{display:block}</style><p data-test>'
			   true '<style>p.a{display:none} p{display:block}</style><p class=a data-test>'
			   false '<style>p{display:none!important} p.a{display:block}</style><p class=a data-test>'
			   false '<style>p{display:none}</style><p style="display:block" data-test>'
			   true '<style>p{display:none!important}</style><p style="display:block" data-test>'
			   false '<style>@layer a{#p{display:none}} p{display:block}</style><p id=p data-test>'
			   true '<style>@layer a{p{display:none!important}} #p{display:block!important}</style><p id=p data-test>'
			   false '<style>@layer a,b; @layer b{p{display:none}} @layer a{p{display:block}}</style><p data-test>'
			   false '<style>div{p{display:none}}</style><div><p data-test></div>'
			   false '<style>.a{&.b{display:none}}</style><p class="a b" data-test>'
			   false )
		with: [ :node | node styles isRendered: node element ]
]

{ #category : 'tests - reader' }
HTML5StylesTest >> testReadRules [

	self
		assert:
			((HTML5StyleReader new readSheet: 'a, b { display: none; color: red } /* x */ c { visibility: hidden !important }') collect: [
				 :each | each declarations collect: [ :one | one printString ] ])
		equals: #( #( 'display: none' ) #( 'display: none' ) #( 'visibility: hidden !important' ) )
]

{ #category : 'tests - cascade' }
HTML5StylesTest >> testShadowTreesHaveTheirOwnSheets [

	self
		assertAll: #( '<style>p{display:none}</style><div data-test><template shadowrootmode=open><p>x</p></template></div>'
			   true '<div data-test><template shadowrootmode=open><style>p{display:none}</style><p>x</p></template></div>'
			   false )
		with: [ :node | node styles isRendered: (node element shadowRoot firstElementNamed: 'p') ]
]

{ #category : 'tests - sheets' }
HTML5StylesTest >> testSheetForTheTurnedScreen [
	"A sheet that counts only on an upright screen is missing there, and not on the first screen."

	| page styles |
	page := HTML5Parser parse:
		        '<link rel=stylesheet href=a.css media="(orientation: portrait)"><link rel=stylesheet href=b.css media=print><p>x'.
	styles := HTML5Styles on: page.
	self assertEmpty: styles unreadSheets.
	self assert: styles isComplete.
	self deny: styles turned isComplete.
	self assert: styles allUnreadSheets equals: #( 'a.css' ).
	styles at: 'a.css' putSheet: 'p { display: none }'.
	self assertEmpty: styles allUnreadSheets.
	self assert: (styles isRendered: (page firstElementNamed: 'p')).
	self deny: (styles turned isRendered: (page firstElementNamed: 'p'))
]

{ #category : 'tests' }
HTML5StylesTest >> testSignsOfVariablesInStrings [
	"In a string or in an address, var( is no variable. So the rest of the value must be right."

	self assertContents:
		#( 'content:"var(--x)"' 'var(--x)' 'content:"a";content:"var(--x)" attr()' 'a' 'content:"a";content:"var(--x)" 5px'
		   'a' 'content:"a";content:url("var(--x)") attr(,)' 'a' 'content:url("var(--x)") / "x"' 'x' '--x:"b";content:"var(--x)" var(--x)'
		   'var(--x)b' '--x:"var(";content:var(--x) "b"' 'var(b' '--x:"b";content:"a";content:var(--x) attr()'
		   nil 'content:"a";content:"var(" var()' 'a' ).
	self deny: (HTML5StyleReader new isSupported: '(content: "var(--x)" attr())')
]

{ #category : 'tests' }
HTML5StylesTest >> testTypesOfAttributes [
	"An attr() with a type takes only an attribute that has this type. A number is no text."

	#( 'title' 'T' 'title, "x"' 'T' 'title raw-string' 'T' 'title type(<string>), "x"' 'x' 'data-text type(<string>)'
	   'text' 'data-empty type(<number>), "x"' 'x' 'data-word type(<number>), "x"' 'x' 'data-word type(<number>)'
	   nil 'data-number type(<number>), "x"' nil 'data-number number, "x"' nil 'data-number px, "x"' nil 'data-word px, "x"'
	   'x' 'data-number type(*), "x"' nil 'data-text type(*), "x"' nil 'none type(<number>), "x"' 'x' 'none type(<number>), attr(title)'
	   'T' 'none px' nil 'none' '' ) pairsDo: [ :arguments :expected |
			| page |
			page := HTML5Parser parse:
				        ('<style>p::before\{content:attr({1})\}</style><p title=T data-text="&quot;text&quot;" data-empty="" data-word=bad data-number=42>'
					         format: { arguments }).
			self
				assert: arguments -> ((HTML5Styles on: page) contentOf: (page firstElementNamed: 'p') pseudo: 'before')
				equals: arguments -> expected ]
]

{ #category : 'tests' }
HTML5StylesTest >> testUnknownText [
	"Only the reading that shows has a sign for the text that I cannot compute."

	#( 'counter(n)' 'open-quote' 'attr(title type(<color>))' 'env(a)' ) do: [ :content |
			| page paragraph styles |
			page := HTML5Parser parse: ('<style>p::before\{content:{1}\}</style><p title=red>' format: { content }).
			paragraph := page firstElementNamed: 'p'.
			styles := HTML5Styles on: page.
			self assert: content -> (styles contentOf: paragraph pseudo: 'before') equals: content -> nil.
			self assert: styles isUnsure.
			self assert: ((styles readAs: #hiding) contentOf: paragraph pseudo: 'before') isNil.
			self denyEmpty: ((styles readAs: #showing) contentOf: paragraph pseudo: 'before') ]
]

{ #category : 'tests - sheets' }
HTML5StylesTest >> testUnreadSheets [
	"The page names two sheets for the screen. I answer their addresses, until somebody gives me the text."

	| page styles paragraph |
	page := HTML5Parser parse:
		        '<link rel=stylesheet href=a.css><link rel=stylesheet href=print.css media=print><style>@import "b.css"; @import "print.css" print;</style><style>@import "b.css";</style><p>x'.
	paragraph := page firstElementNamed: 'p'.
	styles := HTML5Styles on: page.
	self assert: styles unreadSheets equals: #( 'a.css' 'b.css' ).
	self deny: styles isComplete.
	self assert: (styles isRendered: paragraph).
	styles at: 'a.css' putSheet: '@import "c.css"; p { display: none }'.
	self assert: styles unreadSheets equals: #( 'c.css' 'b.css' ).
	self deny: (styles isRendered: paragraph).
	styles ignoreUnreadSheets.
	self assert: styles isComplete.
	self assert: styles unreadSheets equals: #( 'c.css' 'b.css' )
]

{ #category : 'tests' }
HTML5StylesTest >> testVariables [

	self
		assertAll: #( '<p style="--a:none; display:var(--a)" data-test>' false '<p style="--a:block; display:var(--a)" data-test>'
			   true '<style>p { display: var(--a) } div { --a: none }</style><div><p data-test>'
			   false '<style>p { display: var(--a) }</style><p data-test>' true '<p style="display:var(--a, none)" data-test>'
			   false '<p style="display:var(--a, var(--b, none))" data-test>' false '<p style="--a:var(--b); --b:var(--a); display:var(--a)" data-test>'
			   true '<p style="display:var(--a) var(--b)" data-test>' true )
		with: [ :node | node styles isRendered: node element ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testVariablesOfParents [
	"A child gets the value of a variable, and not the var() in it."

	self
		assertAll: #( '<div style="--x:none;--box:var(--x)"><p style="--x:block;display:var(--box)" data-test>'
			   false '<div style="--x:block;--box:var(--x)"><p style="--x:none;display:var(--box)" data-test>'
			   true '<div style="--box:var(--x)"><p style="--x:none;display:var(--box)" data-test>'
			   true '<div style="--box:var(--x)"><p style="--x:block;display:var(--box, none)" data-test>'
			   false '<div style="--box:none"><p style="--box:var(--x, inherit);display:var(--box)" data-test>'
			   false '<div style="--box:none"><p style="--box:var(--x, initial);display:var(--box)" data-test>'
			   true )
		with: [ :node | node styles isRendered: node element ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testVariablesOfPseudoElements [
	"A pseudo-element has variables of its own, and those of its element where it declares none."

	#( '<style>p::before{--s:none;display:var(--s);content:"x"}</style><p>'
	   nil '<style>p{--s:none} p::before{--s:block;display:var(--s);content:"x"}</style><p>'
	   'x' '<style>p{--s:none} p::before{display:var(--s);content:"x"}</style><p>'
	   nil '<style>p{--s:none} p::after{--s:block} p::before{display:var(--s);content:"x"}</style><p>'
	   nil '<style>p{--s:none} p::before{--s:inherit;display:var(--s);content:"x"}</style><p>'
	   nil '<style>p{--s:none} p::before{--s:initial;display:var(--s);content:"x"}</style><p>'
	   'x' '<style>p{--a:none;--s:var(--a)} p::before{--a:block;display:var(--s);content:"x"}</style><p>'
	   nil '<style>p{--s:none} p::before{--s:var(--s);display:var(--s, block);content:"x"}</style><p>'
	   'x' '<style>p::before{--t:"x";content:var(--t)}</style><p>' 'x' '<style>p::before{content:"x";content:var(--t)}</style><p>'
	   nil '<style>p::before{content:var(--t, "X" / "Y")}</style><p>' 'Y' ) pairsDo: [ :html :expected |
			| page |
			page := HTML5Parser parse: html.
			self
				assert: html -> ((HTML5Styles on: page) contentOf: (page firstElementNamed: 'p') pseudo: 'before')
				equals: html -> expected ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testVariablesWithoutValue [
	"The text after the comma counts for a variable without a value, also when the value needs another one that is missing. An empty value is a value."

	self
		assertAll:
			#( '<p style="--a:var(--b); display:var(--a, none)" data-test>' false '<p style="--a:block var(--b); display:var(--a, none)" data-test>'
			   false '<p style="--a:var(--b, none); display:var(--a, block)" data-test>'
			   false '<p style="--a:; display:var(--a, none)" data-test>' true '<p style="--a:bogus; display:var(--a, none)" data-test>'
			   true '<p style="display:none; display:var(--a)" data-test>' true )
		with: [ :node | node styles isRendered: node element ]
]

{ #category : 'tests - boxes' }
HTML5StylesTest >> testVisible [

	self
		assertAll: #( '<p data-test>' true '<p style="opacity:0" data-test>' false '<p style="opacity:.5" data-test>'
			   true '<div style="position:absolute;top:-999em"><p data-test>' false '<div style="top:-999em"><p data-test>'
			   true '<p style="text-indent:-9999px" data-test>' false '<p style="position:absolute;clip:rect(0 0 0 0)" data-test>'
			   false '<p style="clip-path:inset(50%)" data-test>' false '<p style="width:1px;overflow:hidden" data-test>'
			   false '<p style="width:1px" data-test>' true )
		with: [ :node | node styles isVisible: node element ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testWordsOfDisplay [
	"Two words go together when one says how the box is in the page, and the other what is in the box."

	#( 'block' true 'block flow' true 'flow-root block' true 'inline list-item flow' true 'list-item' true 'inline-block'
	   true 'table-cell' true '-webkit-box' true 'inherit' true 'grid flex' false 'block inline' false 'block block' false 'none block'
	   false 'inline-block flow' false 'list-item grid' false 'table-cell block' false 'block inherit' false 'block bogus'
	   false 'block flow flow-root' false ) pairsDo: [ :text :expected |
		self assert: text -> (HTML5StyleReader new isSupported: ('(display: {1})' format: { text })) equals: text -> expected ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testWrongNamesOfVariables [
	"The name of a variable starts with two signs. A browser drops a declaration with another name, so the one before it counts. These names are also those of things that the styles remember."

	self
		assertAll: #( '<p style="display:var(inline)" data-test>' true '<p style="display:var(isRendered)" data-test>'
			   true '<p style="display:none; display:var(isRendered)" data-test>'
			   false '<p style="display:none; display:var()" data-test>' false '<p style="display:none; display:var(--)" data-test>'
			   false '<p style="display:none; display:var(--a block)" data-test>'
			   false '<p style="display:none; display:var(--a, var(b))" data-test>'
			   false '<p style="display:var( --a , none )" data-test>' false '<p style="display:var(--a, none" data-test>'
			   false )
		with: [ :node | node styles isRendered: node element ]
]
