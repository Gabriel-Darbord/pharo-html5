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

{ #category : 'tests - reader' }
HTML5StylesTest >> testCutSheets [
	"A sheet can end at every place. The reader makes the best of it."

	| sheet |
	sheet := '@charset "a"; @import url("b.css") layer(x) supports(display: grid) print; @import (; @import url(c.css); @layer a, b;
@media (min-width: 3px) { p > a:not(.b) { display: none !important; --A: var(--b, none) } @supports not (a: b) { u { display: none } } }
@layer q { i { visibility: hidden } } b { display: var( --A ); c: "x" }'.
	0 to: sheet size do: [ :each |
			HTML5StyleReader new readSheet: (sheet first: each).
			HTML5StyleReader new readSheet: (sheet allButFirst: each).
			HTML5StyleReader new readDeclarations: (sheet allButFirst: each) ]
]

{ #category : 'tests - values' }
HTML5StylesTest >> testFontSize [

	self
		assertAll: #( '<p data-test>' 16 '<h1 data-test>' 32 '<div style="font-size:20px"><p style="font-size:150%" data-test>'
			   30 '<div style="font-size:20px"><p style="font-size:2rem" data-test>'
			   32 '<p style="font-size:10vw" data-test>' nil '<p style="font:italic 12px/1.5 serif" data-test>'
			   12 )
		with: [ :node | node styles fontSizeOf: node element ]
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

{ #category : 'tests - values' }
HTML5StylesTest >> testLengths [

	#( '1.5px' true '.5em' true '-3px' true '0' true '3' false 'px' false 'calc(1px + 2em)' true '1px 2px' false '' false ) pairsDo: [
		:text
		:expected | self assert: text -> (HTML5StyleLength isLength: text) equals: text -> expected ]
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
