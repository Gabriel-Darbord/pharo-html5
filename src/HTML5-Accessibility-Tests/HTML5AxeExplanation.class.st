"
I explain a sort of difference between this library and axe-core.

- kind is the kind of the differences: #fault, #role, #name or #hidden.
- statement says what the two answer, and reason says why.
- right is #library, #axe, or #open when the standard does not decide it.
- address is the page of the standard that decides, or where the question is open.
- condition is a block that takes an HTML5AxeDifference, and answers whether I explain it.

```smalltalk
HTML5AxeExplanation all size > 20 ""true""
```

To add one, write a method on my class side with the pragma `<explanation>`. The table in docs/accessibility.md has all of them. The class HTML5AccessibilityDocumentationTest compares the two.
"
Class {
	#name : 'HTML5AxeExplanation',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'statement',
		'reason',
		'right',
		'address',
		'condition'
	],
	#category : 'HTML5-Accessibility-Tests-Suites',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Suites'
}

{ #category : 'accessing' }
HTML5AxeExplanation class >> all [
	"Answer them in a fixed order. The first one that fits a difference explains it."

	^ ((Pragma allNamed: #explanation in: self class) sorted: [ :one :other | one method selector < other method selector ])
		  collect: [ :each | self perform: each method selector ]
]

{ #category : 'private' }
HTML5AxeExplanation class >> fault: aDifference isOneOf: someIds [
	"Answer whether only this library finds a fault, with these rules."

	^ aDifference theirs isEmpty and: [ aDifference ours allSatisfy: [ :each | someIds includes: each ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultInSummary [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'axe-core finds a link or a button in a `summary`, and takes it for a fault.'
		  reason: 'The rule of the W3C looks at roles that let a reader see no element inside. HTML-AAM gives `summary` no role.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/307n5z/'
		  when: [ :difference |
			  (self otherFault: difference is: #( 'nested-interactive' )) and: [ difference element element isHTMLNamed: 'summary' ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfAttributeForRole [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'This library finds an `aria-expanded` that the role does not have, for example on a `nav` (5c01ea).'
		  reason: 'ARIA 1.2 names the roles that have the attribute. axe-core allows it on some more.'
		  right: #library
		  address: 'https://www.w3.org/TR/wai-aria-1.2/#aria-expanded'
		  when: [ :difference |
			  (self fault: difference isOneOf: #( '5c01ea' )) and: [ difference element element includesAttribute: 'aria-expanded' ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfBlankLanguage [

	<explanation>
	^ self
		  kind: #fault
		  statement:
		  'For `lang=" "`, axe-core finds that the page has no language, and that the language is wrong. This library finds only the first.'
		  reason: 'The rule about a wrong language (bf051a) does not look at a value of spaces.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/bf051a/'
		  when: [ :difference |
				  (self otherFault: difference is: #( 'html-lang-valid' )) and: [
					  (difference element element includesAttribute: 'lang') and: [ (difference element attributeAt: 'lang') isAllSeparators ] ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfFieldInWidget [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'axe-core finds that a checkbox in an element with `role="menuitemcheckbox"` has no label.'
		  reason:
		  'What is in such an element is no element for a reader, so the rule e086e5 does not apply. This library finds the fault with another rule, 307n5z.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/307n5z/'
		  when: [ :difference | (self otherFault: difference is: #( 'label' )) and: [ difference element isInFlatElement ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfFieldName [

	<explanation>
	^ self
		  kind: #fault
		  statement:
		  'This library finds a field without a name (e086e5) that axe-core does not: the second of two fields with one `id`, or the list that a `combobox` opens.'
		  reason: 'A label belongs to the first element with the `id`. The rule of the W3C has no exception for the list.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/e086e5/'
		  when: [ :difference |
				  (self fault: difference isOneOf: #( 'e086e5' )) and: [
					  difference element role = 'listbox' or: [ self isSecondWithItsId: difference element element ] ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfFocusInPicture [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'This library finds an element with `tabindex="0"` in an element with `role="img"` (307n5z).'
		  reason: 'The rule of the W3C counts each element that takes the focus. axe-core counts only some of them.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/307n5z/'
		  when: [ :difference |
				  (self fault: difference isOneOf: #( '307n5z' )) and: [
					  difference element explicitRole = 'img' and: [ (difference element element querySelector: '[tabindex="0"]') isNotNil ] ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfFocusableNone [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'This library finds a fault in an `iframe` with `role="none"` (46ca7f).'
		  reason: 'A reader reaches it with the keyboard, so its role conflicts with it.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/46ca7f/'
		  when: [ :difference |
		  (self fault: difference isOneOf: #( '46ca7f' )) and: [ self is: difference element oneOf: #( 'iframe' ) ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfFormula [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'axe-core finds that a link has no name, when it holds only a formula in MathML.'
		  reason: 'The text of the formula is the name.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/c487ae/'
		  when: [ :difference |
			  (self otherFault: difference is: #( 'link-name' )) and: [ (difference element element querySelector: 'math') isNotNil ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfHiddenLabel [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'axe-core finds that a field has no label, when its `label` is hidden.'
		  reason: 'The label still gives the name, and the rule of the W3C asks for a name.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/e086e5/'
		  when: [ :difference |
				  (self otherFault: difference is: #( 'label' )) and: [
					  difference element name isNotEmpty and: [ self hasHiddenLabel: difference element ] ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfHiddenSpacing [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'axe-core finds a fixed distance of letters, words or lines in a text that nobody sees.'
		  reason: 'The rules of the W3C look at visible text only.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/24afc2/'
		  when: [ :difference |
				  (self otherFault: difference is: #( 'avoid-inline-spacing' )) and: [
					  (difference element tree styles isVisible: difference element element) not ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfLinkAsButton [

	<explanation>
	^ self
		  kind: #fault
		  statement:
		  'For `<a role="button">` without a name, this library names the rule for buttons (97a4e1), and axe-core the one for links.'
		  reason: 'The element has the role `button`. Both find the fault.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/97a4e1/'
		  when: [ :difference | difference ours = #( '97a4e1' ) and: [ difference theirs = #( 'link-name' ) ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfLinkInDrawing [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'axe-core finds a link without a name in an `svg`.'
		  reason: 'The rule of the W3C looks at links of HTML only.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/c487ae/'
		  when: [ :difference | (self otherFault: difference is: #( 'link-name' )) and: [ difference element element isSVG ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfListWithoutItems [

	<explanation>
	^ self
		  kind: #fault
		  statement:
		  'This library finds a fault in a `ul`, an `ol`, a `menu` or a `dir` without an item, and in a `tbody` without a row, when it holds other elements (bc4a75).'
		  reason: 'The rule of the W3C counts the role that HTML gives, too. axe-core looks only at a `role` attribute here.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/bc4a75/'
		  when: [ :difference |
				  (self fault: difference isOneOf: #( 'bc4a75' )) and: [
					  difference element explicitRole isNil and: [ self is: difference element oneOf: #( 'ul' 'ol' 'menu' 'dir' 'tbody' ) ] ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfOldFrame [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'axe-core finds that a `frame` in a `frameset` has no name.'
		  reason: 'The rule of the W3C speaks of `iframe` only. HTML has no `frame` any more.'
		  right: #open
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/cae760/'
		  when: [ :difference |
		  (self otherFault: difference is: #( 'frame-title' )) and: [ difference element element isHTMLNamed: 'frame' ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfOldRole [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'axe-core finds a fault in a role that a standard advises against, such as `doc-biblioentry`.'
		  reason: 'The rule of the W3C asks only whether the role exists.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/674b10/'
		  when: [ :difference |
				  (self otherFault: difference is: #( 'aria-deprecated-role' )) and: [
					  #( 'directory' 'doc-biblioentry' 'doc-endnote' ) includes: difference element explicitRole ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfOrientation [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'axe-core does not find some pages that turn their content back when a person turns the device (b33eff).'
		  reason: 'It does not read each way to write the rotation, such as `matrix3d()`.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/b33eff/'
		  when: [ :difference |
				  (self fault: difference isOneOf: #( 'b33eff' )) and: [
						  difference isDoubt not and: [
							  (difference element tree styles declarationOf: 'transform' for: difference element element) isNotNil ] ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfParentInLiveElement [

	<explanation>
	^ self
		  kind: #fault
		  statement:
		  'This library finds an item that is not right in its list, but in an element with `aria-live` in the list (ff89c9).'
		  reason: 'The rule of the W3C lets only elements between the two that say nothing to a reader, and `aria-live` says something.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/ff89c9/'
		  when: [ :difference |
				  (self fault: difference isOneOf: #( 'ff89c9' )) and: [
					  difference element readerParent ifNil: [ false ] ifNotNil: [ :parent | parent element includesAttribute: 'aria-live' ] ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfParentMadeByScript [

	<explanation>
	^ self
		  kind: #fault
		  statement:
		  'axe-core finds that a role is not in the parent that it needs, when it is in an element that a script defines, such as `my-menu`. This library says that it cannot tell.'
		  reason: 'The script can give a role to the element. The page alone does not say it.'
		  right: #library
		  address: 'https://www.w3.org/TR/html-aam-1.0/#el-autonomous-custom-element'
		  when: [ :difference |
				  difference isDoubt and: [
						  (self otherFault: difference is: #( 'aria-required-parent' )) and: [
								  difference element element ancestors anySatisfy: [ :each |
									  each isElement and: [ (difference element tree at: each) isMadeByScript ] ] ] ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfParentRole [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'axe-core finds that a `li` with `role="listitem"` is in no list.'
		  reason: 'The rule of the W3C (ff89c9) does not look at a role that HTML gives anyway.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/ff89c9/'
		  when: [ :difference |
				  (self otherFault: difference is: #( 'aria-required-parent' )) and: [
					  difference element explicitRole isNotNil and: [ difference element explicitRole = difference element implicitRole ] ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfPictureAsButton [

	<explanation>
	^ self
		  kind: #fault
		  statement:
		  'axe-core finds a fault in a picture with an empty `alt` and another role, such as `<img alt="" role="button" tabindex="0">`.'
		  reason: 'The rule of the W3C looks at an element that the page marks as decoration. The other role counts here.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/46ca7f/'
		  when: [ :difference |
			  (self otherFault: difference is: #( 'presentation-role-conflict' )) and: [ difference element explicitRole isNotNil ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfProhibitedName [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'axe-core finds a forbidden `aria-label` on a `label`, and on an `svg` with `role="none"`.'
		  reason:
		  'The rule of the W3C looks at elements with a role, and a `label` has none. With an `aria-label`, browsers ignore `role="none"`, and the `svg` may have a name.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/kb1m8s/'
		  when: [ :difference |
				  (self otherFault: difference is: #( 'aria-prohibited-attr' )) and: [
						  (difference element element includesAttribute: 'aria-label') and: [
								  ((self is: difference element oneOf: #( 'label' )) and: [ difference element role isNil ]) or: [
									  difference element element isSVG and: [ #( 'none' 'presentation' ) includes: (difference element attributeAt: 'role') ] ] ] ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfReference [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'axe-core finds a fault in an `aria-owns` or an `aria-controls` that names no element in the same tree.'
		  reason:
		  'The rule of the W3C (6a7281) asks only whether the value can be a list of ids. It says that the elements need not exist.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/6a7281/'
		  when: [ :difference |
				  (self otherFault: difference is: #( 'aria-valid-attr-value' )) and: [
						  #( 'aria-owns' 'aria-controls' ) anySatisfy: [ :each |
								  (difference element attributeAt: each) substrings size
								  > (difference element tree elementsNamedBy: each of: difference element element) size ] ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfRefresh [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'axe-core finds a fault in the second `meta` element that loads the page again.'
		  reason: 'A browser obeys only the first one with a right value, and the rule of the W3C looks at that one.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/bc659a/'
		  when: [ :difference |
				  (self otherFault: difference is: #( 'meta-refresh' 'meta-refresh-no-exceptions' )) and: [
					  (difference element element root querySelector: 'meta[http-equiv="refresh" i]') ~~ difference element element ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfRequiredState [

	<explanation>
	^ self
		  kind: #fault
		  statement:
		  'This library finds that a `treeitem` lacks `aria-selected` (4e8ab6). When the `treeitem` is in a `group`, axe-core finds that it is in no `tree`.'
		  reason:
		  'ARIA 1.2 marks the attribute as required in the table of the role. It names the `group` as a right parent of a `treeitem`.'
		  right: #library
		  address: 'https://www.w3.org/TR/wai-aria-1.2/#treeitem'
		  when: [ :difference |
				  difference element role = 'treeitem' and: [
						  (difference ours allSatisfy: [ :each | each = '4e8ab6' ]) and: [
								  difference theirs isEmpty or: [
									  difference theirs asArray = #( 'aria-required-parent' ) and: [ difference element readerParent role = 'group' ] ] ] ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfTableCells [

	<explanation>
	^ self
		  kind: #fault
		  statement:
		  'This library names each cell (a25f45) or header (d0f69e) of a table that has a fault. axe-core names the table, or finds no fault.'
		  reason:
		  'The rules of the W3C speak of the cell and of the header. axe-core does not look at some tables, such as those with one header only.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/a25f45/'
		  when: [ :difference |
				  (self fault: difference isOneOf: #( 'a25f45' 'd0f69e' )) or: [
						  (self otherFault: difference is: #( 'td-headers-attr' )) and: [
								  ((HTML5AccessibilityRule ruleWithId: 'a25f45') checkTree: difference element tree) anySatisfy: [ :each |
									  each isFailed and: [ each element ancestors includes: difference element element ] ] ] ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfTitleInContent [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'axe-core finds that a heading has no name, when only the `title` of an element in it gives the name.'
		  reason: 'The standard takes the `title` of an element in the content that has no other text.'
		  right: #library
		  address: 'https://www.w3.org/TR/accname-1.2/#comp_tooltip'
		  when: [ :difference |
		  (self otherFault: difference is: #( 'empty-heading' )) and: [ (self titlesInNameOf: difference) isNotEmpty ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultOfUndefinedValue [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'axe-core finds a fault in `aria-expanded="undefined"`.'
		  reason: 'ARIA has the value `undefined` for this attribute.'
		  right: #library
		  address: 'https://www.w3.org/TR/wai-aria-1.2/#aria-expanded'
		  when: [ :difference |
				  (self otherFault: difference is: #( 'aria-valid-attr-value' )) and: [
					  (difference element attributeAt: 'aria-expanded') = 'undefined' ] ]
]

{ #category : 'faults' }
HTML5AxeExplanation class >> faultWithDoubt [

	<explanation>
	^ self
		  kind: #fault
		  statement: 'This library finds a fault, and axe-core says that it cannot tell.'
		  reason:
		  'axe-core asks a person about the label in a name (2ee8b8), about an `object` (8fc3b6), and about the orientation (b33eff). This library decides them as the cases of the W3C do.'
		  right: #library
		  address: 'https://www.w3.org/WAI/standards-guidelines/act/rules/2ee8b8/'
		  when: [ :difference | difference isDoubt and: [ self fault: difference isOneOf: #( '2ee8b8' '8fc3b6' 'b33eff' ) ] ]
]

{ #category : 'accessing' }
HTML5AxeExplanation class >> for: aDifference [
	"Answer nil when nobody has explained the difference."

	^ self all detect: [ :each | each explains: aDifference ] ifNone: [ nil ]
]

{ #category : 'private' }
HTML5AxeExplanation class >> hasHiddenLabel: anAccessibleElement [

	^ (anAccessibleElement tree labelsOf: anAccessibleElement element) anySatisfy: [ :each | anAccessibleElement tree isHidden: each ]
]

{ #category : 'hidden elements' }
HTML5AxeExplanation class >> hiddenArea [

	<explanation>
	^ self
		  kind: #hidden
		  statement: 'axe-core hides an `area` that is in no `map` of a picture.'
		  reason: 'No standard says it, and this library gives such an `area` the role `generic`. No rule looks at it.'
		  right: #open
		  address: 'https://www.w3.org/TR/html-aam-1.0/#el-area-no-href'
		  when: [ :difference | difference theirs and: [ difference element element isHTMLNamed: 'area' ] ]
]

{ #category : 'hidden elements' }
HTML5AxeExplanation class >> hiddenAudio [

	<explanation>
	^ self
		  kind: #hidden
		  statement: 'axe-core takes an `audio` without `controls` for an element that a reader finds.'
		  reason: 'HTML hides it with `display: none`.'
		  right: #library
		  address: 'https://html.spec.whatwg.org/multipage/rendering.html#hidden-elements'
		  when: [ :difference | difference ours and: [ difference element element isHTMLNamed: 'audio' ] ]
]

{ #category : 'hidden elements' }
HTML5AxeExplanation class >> hiddenForScripts [

	<explanation>
	^ self
		  kind: #hidden
		  statement: 'axe-core hides `noscript` and what is in it.'
		  reason:
		  'jsdom always hides it. In this comparison the page is read as a browser without scripts reads it, and such a browser shows the text.'
		  right: #library
		  address: 'https://html.spec.whatwg.org/multipage/scripting.html#the-noscript-element'
		  when: [ :difference |
				  difference theirs and: [
						  (difference element element isHTMLNamed: 'noscript') or: [
							  difference element element ancestors anySatisfy: [ :each | each isElement and: [ each isHTMLNamed: 'noscript' ] ] ] ] ]
]

{ #category : 'hidden elements' }
HTML5AxeExplanation class >> hiddenOnSmallScreen [

	<explanation>
	^ self
		  kind: #hidden
		  statement: 'axe-core hides an element that the page hides only on a small screen.'
		  reason:
		  'jsdom does not know the size of the screen, and applies each `@media` rule about the size. This library takes the size of a common screen.'
		  right: #library
		  address: 'https://www.w3.org/TR/mediaqueries-4/#width'
		  when: [ :difference | difference theirs and: [ self isHiddenOnSmallScreen: difference element ] ]
]

{ #category : 'hidden elements' }
HTML5AxeExplanation class >> hiddenWithoutBox [

	<explanation>
	^ self
		  kind: #hidden
		  statement:
		  'axe-core takes `source`, `track`, and the `title`, `defs`, `symbol`, `mask`, `clipPath` and gradients of SVG for elements that a reader finds.'
		  reason: 'Browsers draw no box for them, so a reader does not find them.'
		  right: #library
		  address: 'https://www.w3.org/TR/svg-aam-1.0/#exclude_elements'
		  when: [ :difference |
				  difference ours and: [
						  | element |
						  element := difference element element.
						  element isSVG or: [ (element isHTMLNamed: 'source') or: [ element isHTMLNamed: 'track' ] ] ] ]
]

{ #category : 'private' }
HTML5AxeExplanation class >> is: anAccessibleElement in: someRoles [
	"Answer whether an element around it says one of these roles."

	^ anAccessibleElement element ancestors anySatisfy: [ :each |
		  each isElement and: [ someRoles includes: (anAccessibleElement tree at: each) explicitRole ] ]
]

{ #category : 'private' }
HTML5AxeExplanation class >> is: anAccessibleElement oneOf: someNames [
	"Answer whether it is an element of HTML with one of these names."

	^ someNames anySatisfy: [ :each | anAccessibleElement element isHTMLNamed: each ]
]

{ #category : 'private' }
HTML5AxeExplanation class >> isHiddenOnSmallScreen: anAccessibleElement [

	^ (anAccessibleElement tree styles isRendered: anAccessibleElement element) and: [
			  #( 320 800 1100 ) anySatisfy: [ :each |
					  | styles |
					  styles := HTML5Styles on: anAccessibleElement element root.
					  styles screen: (HTML5StyleScreen new
							   width: each height: 800;
							   yourself).
					  (styles isRendered: anAccessibleElement element) not ] ]
]

{ #category : 'private' }
HTML5AxeExplanation class >> isSecondWithItsId: anElement [

	| id |
	id := anElement attributeAt: 'id' ifAbsent: [ ^ false ].
	^ (anElement root elementsSelect: [ :each | (each attributeAt: 'id') = id ]) first ~~ anElement
]

{ #category : 'private' }
HTML5AxeExplanation class >> kind: aSymbol statement: aString reason: anotherString right: aName address: anAddress when: aBlock [

	^ self new
		  kind: aSymbol
		  statement: aString
		  reason: anotherString
		  right: aName
		  address: anAddress
		  condition: aBlock
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameAtOtherWidth [

	<explanation>
	^ self
		  kind: #name
		  statement: 'axe-core leaves out a text that the page hides only on a small screen.'
		  reason: 'jsdom does not know the size of the screen, and applies each `@media` rule about the size.'
		  right: #library
		  address: 'https://www.w3.org/TR/mediaqueries-4/#width'
		  when: [ :difference |
				  difference ours isNotEmpty and: [
						  (difference element element elementsSelect: [ :each | true ]) anySatisfy: [ :each |
							  self isHiddenOnSmallScreen: (difference element tree at: each) ] ] ]
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameFromHiddenLabel [

	<explanation>
	^ self
		  kind: #name
		  statement: 'axe-core does not count a `label` that is hidden, for example in a closed `details`.'
		  reason: 'The standard counts what a page names as the label, even when it is hidden.'
		  right: #library
		  address: 'https://www.w3.org/TR/accname-1.2/#comp_hidden_not_referenced'
		  when: [ :difference |
		  difference theirs isEmpty and: [ difference ours isNotEmpty and: [ self hasHiddenLabel: difference element ] ] ]
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameFromTableSummary [

	<explanation>
	^ self
		  kind: #name
		  statement: 'axe-core takes the `summary` of a `table` as its name, and puts it in the name of a cell around the table.'
		  reason: 'HTML-AAM takes the `caption` and the `title` for the name. It does not take the `summary`.'
		  right: #library
		  address: 'https://www.w3.org/TR/html-aam-1.0/#table-element-accessible-name-computation'
		  when: [ :difference |
				  | element |
				  element := difference element element.
				  { element } , (element elementsSelect: [ :each | true ]) anySatisfy: [ :each |
						  (each isHTMLNamed: 'table') and: [
								  | summary |
								  summary := each attributeAt: 'summary' ifAbsent: [ '' ].
								  summary isNotEmpty and: [
									  (difference theirs includesSubstring: summary) and: [ (difference ours includesSubstring: summary) not ] ] ] ] ]
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameFromTitleInContent [

	<explanation>
	^ self
		  kind: #name
		  statement:
		  'When an element in the content holds only spaces or hidden elements, axe-core leaves out the `title` of this element.'
		  reason: 'The standard takes the `title` of an element in the content that has no other text.'
		  right: #library
		  address: 'https://www.w3.org/TR/accname-1.2/#comp_tooltip'
		  when: [ :difference |
		  (self titlesInNameOf: difference) anySatisfy: [ :each | (difference theirs includesSubstring: each) not ] ]
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameFromTitleOrPlaceholder [

	<explanation>
	^ self
		  kind: #name
		  statement: 'When a field has a `title` and a `placeholder`, axe-core takes the `placeholder`.'
		  reason: 'HTML-AAM takes the `title` first.'
		  right: #library
		  address: 'https://www.w3.org/TR/html-aam-1.0/#accname-computation'
		  when: [ :difference |
			  difference element nameSource == #title and: [ difference theirs = (difference element attributeAt: 'placeholder') ] ]
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameInOtherEncoding [

	<explanation>
	^ self
		  kind: #name
		  statement: 'A page says its encoding only after the first 1,024 bytes, and jsdom reads "Ã§" where the page has "ç".'
		  reason: 'HTML lets the parser change the encoding when it finds the `meta` element later. jsdom does not do it.'
		  right: #library
		  address: 'https://html.spec.whatwg.org/multipage/parsing.html#changing-the-encoding-while-parsing'
		  when: [ :difference | difference ours utf8Encoded asString = difference theirs ]
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameNotFromContent [

	<explanation>
	^ self
		  kind: #name
		  statement:
		  'axe-core answers the text in a `div`, a `p`, a `li`, a `table`, a `label`, and others. This library answers their `title`, or no name.'
		  reason:
		  'ARIA gives these roles no name from the content. A reader reads the text in them as text. axe-core has the text too, but none of its rules takes it for a name.'
		  right: #library
		  address: 'https://www.w3.org/TR/wai-aria-1.2/#namefromcontent'
		  when: [ :difference |
				  difference element takesNameFromContent not and: [
					  difference theirs isNotEmpty and: [ difference ours isEmpty or: [ difference element nameSource == #title ] ] ] ]
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameOfEmptySubmitButton [

	<explanation>
	^ self
		  kind: #name
		  statement: 'axe-core says "Submit" for a button such as `<input type="submit" value="">`, and "Reset" with the type `reset`.'
		  reason:
		  'HTML-AAM takes the word of the browser only when there is no `value`. With an empty one, the browser shows an empty button.'
		  right: #library
		  address: 'https://www.w3.org/TR/html-aam-1.0/#accname-computation'
		  when: [ :difference |
				  (difference element element includesAttribute: 'value') and: [
					  difference ours isEmpty and: [ #( 'Submit' 'Reset' ) includes: difference theirs ] ] ]
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameOfOptionGroup [

	<explanation>
	^ self
		  kind: #name
		  statement: 'axe-core gives no name to an `optgroup` with a `label`.'
		  reason: 'HTML shows the `label` as the name of the group.'
		  right: #library
		  address: 'https://html.spec.whatwg.org/multipage/form-elements.html#the-optgroup-element'
		  when: [ :difference |
			  (difference element element isHTMLNamed: 'optgroup') and: [ difference ours = (difference element attributeAt: 'label') ] ]
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameOfPictureButton [

	<explanation>
	^ self
		  kind: #name
		  statement: 'axe-core says "Submit" for a button with a picture that has no `alt`. This library says "Submit Query".'
		  reason: 'HTML-AAM asks for the words that the browser shows without the picture. Its example is "Submit Query".'
		  right: #library
		  address: 'https://www.w3.org/TR/html-aam-1.0/#accname-computation'
		  when: [ :difference | difference ours = 'Submit Query' and: [ difference theirs = 'Submit' ] ]
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameWithFields [

	<explanation>
	^ self
		  kind: #name
		  statement: 'In the name of a cell or of a row, a field gives its value here, and its label in axe-core.'
		  reason: 'The standard speaks of a field in a label, where the value counts. It does not speak of a field in a cell.'
		  right: #open
		  address: 'https://www.w3.org/TR/accname-1.2/#comp_embedded_control'
		  when: [ :difference |
				  (#( 'cell' 'row' ) includes: difference element role) and: [
					  (difference element element querySelector: 'select, input, textarea') isNotNil ] ]
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameWithGeneratedText [

	<explanation>
	^ self
		  kind: #name
		  statement: 'axe-core leaves out the text that a style sheet adds with `::before` and `::after`.'
		  reason: 'The standard counts it.'
		  right: #library
		  address: 'https://www.w3.org/TR/accname-1.2/#computation-steps'
		  when: [ :difference |
				  | styles element |
				  styles := difference element tree styles.
				  element := difference element element.
				  difference ours isNotEmpty and: [
						  { element } , (element elementsSelect: [ :each | true ]) anySatisfy: [ :each |
							  #( 'before' 'after' ) anySatisfy: [ :place | (styles contentOf: each pseudo: place) isEmptyOrNil not ] ] ] ]
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameWithMathML [

	<explanation>
	^ self
		  kind: #name
		  statement: 'axe-core leaves out the text of a formula in MathML.'
		  reason: 'The formula is on the page as text, and a reader hears it.'
		  right: #library
		  address: 'https://www.w3.org/TR/accname-1.2/#computation-steps'
		  when: [ :difference |
		  difference element takesNameFromContent and: [ (difference element element querySelector: 'math') isNotNil ] ]
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameWithOtherSpaces [

	<explanation>
	^ self
		  kind: #name
		  statement: 'Only the spaces differ: axe-core puts a space after a picture and around an element that it does not know.'
		  reason:
		  'This library puts a space around an element that starts a line of its own, or that is a box in the line. The standard leaves this open.'
		  right: #open
		  address: 'https://github.com/w3c/accname/issues/225'
		  when: [ :difference |
				  (difference ours copyWithout: Character space) = (difference theirs copyWithout: Character space) and: [
					  difference ours isNotEmpty ] ]
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameWithOwnPlaceholder [

	<explanation>
	^ self
		  kind: #name
		  statement: 'When a field is in its own label, axe-core adds the `placeholder` of the field to the name.'
		  reason: 'HTML-AAM uses the `placeholder` only when there is no label.'
		  right: #library
		  address: 'https://www.w3.org/TR/html-aam-1.0/#accname-computation'
		  when: [ :difference |
				  | placeholder |
				  placeholder := difference element attributeAt: 'placeholder'.
				  difference ours isNotEmpty and: [ placeholder isNotEmpty and: [ difference theirs = (difference ours , ' ' , placeholder) ] ] ]
]

{ #category : 'names' }
HTML5AxeExplanation class >> nameWithSameId [

	<explanation>
	^ self
		  kind: #name
		  statement: 'When two fields have the same `id`, axe-core gives both of them the labels for this `id`.'
		  reason: 'HTML gives a label to the first element with the `id` only.'
		  right: #library
		  address: 'https://html.spec.whatwg.org/multipage/forms.html#attr-label-for'
		  when: [ :difference |
			  difference element isField and: [ difference theirs isNotEmpty and: [ self isSecondWithItsId: difference element element ] ] ]
]

{ #category : 'private' }
HTML5AxeExplanation class >> otherFault: aDifference is: someNames [
	"Answer whether only axe-core finds a fault, with these rules."

	^ aDifference ours isEmpty and: [ aDifference theirs allSatisfy: [ :each | someNames includes: each ] ]
]

{ #category : 'roles' }
HTML5AxeExplanation class >> roleAfterUnknownOne [

	<explanation>
	^ self
		  kind: #role
		  statement: 'With `role="searchfield searchbox"`, axe-core uses the role that the element has without the attribute.'
		  reason: 'The first role that ARIA knows counts.'
		  right: #library
		  address: 'https://www.w3.org/TR/wai-aria-1.2/#document-handling_author-errors_roles'
		  when: [ :difference |
				  | words |
				  words := (difference element attributeAt: 'role') substrings.
				  words size > 1 and: [ words allButFirst includes: difference ours ] ]
]

{ #category : 'roles' }
HTML5AxeExplanation class >> roleNone [

	<explanation>
	^ self
		  kind: #role
		  statement: 'axe-core says `presentation`, and this library says `none`.'
		  reason: 'They are two names of one role.'
		  right: #open
		  address: 'https://www.w3.org/TR/wai-aria-1.2/#none'
		  when: [ :difference | difference ours = 'none' and: [ difference theirs = 'presentation' ] ]
]

{ #category : 'roles' }
HTML5AxeExplanation class >> roleOfBody [

	<explanation>
	^ self
		  kind: #role
		  statement: 'axe-core gives `body` the role `document`.'
		  reason: 'HTML-AAM gives it the role `generic`. The document itself has the role `document`.'
		  right: #library
		  address: 'https://www.w3.org/TR/html-aam-1.0/#el-body'
		  when: [ :difference | difference theirs = 'document' and: [ difference element element isHTMLNamed: 'body' ] ]
]

{ #category : 'roles' }
HTML5AxeExplanation class >> roleOfBooks [

	<explanation>
	^ self
		  kind: #role
		  statement:
		  'axe-core does not say the roles for books, such as `doc-abstract` and `doc-biblioref`. It gives a more general role, or none.'
		  reason: 'The page has the role, and DPUB-ARIA defines it.'
		  right: #library
		  address: 'https://www.w3.org/TR/dpub-aria-1.1/'
		  when: [ :difference | difference ours isNotNil and: [ difference ours beginsWith: 'doc-' ] ]
]

{ #category : 'roles' }
HTML5AxeExplanation class >> roleOfDrawing [

	<explanation>
	^ self
		  kind: #role
		  statement: 'axe-core gives no role to `svg` and to what it draws.'
		  reason:
		  'SVG-AAM gives `svg` the role `graphics-document`, a shape with a name `graphics-symbol`, a picture `img`, and a shape without a name `none`.'
		  right: #library
		  address: 'https://www.w3.org/TR/svg-aam-1.0/#mapping_role_table'
		  when: [ :difference |
				  difference theirs isEmpty and: [
					  difference element element isSVG and: [
						  #( 'graphics-document' 'graphics-symbol' 'img' 'none' 'group' ) includes: difference ours ] ] ]
]

{ #category : 'roles' }
HTML5AxeExplanation class >> roleOfFooter [

	<explanation>
	^ self
		  kind: #role
		  statement:
		  'axe-core gives no role to a `footer` in an element with `role="main"`, and none to an `aside` in an element with `role="complementary"`.'
		  reason: 'HTML-AAM names the elements that change the role, such as `main` and `article`. It does not name the roles.'
		  right: #library
		  address: 'https://www.w3.org/TR/html-aam-1.0/#el-footer-ancestorbody'
		  when: [ :difference |
				  (#( 'contentinfo' 'banner' 'complementary' ) includes: difference ours) and: [
						  (self is: difference element oneOf: #( 'footer' 'header' 'aside' )) and: [
							  self is: difference element in: #( 'main' 'article' 'complementary' 'navigation' 'region' ) ] ] ]
]

{ #category : 'roles' }
HTML5AxeExplanation class >> roleOfForm [

	<explanation>
	^ self
		  kind: #role
		  statement: 'axe-core gives no role to a `form` without a name.'
		  reason: 'HTML-AAM gives it the role `form`, with a name or without.'
		  right: #library
		  address: 'https://www.w3.org/TR/html-aam-1.0/#el-form'
		  when: [ :difference | difference ours = 'form' and: [ difference theirs isEmpty ] ]
]

{ #category : 'roles' }
HTML5AxeExplanation class >> roleOfFrame [

	<explanation>
	^ self
		  kind: #role
		  statement: 'axe-core lets `role="none"` take the role of an `iframe` away.'
		  reason: 'A reader reaches the page in an `iframe` with the keyboard. So browsers ignore the role `none` there.'
		  right: #library
		  address: 'https://www.w3.org/TR/wai-aria-1.2/#conflict_resolution_presentation_none'
		  when: [ :difference | difference theirs = 'none' and: [ difference element element isHTMLNamed: 'iframe' ] ]
]

{ #category : 'roles' }
HTML5AxeExplanation class >> roleOfHeaderCell [

	<explanation>
	^ self
		  kind: #role
		  statement: 'axe-core gives each `th` in the first row the role `columnheader`.'
		  reason: 'The algorithm of HTML decides which cells a `th` is a header of. A `th` that is the header of none is a `cell`.'
		  right: #library
		  address: 'https://www.w3.org/TR/html-aam-1.0/#el-th'
		  when: [ :difference | difference ours = 'cell' and: [ difference element element isHTMLNamed: 'th' ] ]
]

{ #category : 'roles' }
HTML5AxeExplanation class >> roleOfPlainElement [

	<explanation>
	^ self
		  kind: #role
		  statement: 'axe-core gives no role to `div`, `span`, and other elements that this library calls `generic`.'
		  reason: 'HTML-AAM gives them the role `generic`. It says nothing to a reader.'
		  right: #library
		  address: 'https://www.w3.org/TR/html-aam-1.0/#el-div'
		  when: [ :difference | difference ours = 'generic' and: [ difference theirs isEmpty ] ]
]

{ #category : 'roles' }
HTML5AxeExplanation class >> roleOfSummaryOrInput [

	<explanation>
	^ self
		  kind: #role
		  statement: 'axe-core gives `summary` the role `button`, and a field for a password, a date or a colour the role `textbox`.'
		  reason: 'HTML-AAM says that these elements have no role of ARIA.'
		  right: #library
		  address: 'https://www.w3.org/TR/html-aam-1.0/#el-summary'
		  when: [ :difference |
				  difference ours isNil and: [
						  (difference theirs = 'button' and: [ difference element element isHTMLNamed: 'summary' ]) or: [
							  difference theirs = 'textbox' and: [ difference element element isHTMLNamed: 'input' ] ] ] ]
]

{ #category : 'roles' }
HTML5AxeExplanation class >> roleOfText [

	<explanation>
	^ self
		  kind: #role
		  statement:
		  'axe-core gives no role to `p`, `strong`, `code`, `time`, `caption`, `address`, `dir`, `dl`, and other elements that mark a text.'
		  reason: 'HTML-AAM gives each of them a role.'
		  right: #library
		  address: 'https://www.w3.org/TR/html-aam-1.0/#html-element-role-mappings'
		  when: [ :difference |
				  difference theirs isEmpty and: [
						  #( 'paragraph' 'strong' 'emphasis' 'code' 'time' 'blockquote' 'caption' 'deletion' 'insertion' 'subscript' 'superscript'
						     'list' 'group' ) includes: difference ours ] ]
]

{ #category : 'private' }
HTML5AxeExplanation class >> titlesInNameOf: aDifference [
	"Answer the titles of the elements in this one that are part of its name."

	| element |
	element := aDifference element.
	^ (element element elementsSelect: [ :each | each includesAttribute: 'title' ])
		  collect: [ :each | ' ' join: ((each attributeAt: 'title') substrings: HTML5AccessibleName spaces) ]
		  thenSelect: [ :each | each isNotEmpty and: [ element name includesSubstring: each ] ]
]

{ #category : 'testing' }
HTML5AxeExplanation >> explains: aDifference [

	^ aDifference kind = kind and: [ condition value: aDifference ]
]

{ #category : 'accessing' }
HTML5AxeExplanation >> kind [

	^ kind
]

{ #category : 'initialization' }
HTML5AxeExplanation >> kind: aSymbol statement: aString reason: anotherString right: aName address: anAddress condition: aBlock [

	kind := aSymbol.
	statement := aString.
	reason := anotherString.
	right := aName.
	address := anAddress.
	condition := aBlock
]

{ #category : 'printing' }
HTML5AxeExplanation >> printOn: aStream [

	aStream << kind << ': ' << statement
]

{ #category : 'accessing' }
HTML5AxeExplanation >> reason [

	^ reason
]

{ #category : 'accessing' }
HTML5AxeExplanation >> right [

	^ right
]

{ #category : 'printing' }
HTML5AxeExplanation >> rightText [

	right == #library ifTrue: [ ^ 'this library' ].
	right == #axe ifTrue: [ ^ 'axe-core' ].
	^ 'not decided'
]

{ #category : 'accessing' }
HTML5AxeExplanation >> statement [

	^ statement
]

{ #category : 'printing' }
HTML5AxeExplanation >> writeRowOn: aStream [
	"Write my row of the table in the documentation."

	aStream << ('| {1} | {2} | [{3}]({4}) |' format: {
			 statement.
			 reason.
			 self rightText.
			 address })
]
