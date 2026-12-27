"
Some roles may only have children of certain roles. All in a list must be items.

Browsers do not agree on boxes without a role that stand between right children, so there I cannot tell. The same is true for an element that a script defines, and for a line between the items of a menu, which only the draft of WAI-ARIA 1.3 allows.
"
Class {
	#name : 'HTML5RequiredChildrenRule',
	#superclass : 'HTML5AccessibilityRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5RequiredChildrenRule class >> criteria [

	^ #( '1.3.1' )
]

{ #category : 'accessing' }
HTML5RequiredChildrenRule class >> id [

	^ 'bc4a75'
]

{ #category : 'accessing' }
HTML5RequiredChildrenRule class >> title [

	^ 'ARIA required owned elements'
]

{ #category : 'checking' }
HTML5RequiredChildrenRule >> appliesTo: anAccessibleElement [

	| role |
	role := anAccessibleElement roleObject.
	^ role isNotNil and: [
			  role isOfCore and: [
					  role ownedRoles isNotEmpty and: [
							  (self isHTMLorSVG: anAccessibleElement) and: [
									  anAccessibleElement isIncluded and: [
										  (self isPlainDescriptionList: anAccessibleElement) not and: [ (self isBusy: anAccessibleElement) not ] ] ] ] ] ]
]

{ #category : 'checking' }
HTML5RequiredChildrenRule >> checkElement: anAccessibleElement [

	| wrong clear role |
	role := anAccessibleElement roleObject.
	wrong := (self childrenOf: anAccessibleElement) reject: [ :each | self is: role above: each ].
	wrong ifEmpty: [
		^ self pass: anAccessibleElement because: ('All that a screen reader finds in it may be in the role {1}.' format: { role name }) ].
	clear := wrong reject: [ :each | each isPlain or: [ self isUnsure: each ] ].
	(clear isEmpty and: [ self isUnsure: wrong in: anAccessibleElement ]) ifTrue: [
			^ self
				  doubt: anAccessibleElement
				  because: (self textOf: wrong first in: role)
				  advice: 'Look at whether a screen reader still says how many parts there are.' ].
	self
		fail: anAccessibleElement
		because: (self textOf: (clear ifEmpty: [ wrong ]) first in: role)
		advice: ('Put into it only elements with one of these roles: {1}.' format: { (', ' join: role ownedRoles) })
]

{ #category : 'private' }
HTML5RequiredChildrenRule >> childrenOf: anAccessibleElement [
	"A group may have only what the element around it may have, so I look into it. An element that breaks a line, and one that says only how wide a column is, are no children to a screen reader."

	| found waiting next seen |
	found := OrderedCollection new.
	seen := IdentitySet with: anAccessibleElement.
	waiting := OrderedCollection withAll: anAccessibleElement readerChildren.
	[ waiting isEmpty ] whileFalse: [
			next := waiting removeFirst.
			((seen includes: next) or: [ #( 'br' 'wbr' 'col' 'colgroup' ) includes: next element name ]) ifFalse: [
					seen add: next.
					found add: next.
					(next role = 'group' and: [ self is: anAccessibleElement roleObject above: next ]) ifTrue: [
						waiting addAllFirst: next readerChildren ] ] ].
	^ found asArray
]

{ #category : 'private' }
HTML5RequiredChildrenRule >> is: aRole above: anAccessibleElement [

	^ anAccessibleElement roleObject ifNil: [ false ] ifNotNil: [ :role | aRole mayOwn: role ]
]

{ #category : 'private' }
HTML5RequiredChildrenRule >> isBusy: anAccessibleElement [
	"While a script still fills an element, nobody can judge it."

	^ (anAccessibleElement wordAt: 'aria-busy') = 'true' or: [
		  (anAccessibleElement nearest: #busy detect: [ :each | (each wordAt: 'aria-busy') = 'true' ]) isNotNil ]
]

{ #category : 'testing' }
HTML5RequiredChildrenRule >> isPlainDescriptionList: anAccessibleElement [
	"HTML-AAM gives dl the role list, and dt and dd roles that may not be in a list. ARIA in HTML gives dl no role. So the page has no fault."

	^ (anAccessibleElement element isHTMLNamed: 'dl') and: [ anAccessibleElement explicitRole isNil ]
]

{ #category : 'private' }
HTML5RequiredChildrenRule >> isUnsure: anAccessibleElement [
	"In menus there are often lines between the items."

	^ anAccessibleElement isMadeByScript or: [
		  anAccessibleElement role isNil or: [ anAccessibleElement role = 'separator' and: [ anAccessibleElement isFocusable not ] ] ]
]

{ #category : 'private' }
HTML5RequiredChildrenRule >> isUnsure: someChildren in: anAccessibleElement [
	"Browsers do not agree on a box without a role, so it counts only when there is nothing else."

	^ (someChildren anySatisfy: [ :each | self isUnsure: each ]) or: [
		  (self childrenOf: anAccessibleElement) size > someChildren size ]
]

{ #category : 'private' }
HTML5RequiredChildrenRule >> textOf: anAccessibleElement in: aRole [

	^ 'In the role {1} there is the element {2} with {3}.' format: {
			  aRole name.
			  anAccessibleElement element name.
			  (anAccessibleElement isPlain
				   ifTrue: [ 'no role' ]
				   ifFalse: [ self roleTextOf: anAccessibleElement ]) }
]
