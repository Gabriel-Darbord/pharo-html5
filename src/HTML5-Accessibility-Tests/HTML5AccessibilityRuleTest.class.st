"
I test the rules where the cases of the W3C say nothing, and where a rule must not decide.

```st
HTML5AccessibilityRuleTest run: #testZoom
```
"
Class {
	#name : 'HTML5AccessibilityRuleTest',
	#superclass : 'HTML5AccessibilityTestCase',
	#category : 'HTML5-Accessibility-Tests-Rules',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Rules'
}

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> assert: aRule outcomes: pairs [
	"Each pair is a page and what the rule says of its elements, in the order of the page."

	pairs pairsDo: [ :page :expected |
		self assert: page -> ((self check: aRule on: page) collect: [ :each | each outcome ]) equals: page -> expected ]
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> check: aRule on: aString [

	^ aRule checkTree: (HTML5AccessibilityTree on: (HTML5Parser parse: aString))
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testAttributeAllowed [

	self
		assert: HTML5AriaAttributeAllowedRule
		outcomes:
			#( '<button aria-pressed=true>A</button>' #( #passed ) '<a href=/ aria-pressed=true>A</a>' #( #failed ) '<p aria-live=off>A'
			   #( #passed ) '<x-a aria-pressed=true></x-a>' #( #cannotTell ) '<button role=link aria-pressed=true>A</button>'
			   #( #cannotTell ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testAttributeExists [

	self
		assert: HTML5AriaAttributeExistsRule
		outcomes: #( '<p aria-live=off>' #( #passed ) '<p aria-foo=1 aria-label=A>' #( #failed #passed ) '<p aria-description=A>'
			   #( #cannotTell ) '<p>' #( #inapplicable ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testAttributeProhibited [

	self
		assert: HTML5AriaAttributeProhibitedRule
		outcomes:
			#( '<div aria-label=A>' #( #failed ) '<div aria-braillelabel=A>' #( #failed ) '<nav aria-label=A>' #( #passed ) '<x-a aria-label=A>'
			   #( #cannotTell ) '<div aria-label=A hidden>' #( #inapplicable ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testAttributeValue [

	self
		assert: HTML5AriaAttributeValueRule
		outcomes:
			#( '<p aria-live=polite>' #( #passed ) '<p aria-live=loud>' #( #failed ) '<p aria-level=x>' #( #failed ) '<p aria-hidden="">'
			   #( #inapplicable ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testAutocomplete [

	self
		assert: HTML5AutocompleteRule
		outcomes: #( '<input autocomplete=email>' #( #passed ) '<input autocomplete="section-a shipping street-address">'
			   #( #passed ) '<input autocomplete="work email">' #( #passed ) '<input autocomplete="work name">'
			   #( #failed ) '<input autocomplete="username webauthn">' #( #passed ) '<input autocomplete=webauthn>'
			   #( #failed ) '<input autocomplete="email shipping">' #( #failed ) '<input autocomplete=section-a>'
			   #( #failed ) '<input autocomplete=off>' #( #inapplicable ) '<input type=submit autocomplete=x>'
			   #( #inapplicable ) '<fieldset disabled><input autocomplete=x></fieldset>'
			   #( #inapplicable ) '<div aria-disabled=true><input autocomplete=x></div>'
			   #( #inapplicable ) '<div autocomplete=x>' #( #inapplicable ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testCellHeaders [

	self
		assert: HTML5CellHeadersRule
		outcomes: #( '<table><tr><th id=a>A<td headers=a>1</table>' #( #passed ) '<table><tr><th id=a>A<td headers="a b">1</table>'
			   #( #failed ) '<p id=a>A</p><table><tr><td headers=a>1</table>' #( #failed ) '<table><tr><td id=a headers=a>1</table>'
			   #( #failed ) '<table role=none><tr><td headers=a>1</table>' #( #inapplicable ) '<table><tr><td headers=" ">1</table>'
			   #( #inapplicable ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testChildren [

	self
		assert: HTML5RequiredChildrenRule
		outcomes:
			#( '<div role=list><p role=listitem></div>' #( #passed ) '<div role=list><p role=note></div>'
			   #( #failed ) '<div role=menu><p role=menuitem></p><hr></div>' #( #cannotTell ) '<div role=list><p role=listitem></p><x-a></x-a></div>'
			   #( #cannotTell ) '<div role=list aria-busy=true><p role=note></div>' #( #inapplicable ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testDecorative [

	self
		assert: HTML5DecorativeRule
		outcomes:
			#( '<img alt="">' #( #passed ) '<img alt="" tabindex=0>' #( #failed ) '<p role=none aria-label=A>' #( #failed ) '<p role=none hidden>'
			   #( #passed ) '<p>' #( #inapplicable ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testFlatElements [

	self
		assert: HTML5FocusInFlatElementRule
		outcomes:
			#( '<button><b>A</b></button>' #( #passed ) '<button><b tabindex=0>A</b></button>' #( #failed ) '<button><b tabindex=-1>A</b></button>'
			   #( #passed ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testHeaderCell [

	self
		assert: HTML5HeaderCellRule
		outcomes: #( '<table><tr><th>A<tr><td>1</table>' #( #passed ) '<table><tr><th>A<th>B<tr><td>1</table>'
			   #( #passed #failed ) '<table><tr><th><tr><td>1</table>' #( #inapplicable ) '<table aria-rowcount=9><tr><th>A</table>'
			   #( #cannotTell ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testHeaderCellInRoles [

	self
		assert: HTML5HeaderCellRule
		outcomes:
			#( '<div role=table><div role=row><b role=columnheader>A</b><b role=columnheader>B</b></div><div role=row><b role=cell>1</b></div></div>'
			   #( #passed #failed ) '<div role=table><div role=row><b role=columnheader>A</b><b role=columnheader>B</b></div><div role=row><b role=cell aria-colspan=2>1</b></div></div>'
			   #( #passed #passed ) '<div role=grid><div role=row><b role=rowheader>A</b></div><div role=row><b role=rowheader>B</b><b role=gridcell>1</b></div></div>'
			   #( #failed #passed ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testLabel [

	self
		assert: HTML5VisibleLabelRule
		outcomes: #( '<button aria-label="Send the letter">Send</button>' #( #passed ) '<button aria-label=Post>Send</button>'
			   #( #failed ) '<button aria-label="Sending">Send</button>' #( #failed ) '<button aria-label="To send now">Send <i>(fast)</i></button>'
			   #( #passed ) '<button aria-label="One two">One<br>two</button>' #( #passed ) '<button aria-label="One">One<b hidden>two</b></button>'
			   #( #passed ) '<button aria-label="One two">One<b>two</b></button>' #( #failed ) '<button aria-label="Close">x</button>'
			   #( #passed ) '<button>Send</button>' #( #inapplicable ) '<p aria-label=Post>Send</p>' #( #inapplicable ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testLabelInDoubt [
	"A sheet that nobody read, an abbreviation, and a writing without spaces."

	self assert: HTML5VisibleLabelRule outcomes: {
			'<link rel=stylesheet href=a.css><button aria-label=Find>search</button>'.
			#( #cannotTell ).
			'<button aria-label="Number 5">No. 5</button>'.
			#( #cannotTell ).
			('<button aria-label="{1}{2}">{1}</button>' format: {
					 (Character value: 16r9001) asString.
					 (Character value: 16r4FE1) asString }).
			#( #cannotTell ) }
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testLanguageOfPage [

	self
		assert: HTML5PageLanguageRule
		outcomes:
		#( '<html lang=en>' #( #passed ) '<html lang=" ">' #( #failed ) '<html>' #( #failed ) '<html xml:lang=en>' #( #failed ) ).
	self
		assert: HTML5PageLanguageTagRule
		outcomes:
		#( '<html lang=en-GB>x' #( #passed ) '<html lang=english>x' #( #failed ) '<html lang=xx>x' #( #failed ) '<html>x' #( #inapplicable ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testLanguageOfPart [

	self
		assert: HTML5PartLanguageTagRule
		outcomes: #( '<p lang=fr>Bonjour' #( #passed ) '<p lang=zz>Bonjour' #( #failed ) '<p lang=zz><b lang=fr>Bonjour</b>'
			   #( #passed ) '<p lang=zz>' #( #inapplicable ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testNames [

	self
		assert: HTML5ButtonNameRule
		outcomes:
			#( '<button>A</button>' #( #passed ) '<button><img src=a></button>' #( #failed ) '<input type=submit>' #( #passed )
			   '<input type=button>' #( #failed ) '<button hidden></button>' #( #inapplicable ) '<label for=i> </label><input id=i type=button value=Go>'
			   #( #passed ) ).
	self
		assert: HTML5FormFieldNameRule
		outcomes: #( '<label>A<input></label>' #( #passed ) '<input>' #( #failed ) '<label hidden>A<input></label>'
			   #( #inapplicable ) '<select></select><textarea title=B></textarea>' #( #failed #passed ) ).
	self
		assert: HTML5LinkNameRule
		outcomes: #( '<a href=/>A</a>' #( #passed ) '<a href=/></a>' #( #failed ) '<a></a>' #( #inapplicable ) ).
	self
		assert: HTML5ImageNameRule
		outcomes:
			#( '<img alt=A>' #( #passed ) '<img alt="">' #( #passed ) '<img alt=" ">' #( #failed ) '<img src=a.png>' #( #failed )
			   '<img aria-hidden=true>' #( #inapplicable ) ).
	self assert: HTML5ImageButtonNameRule outcomes: #( '<input type=image alt=A>' #( #passed ) '<input type=image>'
	   #( #failed ) ).
	self assert: HTML5FrameNameRule outcomes: #( '<iframe title=A></iframe>' #( #passed ) '<iframe></iframe>' #( #failed ) ).
	self assert: HTML5HeadingNameRule outcomes: #( '<h1>A</h1>' #( #passed ) '<h1></h1>' #( #failed ) ).
	self
		assert: HTML5SummaryNameRule
		outcomes: #( '<details open><summary>A</summary>B</details>' #( #passed ) '<details open><summary></summary>B</details>'
			   #( #failed ) ).
	self
		assert: HTML5DrawingNameRule
		outcomes:
		#( '<svg role=img><title>A</title></svg>' #( #passed ) '<svg role=img></svg>' #( #failed ) '<svg></svg>' #( #inapplicable ) ).
	self
		assert: HTML5MenuItemNameRule
		outcomes: #( '<ul role=menu><li role=menuitem>A</ul>' #( #passed ) '<ul role=menu><li role=menuitem></ul>'
			   #( #failed ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testObject [
	"Only a picture, a sound or a film needs a name, and the page does not always say what the file is."

	self
		assert: HTML5ObjectNameRule
		outcomes:
			#( '<object data=a.png title=A></object>' #( #passed ) '<object data=a.png></object>' #( #failed ) '<object data="a.png?b.html#c"></object>'
			   #( #failed ) '<object data=a type="video/mp4"></object>' #( #failed ) '<object data=a></object>' #( #cannotTell )
			   '<object data=a.html></object>' #( #inapplicable ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testOrientation [

	| page |
	page := '<style>@media (orientation: {1}) \{ p \{ {2} \} \}</style><p>A'.
	self assert: HTML5OrientationRule outcomes: {
			(page format: #( 'landscape' 'transform: rotate(90deg)' )).
			#( #failed ).
			(page format: #( 'portrait' 'rotate: -0.25turn' )).
			#( #failed ).
			(page format: #( 'portrait' 'transform: matrix(0, 1, -1, 0, 0, 0)' )).
			#( #failed ).
			(page format: #( 'portrait' 'transform: rotate3d(0, 0, 1, 270deg) scale(2)' )).
			#( #failed ).
			(page format: #( 'portrait' 'transform: rotate3d(1, 0, 0, 90deg)' )).
			#( #passed ).
			(page format: #( 'portrait' 'transform: rotate(180deg)' )).
			#( #passed ).
			(page format: #( 'portrait' 'transform: rotate(calc(1deg * 90))' )).
			#( #cannotTell ).
			(page format: #( 'portrait' 'color: red' )).
			#( #inapplicable ).
			'<style>p { transform: rotate(90deg) }</style><p>A'.
			#( #inapplicable ) }
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testParent [

	self
		assert: HTML5RequiredParentRule
		outcomes:
			#( '<div role=list><p role=listitem></div>' #( #passed ) '<p role=listitem>' #( #failed ) '<div id=a role=list aria-owns=b></div><p id=b role=listitem>'
			   #( #passed ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testRefresh [

	| page |
	page := '<meta http-equiv=refresh content="{1}">'.
	self assert: HTML5RefreshDelayRule outcomes: {
			(page format: #( '0; url=/' )).
			#( #passed ).
			(page format: #( ' 5' )).
			#( #failed ).
			(page format: #( '5.9,/' )).
			#( #failed ).
			(page format: #( '.5' )).
			#( #passed ).
			(page format: #( '72001' )).
			#( #passed ).
			(page format: #( '72000' )).
			#( #failed ).
			(page format: #( '-5' )).
			#( #inapplicable ).
			(page format: #( '5x' )).
			#( #inapplicable ).
			(page format: #( '' )).
			#( #inapplicable ).
			((page format: #( 'x' )) , (page format: #( '0' )) , (page format: #( '9' ))).
			#( #passed ) }.
	self assert: HTML5AnyRefreshDelayRule outcomes: {
			(page format: #( '72001' )).
			#( #failed ).
			(page format: #( '0' )).
			#( #passed ) }
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testRequiredAttributes [

	self
		assert: HTML5RequiredAttributesRule
		outcomes:
			#( '<p role=checkbox aria-checked=false>' #( #passed ) '<p role=checkbox>' #( #failed ) '<input type=checkbox role=switch>'
			   #( #passed ) '<hr role=separator>' #( #inapplicable ) '<p role=separator>' #( #passed ) '<p role=separator tabindex=0>'
			   #( #failed ) '<p role=combobox aria-expanded=false>' #( #cannotTell ) '<p role=combobox aria-expanded=true>'
			   #( #failed ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testRoleExists [

	self
		assert: HTML5RoleExistsRule
		outcomes: #( '<p role=note>' #( #passed ) '<p role="foo NOTE">' #( #passed ) '<p role=foo>' #( #failed ) '<p role=suggestion>'
			   #( #cannotTell ) '<p role="">' #( #inapplicable ) '<p role=foo hidden>' #( #inapplicable ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testSpacing [

	self
		assert: HTML5LetterSpacingRule
		outcomes: #( '<p style="letter-spacing: 0.12em !important">A' #( #passed ) '<p style="letter-spacing: 1px !important">A'
			   #( #failed ) '<p style="letter-spacing: 1px">A' #( #inapplicable ) '<p style="letter-spacing: calc(1px + 1em) !important">A'
			   #( #cannotTell ) '<link rel=stylesheet href=a.css><p style="letter-spacing: 1px !important">A'
			   #( #cannotTell ) '<link rel=stylesheet href=a.css><p style="letter-spacing: 1em !important">A'
			   #( #passed ) '<div style="letter-spacing: 1px !important"><p>A<p style="letter-spacing: 0">B'
			   #( #failed ) ).
	self
		assert: HTML5WordSpacingRule
		outcomes: #( '<p style="word-spacing: 0.15em !important">A' #( #failed ) '<p style="word-spacing: 0.16em !important">A'
			   #( #passed ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testTitle [

	self
		assert: HTML5PageTitleRule
		outcomes: #( '<title>A</title>' #( #passed ) '<title> </title>' #( #failed ) '' #( #failed ) '<svg><title>A</title></svg>'
			   #( #failed ) )
]

{ #category : 'tests' }
HTML5AccessibilityRuleTest >> testZoom [
	"Spaces can be around the equals sign."

	#( 'user-scalable=no' #failed 'user-scalable=yes, maximum-scale=2' #passed 'maximum-scale=1.9' #failed 'maximum-scale=-1'
	   #passed 'maximum-scale=yes' #failed 'user-scalable=' #inapplicable 'user-scalable=, maximum-scale=1'
	   #failed 'width=device-width' #inapplicable 'user-scalable = no' #failed 'maximum-scale= 2' #passed 'maximum-scale = 1'
	   #failed 'width=device-width user-scalable=no' #failed 'user-scalable x = no' #failed 'user-scalable, no' #inapplicable
	   ', ;= USER-SCALABLE==NO;' #failed 'user-scalable=no, user-scalable=yes' #passed ) pairsDo: [ :content :expected |
			self assert: HTML5ZoomRule outcomes: {
					('<meta name=viewport content="{1}">' format: { content }).
					{ expected } } ]
]
