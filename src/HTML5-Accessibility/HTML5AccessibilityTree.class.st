"
I am what a screen reader gets of a page. For each element I answer an HTML5AccessibleElement, which knows its role, its name, its description, and whether it is hidden.

I look at the page as the parser made it. I run no script, and I do not fetch style sheets: see HTML5Styles.

The tree of the page must not change while somebody uses me, because I remember what I found.

```smalltalk
| page button |
page := HTML5Parser parse: '<button><img src=x alt=""Save""> <span hidden>now</span></button>'.
button := (HTML5AccessibilityTree on: page) at: (page firstElementNamed: 'button').
button role. ""'button'""
button name ""'Save'""
```
"
Class {
	#name : 'HTML5AccessibilityTree',
	#superclass : 'Object',
	#instVars : [
		'flat',
		'styles',
		'elements',
		'owners',
		'labels',
		'grids',
		'selectors',
		'readings'
	],
	#category : 'HTML5-Accessibility-Tree',
	#package : 'HTML5-Accessibility',
	#tag : 'Tree'
}

{ #category : 'instance creation' }
HTML5AccessibilityTree class >> on: aNode [
	"The node is a document, a fragment or an element."

	^ self withStyles: (HTML5Styles on: aNode)
]

{ #category : 'instance creation' }
HTML5AccessibilityTree class >> withStyles: aStyles [

	^ self new
		  styles: aStyles;
		  yourself
]

{ #category : 'accessing' }
HTML5AccessibilityTree >> at: anElement [

	^ elements at: anElement ifAbsentPut: [ (self classFor: anElement) new tree: self element: anElement ]
]

{ #category : 'private' }
HTML5AccessibilityTree >> classFor: anElement [

	anElement isHTML ifTrue: [ ^ HTML5AccessibleHTMLElement ].
	^ anElement isSVG
		  ifTrue: [ HTML5AccessibleSVGElement ]
		  ifFalse: [ HTML5AccessibleElement ]
]

{ #category : 'accessing' }
HTML5AccessibilityTree >> controlOf: aLabel [
	"Answer the element that a label is for, or nil. Without the attribute, that is the first control in the label."

	| control |
	control := (aLabel includesAttribute: 'for')
		           ifTrue: [ (self controlsFor: aLabel) elementWithId: (aLabel attributeAt: 'for') ]
		           ifFalse: [ aLabel firstElementSelect: [ :each | self isLabelable: each ] ].
	^ (control isNotNil and: [ self isLabelable: control ]) ifTrue: [ control ]
]

{ #category : 'accessing' }
HTML5AccessibilityTree >> controlsFor: anElement [
	"Answer what knows the form controls of the tree with this element."

	^ (styles searchFor: anElement) controls
]

{ #category : 'accessing' }
HTML5AccessibilityTree >> elements [
	"Answer all elements of the page, those of its shadow trees too."

	| all |
	all := OrderedCollection new.
	flat elementsDo: [ :each | all add: (self at: each) ].
	^ all asArray
]

{ #category : 'accessing' }
HTML5AccessibilityTree >> elementsNamedBy: anAttribute of: anElement [
	"Answer the elements whose ids are in the attribute, in the order of the ids. An id that nothing has is left out."

	| controls |
	(anElement attributeAt: anAttribute) ifNil: [ ^ #(  ) ] ifNotNil: [ :ids |
			controls := self controlsFor: anElement.
			^ (ids substrings: HTML5Characters whitespace)
				  collect: [ :each | controls elementWithId: each ]
				  thenSelect: [ :each | each isNotNil ] ]
]

{ #category : 'private' }
HTML5AccessibilityTree >> findOwners [

	| found |
	found := IdentityDictionary new.
	flat elementsDo: [ :each |
			(self elementsNamedBy: 'aria-owns' of: each) do: [ :owned |
				(owned == each or: [ self is: owned above: each ]) ifFalse: [ found at: owned ifAbsentPut: [ each ] ] ] ].
	^ found
]

{ #category : 'accessing' }
HTML5AccessibilityTree >> flat [

	^ flat
]

{ #category : 'accessing' }
HTML5AccessibilityTree >> gridOf: aTableElement [

	^ grids at: aTableElement ifAbsentPut: [ HTML5TableGrid on: aTableElement ]
]

{ #category : 'initialization' }
HTML5AccessibilityTree >> initialize [

	super initialize.
	elements := IdentityDictionary new.
	labels := IdentityDictionary new.
	grids := IdentityDictionary new.
	selectors := HTML5SelectorWriter new
]

{ #category : 'testing' }
HTML5AccessibilityTree >> is: anElement above: anotherElement [

	^ (flat ancestorOf: anotherElement detect: [ :each | each == anElement ]) isNotNil
]

{ #category : 'testing' }
HTML5AccessibilityTree >> isHidden: aNode [
	"Is the node hidden from a screen reader? It is when a browser shows nothing of it, and in an element with aria-hidden or inert. What is only transparent, or far outside of the screen, is not hidden."

	^ (self isLeftOut: aNode) or: [ (styles isRendered: aNode) not or: [ (styles visibilityOf: aNode) ~= 'visible' ] ]
]

{ #category : 'testing' }
HTML5AccessibilityTree >> isInert: anElement [
	"I do not look at the parents."

	^ anElement isHTML and: [ anElement includesAttribute: 'inert' ]
]

{ #category : 'testing' }
HTML5AccessibilityTree >> isLabelable: anElement [
	"An element that a script defines can be a control too. I cannot know it, so I say no."

	anElement isHTML ifFalse: [ ^ false ].
	(#( 'button' 'meter' 'output' 'progress' 'select' 'textarea' ) includes: anElement name) ifTrue: [ ^ true ].
	^ (anElement isNamed: 'input') and: [ ((self controlsFor: anElement) typeOf: anElement) ~= 'hidden' ]
]

{ #category : 'testing' }
HTML5AccessibilityTree >> isLeftOut: aNode [
	"A browser does not look at aria-hidden on the element html and on body."

	^ flat
		  inherited: #isLeftOut
		  of: aNode
		  default: false
		  do: [ :each |
				  (each isElement and: [
						   (self isInert: each) or: [
								   (HTML5Characters lowercase: (each attributeAt: 'aria-hidden' ifAbsent: [ '' ])) = 'true' and: [
									   ((each isHTMLNamed: 'html') or: [ each isHTMLNamed: 'body' ]) not ] ] ]) ifTrue: [ true ] ]
]

{ #category : 'private' }
HTML5AccessibilityTree >> labelsIn: aRoot [

	| all |
	all := IdentityDictionary new.
	aRoot elementsDo: [ :each |
			(each isHTMLNamed: 'label') ifTrue: [
				(self controlOf: each) ifNotNil: [ :control | (all at: control ifAbsentPut: [ OrderedCollection new ]) add: each ] ] ].
	^ all
]

{ #category : 'accessing' }
HTML5AccessibilityTree >> labelsOf: anElement [
	"Answer the label elements for a form control, in the order of the page."

	| all |
	all := labels at: (styles rootOf: anElement) ifAbsentPut: [ self labelsIn: (styles rootOf: anElement) ].
	^ all at: anElement ifAbsent: [ #(  ) ]
]

{ #category : 'accessing' }
HTML5AccessibilityTree >> nameClass [
	"Answer the class that finds the names."

	^ HTML5AccessibleName
]

{ #category : 'accessing' }
HTML5AccessibilityTree >> otherReadings [
	"Answer two trees of the same page, with the guesses of the styles for what they cannot compute."

	^ readings ifNil: [ readings := #( #hiding #showing ) collect: [ :each | self class withStyles: (styles readAs: each) ] ]
]

{ #category : 'accessing' }
HTML5AccessibilityTree >> ownerOf: anElement [
	"Answer the element whose attribute aria-owns has the id of the element, or nil. The first one wins."

	owners ifNil: [ owners := self findOwners ].
	^ owners at: anElement ifAbsent: [ nil ]
]

{ #category : 'accessing' }
HTML5AccessibilityTree >> selectorOf: anElement [
	"Answer a short CSS selector that finds the element."

	^ selectors selectorOf: anElement
]

{ #category : 'accessing' }
HTML5AccessibilityTree >> statesFor: anElement [

	^ (styles searchFor: anElement) states
]

{ #category : 'accessing' }
HTML5AccessibilityTree >> styles [

	^ styles
]

{ #category : 'initialization' }
HTML5AccessibilityTree >> styles: aStyles [

	styles := aStyles.
	flat := aStyles flat
]
