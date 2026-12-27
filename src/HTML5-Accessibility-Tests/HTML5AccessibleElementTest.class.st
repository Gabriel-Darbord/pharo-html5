"
I test the roles of elements, what is hidden from a screen reader, and what can get the focus.
"
Class {
	#name : 'HTML5AccessibleElementTest',
	#superclass : 'HTML5AccessibilityTestCase',
	#category : 'HTML5-Accessibility-Tests-Tree',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Tree'
}

{ #category : 'tests' }
HTML5AccessibleElementTest >> testChildren [

	| node |
	node := self nodeIn: '<ul data-test aria-owns=c><li id=a><li id=b></ul><p id=c></p><i aria-owns=a></i>'.
	self assert: (node children collect: [ :each | each element id ]) equals: #( 'b' 'c' )
]

{ #category : 'tests' }
HTML5AccessibleElementTest >> testFocus [
	"The pairs say whether the element can get the focus, and whether the Tab key comes to it."

	self
		assertAll: #( '<p data-test>' #( false false ) '<p data-test tabindex=0>' #( true true ) '<p data-test tabindex=" -1x">'
			   #( true false ) '<p data-test tabindex=x>' #( false false ) '<a data-test>' #( false false ) '<a data-test href=x>'
			   #( true true ) '<a data-test href=x tabindex=-1>' #( true false ) '<input data-test>' #( true true ) '<input data-test type=hidden>'
			   #( false false ) '<input data-test disabled tabindex=0>' #( false false ) '<fieldset disabled><button data-test>'
			   #( false false ) '<button data-test hidden>' #( false false ) '<div inert><button data-test>'
			   #( false false ) '<details><summary data-test></details>' #( true true ) '<summary data-test>' #( false false )
			   '<div data-test contenteditable>' #( true true ) '<video data-test controls>' #( true true ) '<video data-test>'
			   #( false false ) )
		with: [ :node |
				{
					node isFocusable.
					node isReachable } ]
]

{ #category : 'tests' }
HTML5AccessibleElementTest >> testHidden [

	self
		assertAll:
			#( '<p data-test>' false '<p data-test hidden>' true '<div hidden><p data-test>' true '<div aria-hidden=true><p data-test>'
			   true '<div aria-hidden=false><p data-test>' false '<body aria-hidden=true><p data-test>'
			   false '<div style="visibility:hidden"><p data-test>' true '<div style="visibility:hidden"><p data-test style="visibility:visible">'
			   false '<div inert><p data-test>' true '<p data-test style="position:absolute;left:-9999px">'
			   false '<details><p data-test></details>' true '<details open><p data-test></details>'
			   false '<details><summary data-test></details>' false '<dialog data-test>' true '<dialog data-test open>'
			   false '<script data-test></script>' true '<span><i data-test></i><template shadowrootmode=open></template></span>'
			   true )
		with: [ :node | node isHidden ]
]

{ #category : 'tests' }
HTML5AccessibleElementTest >> testIncluded [

	self
		assertAll: #( '<p data-test>' true '<p data-test hidden>' false '<p data-test role=none>' false '<button><p data-test>'
			   false '<a href=x><p data-test>' true )
		with: [ :node | node isIncluded ]
]

{ #category : 'tests' }
HTML5AccessibleElementTest >> testNoMeaning [
	"A person can reach the element, or it has an ARIA attribute: then a screen reader gets it with its own role."

	self
		assertAll:
			#( '<nav data-test role=none>' 'none' '<nav data-test role=presentation>' 'none' '<nav data-test role=none aria-label=x>'
			   'navigation' '<nav data-test role=none tabindex=0>' 'navigation' '<button data-test role=none>'
			   'button' '<button data-test role=none disabled>' 'none' '<img data-test alt="" aria-label=x>'
			   'img' '<ul role=none><li data-test>' 'none' '<ul role=none><li data-test tabindex=0>'
			   'listitem' '<h1 data-test role=none aria-level=2>' 'none' )
		with: [ :node | node role ]
]

{ #category : 'tests' }
HTML5AccessibleElementTest >> testOwner [

	self
		assertAll:
			#( '<ul id=u aria-owns=x></ul><li id=x data-test>' 'u' '<ul id=u><li data-test>' 'u' '<div id=a aria-owns=b><p id=c aria-owns=a><b id=b data-test></b></p></div>'
			   'a' )
		with: [ :node | node owner element id ]
]

{ #category : 'tests' }
HTML5AccessibleElementTest >> testRoleAttribute [
	"The first role that a page may use counts."

	self
		assertAll: #( '<div data-test role=button>' 'button' '<div data-test role="nothing BUTTON link">'
			   'button' '<div data-test role=widget>' 'generic' '<nav data-test role="">' 'navigation' '<div data-test role=graphics-symbol>'
			   'graphics-symbol' '<div data-test role=doc-chapter>' 'doc-chapter' )
		with: [ :node | node role ]
]

{ #category : 'tests' }
HTML5AccessibleElementTest >> testRolesOfCells [

	self
		assertAll:
			#( '<table><tr><td data-test>x' 'cell' '<table role=grid><tr><td data-test>x' 'gridcell' '<table><tr><th data-test>x<th>y<tr><td>1<td>2'
			   'columnheader' '<table><tr><th data-test>x<td>y' 'rowheader' '<table><tr><th data-test scope=row>x<th>y'
			   'rowheader' '<table role=none><tr><td data-test>x' 'none' '<table role=none><tr><td data-test role=cell>x'
			   'cell' )
		with: [ :node | node role ]
]

{ #category : 'tests' }
HTML5AccessibleElementTest >> testRolesOfHTML [

	self
		assertAll:
			#( '<a data-test>' 'generic' '<a href=x data-test>' 'link' '<article><header data-test>' 'generic' '<header data-test>'
			   'banner' '<main><footer data-test>' 'generic' '<footer data-test>' 'contentinfo' '<section data-test>' 'generic' '<section data-test title=x>'
			   'region' '<aside data-test>' 'complementary' '<article><aside data-test>' 'generic' '<article><aside data-test aria-label=x>'
			   'complementary' '<h2 data-test>' 'heading' '<select data-test>' 'combobox' '<select data-test multiple>'
			   'listbox' '<select data-test size=3>' 'listbox' '<label data-test>' nil '<x-y data-test>' 'generic' '<img data-test src=x>'
			   'img' '<img data-test src=x alt="">' 'none' '<math data-test>' 'math' '<ul><li data-test>' 'listitem' )
		with: [ :node | node role ]
]

{ #category : 'tests' }
HTML5AccessibleElementTest >> testRolesOfInput [

	self
		assertAll: #( '<input data-test>' 'textbox' '<input data-test type=nothing>' 'textbox' '<input data-test type=search>'
			   'searchbox' '<input data-test type=number>' 'spinbutton' '<input data-test type=range>' 'slider' '<input data-test type=image>'
			   'button' '<input data-test type=radio>' 'radio' '<input data-test type=date>' nil '<input data-test type=password>'
			   nil '<input data-test list=l><datalist id=l></datalist>' 'combobox' '<input data-test list=l>' 'textbox' )
		with: [ :node | node role ]
]

{ #category : 'tests' }
HTML5AccessibleElementTest >> testRolesOfSVG [

	self
		assertAll: #( '<svg data-test>' 'graphics-document' '<svg><path data-test>' 'none' '<svg><path data-test aria-label=x>'
			   'graphics-symbol' '<svg><g data-test><title>x</title></g>' 'group' '<svg><g data-test><title> </title></g>'
			   'none' '<svg><a data-test href=x>' 'link' '<svg><defs data-test>' nil )
		with: [ :node | node role ]
]
