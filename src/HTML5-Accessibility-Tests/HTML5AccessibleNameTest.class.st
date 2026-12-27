"
I test the names and descriptions that an HTML5AccessibleName finds.
"
Class {
	#name : 'HTML5AccessibleNameTest',
	#superclass : 'HTML5AccessibilityTestCase',
	#category : 'HTML5-Accessibility-Tests-Tree',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Tree'
}

{ #category : 'tests' }
HTML5AccessibleNameTest >> testCirclesEnd [
	"A page can send the search around in circles."

	self
		assertAll:
			#( '<button id=a data-test><b aria-labelledby=a>x</b></button>' 'x' '<section id=a data-test aria-labelledby=a>x</section>'
			   'x' '<label>a <input id=i data-test type=checkbox><label>b <input id=j type=checkbox aria-labelledby=i></label></label>'
			   'a b' '<b id=a role=button data-test aria-labelledby=b></b><b id=b role=button aria-labelledby=a></b>'
			   '' )
		with: [ :node | node name ]
]

{ #category : 'tests' }
HTML5AccessibleNameTest >> testContent [

	self
		assertAll: #( '<button data-test>a<b>b</b><span>c</span></button>' 'abc' '<button data-test>a<div>b</div>c<br>d</button>'
			   'a b c d' '<button data-test>  a 	 b  </button>' 'a b' '<button data-test><img alt=Save src=x></button>'
			   'Save' '<button data-test><svg><title>Save</title><desc>x</desc></svg></button>'
			   'Save' '<button data-test><b aria-label=Save>x</b></button>' 'Save' '<button data-test><b title=Save></b></button>'
			   'Save' '<button data-test><img alt="" src=x title=no></button>' '' '<button data-test>a<script>b</script><style>c</style></button>'
			   'a' '<div data-test>a</div>' '' '<nav data-test>a</nav>' '' )
		with: [ :node | node name ]
]

{ #category : 'tests' }
HTML5AccessibleNameTest >> testDescription [

	self
		assertAll: #( '<a href=x data-test aria-describedby="b a" title=t>n</a><p id=a>A</p><p id=b hidden>B</p>'
			   'B A' '<a href=x data-test aria-describedby=a title=t>n</a><p id=a></p>'
			   '' '<a href=x data-test aria-description=d title=t>n</a>' 'd' '<a href=x data-test title=t>n</a>'
			   't' '<a href=x data-test title=t></a>' '' '<table data-test><caption>c</caption></table>'
			   '' '<table data-test aria-label=n><caption>c</caption></table>' 'c' '<input type=submit data-test aria-label=n value=v>'
			   'v' '<details><summary data-test aria-label=n>c</summary></details>'
			   'c' '<svg data-test><title>n</title><desc>d</desc></svg>' 'd' )
		with: [ :node | node description ]
]

{ #category : 'tests' }
HTML5AccessibleNameTest >> testFieldsInALabel [
	"The text of a field in the label of another one is what a person entered. The field of the label itself is no part of it."

	self
		assertAll: #( '<label>Wait <input data-test type=checkbox title=x> for <input value=5 aria-label=number> days</label>'
			   'Wait for 5 days' '<label>Wait <input data-test type=checkbox> for <select><option>one<option selected>two</select> days</label>'
			   'Wait for two days' '<label>Wait <input data-test type=checkbox> for <b role=slider aria-valuenow=5 aria-valuetext=five></b> days</label>'
			   'Wait for five days' '<label>Wait <input data-test type=checkbox> for <b role=listbox><i role=option>1</i><i role=option aria-selected=true>2</i></b> days</label>'
			   'Wait for 2 days' )
		with: [ :node | node name ]
]

{ #category : 'tests' }
HTML5AccessibleNameTest >> testGeneratedContent [

	self
		assertAll: #( '<style>b::before{content:"1 "}b::after{content:" 3"}</style><button data-test><b>2</b></button>'
			   '1 2 3' '<style>b:before{content:attr(title)}</style><button data-test><b title=x></b></button>'
			   'x' '<style>b:before{content:"*" / "new"}</style><button data-test><b></b></button>'
			   'new' '<style>b:before{content:"*";display:none}</style><button data-test>a<b></b></button>'
			   'a' '<style>b:before{content:url(x.png)}</style><button data-test>a<b></b></button>'
			   'a' )
		with: [ :node | node name ]
]

{ #category : 'tests' }
HTML5AccessibleNameTest >> testHidden [
	"What is hidden does not count, unless a reference or a label goes to an element that is hidden itself."

	self
		assertAll:
			#( '<button data-test>Save <b hidden>all</b></button>' 'Save' '<button data-test>Save <b style="display:none">all</b></button>'
			   'Save' '<button data-test>Save <b style="visibility:hidden">all</b></button>'
			   'Save' '<button data-test>Save <b aria-hidden=true>all</b></button>'
			   'Save' '<button data-test>Save <b style="opacity:0">all</b></button>'
			   'Save all' '<style>.x{display:none}</style><label for=i>Name<b class=x>no</b></label><input id=i data-test>'
			   'Name' '<input data-test aria-labelledby=a><p id=a hidden>One <b hidden>two</b></p>'
			   'One two' '<input data-test aria-labelledby=a><p id=a>One <b hidden>two</b></p>'
			   'One' '<label for=i hidden>One</label><input id=i data-test>' 'One' '<button data-test hidden>Save</button>'
			   '' )
		with: [ :node | node name ]
]

{ #category : 'tests' }
HTML5AccessibleNameTest >> testLabelledBy [
	"The texts are in the order of the ids, not of the page. The element can name itself. A reference in a reference does not count. An element in two references counts once."

	self
		assertAll: #( '<b id=a>A</b><b id=b>B</b><button data-test aria-labelledby="b a"></button>'
			   'B A' '<button id=x data-test aria-label=Delete aria-labelledby="x f"></button><a id=f href=x>File</a>'
			   'Delete File' '<button data-test aria-labelledby=a>C</button><b id=a aria-labelledby=b>A</b><b id=b>B</b>'
			   'A' '<button data-test aria-labelledby=nothing>C</button>' 'C' '<button data-test aria-labelledby=a>C</button><b id=a></b>'
			   'C' '<p id=a>One <b id=b>Two</b></p><button data-test aria-labelledby="a b"></button>'
			   'One Two' '<p id=a>One <b id=b>Two</b></p><button data-test aria-labelledby="b a"></button>'
			   'Two One' '<b id=a>A</b><button data-test aria-labelledby="a a"></button>'
			   'A' )
		with: [ :node | node name ]
]

{ #category : 'tests' }
HTML5AccessibleNameTest >> testLabels [
	"A label with only white space says nothing."

	self
		assertAll: #( '<label for=i>One</label><label>Two <input id=i data-test></label>'
			   'One Two' '<label for=i>One</label><p id=i data-test>x</p>' '' '<label for=x>One <input data-test></label>'
			   '' '<label>One <input> <input data-test></label>' '' '<label for=i> </label><input id=i data-test type=submit value=Go>'
			   'Go' '<label for=i>&nbsp;</label><button id=i data-test>Go</button>'
			   'Go' '<label for=i> </label><input id=i data-test placeholder="&nbsp;" aria-placeholder=Go>'
			   'Go' )
		with: [ :node | node name ]
]

{ #category : 'tests' }
HTML5AccessibleNameTest >> testNamedByWhatIsAround [
	"The element is in the text that names it. After aria-labelledby its own text counts once. In a label it does not count, and the value of a field never does."

	self
		assertAll: #( '<p id=t><span data-test role=checkbox aria-labelledby=t>I agree to</span> the terms</p>'
			   'I agree to the terms' '<label>Pay <button data-test>now</button></label>'
			   'Pay' '<label>Delete <button data-test>Save</button> <b>all</b></label>'
			   'Delete all' '<label><button data-test>Save</button></label>' 'Save' '<label>Pay <input data-test value=now></label>'
			   'Pay' )
		with: [ :node | node name ]
]

{ #category : 'tests' }
HTML5AccessibleNameTest >> testNamesOfHTML [

	self
		assertAll: #( '<input type=submit data-test>' 'Submit' '<input type=reset data-test>' 'Reset' '<input type=button data-test>'
			   '' '<input type=button value=Go data-test>' 'Go' '<input type=image alt=Go data-test>' 'Go' '<input type=image data-test>'
			   'Submit Query' '<input type=image title=Go data-test>' 'Go' '<fieldset data-test><legend>Who</legend></fieldset>'
			   'Who' '<table data-test><caption>Who</caption></table>' 'Who' '<img data-test alt=x title=y>'
			   'x' '<img data-test title=y>' 'y' '<img data-test>' '' '<figure><img data-test><figcaption>Who</figcaption></figure>'
			   'Who' '<figure><img data-test> text<figcaption>Who</figcaption></figure>'
			   '' '<iframe data-test title=x></iframe>' 'x' '<map><area data-test href=x alt=y></map>'
			   'y' '<details><summary data-test>Who</summary></details>' 'Who' '<select><option data-test label=x>y</select>'
			   'x' '<abbr data-test title=x>y</abbr>' 'x' )
		with: [ :node | node name ]
]

{ #category : 'tests' }
HTML5AccessibleNameTest >> testNamesOfSVG [

	self
		assertAll: #( '<svg data-test><title>One</title></svg>' 'One' '<svg data-test aria-label=Two><title>One</title></svg>'
			   'Two' '<svg data-test title=x></svg>' '' '<svg><a data-test href=x><text>One</text></a></svg>'
			   'One' '<svg><a data-test href=x xlink:title=One><path/></a></svg>'
			   'One' )
		with: [ :node | node name ]
]

{ #category : 'tests' }
HTML5AccessibleNameTest >> testNoBreakSpaces [

	self
		assertAll: #( '<a data-test href=x>&nbsp;</a>' '' '<a data-test href=x>One&nbsp;&nbsp; two&nbsp;</a>'
			   'One two' '<a data-test href=x aria-label="&nbsp;">One</a>' 'One' )
		with: [ :node | node name ]
]

{ #category : 'tests' }
HTML5AccessibleNameTest >> testNoNameForSomeRoles [

	self
		assertAll:
			#( '<div data-test aria-label=x>a</div>' '' '<p data-test aria-label=x>a</p>' '' '<div role=group data-test aria-label=x>a</div>'
			   'x' )
		with: [ :node | node name ]
]

{ #category : 'tests' }
HTML5AccessibleNameTest >> testOrderOfSources [
	"Each page has one source less than the page before."

	self
		assertAll:
			#( '<p id=p>One</p><label for=i>Two</label><input id=i data-test aria-labelledby=p aria-label=Three title=Four placeholder=Five>'
			   #( 'One' labelledby ) '<label for=i>Two</label><input id=i data-test aria-labelledby=p aria-label=Three title=Four placeholder=Five>'
			   #( 'Three' ariaLabel ) '<label for=i>Two</label><input id=i data-test title=Four placeholder=Five>'
			   #( 'Two' host ) '<input data-test title=Four placeholder=Five>' #( 'Four' title ) '<input data-test placeholder=Five>'
			   #( 'Five' placeholder ) '<input data-test>' #( '' nil ) )
		with: [ :node |
				{
					node name.
					node nameSource } ]
]

{ #category : 'tests' }
HTML5AccessibleNameTest >> testPictureWithoutMeaning [
	"With an empty alt, the title of a picture is no name, not even that of the link around."

	self
		assertAll: #( '<img data-test alt="" title=y>' '' '<a data-test href=x title=Growth><img alt="" title=Loading></a>'
			   'Growth' '<a data-test href=x><img title=Loading></a>' 'Loading' )
		with: [ :node | node name ]
]

{ #category : 'tests' }
HTML5AccessibleNameTest >> testShadowTrees [

	self
		assertAll: #( '<button data-test><span>out<template shadowrootmode=open>in <slot></slot></template></span></button>'
			   'in out' '<button data-test><span>out<template shadowrootmode=open>in</template></span></button>'
			   'in' )
		with: [ :node | node name ]
]
