"
An element with a role must have the attributes that the role needs. A checkbox must say whether it is checked. When the element has this role without the attribute role, the browser knows all this.
"
Class {
	#name : 'HTML5RequiredAttributesRule',
	#superclass : 'HTML5AccessibilityRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5RequiredAttributesRule class >> id [

	^ '4e8ab6'
]

{ #category : 'accessing' }
HTML5RequiredAttributesRule class >> title [

	^ 'Element with role attribute has required states and properties'
]

{ #category : 'checking' }
HTML5RequiredAttributesRule >> appliesTo: anAccessibleElement [

	^ anAccessibleElement explicitRole isNotNil and: [
			  anAccessibleElement explicitRole ~= anAccessibleElement implicitRole and: [
				  (self isHTMLorSVG: anAccessibleElement) and: [ anAccessibleElement isIncluded ] ] ]
]

{ #category : 'checking' }
HTML5RequiredAttributesRule >> checkElement: anAccessibleElement [

	| missing role |
	role := anAccessibleElement explicitRole.
	missing := self missingIn: anAccessibleElement.
	missing ifEmpty: [ ^ self pass: anAccessibleElement because: ('It has all attributes that the role {1} needs.' format: { role }) ].
	(role = 'combobox' and: [
		 missing asArray = #( 'aria-controls' ) and: [ (anAccessibleElement wordAt: 'aria-expanded') ~= 'true' ] ]) ifTrue: [
			^ self
				  doubt: anAccessibleElement
				  because: 'It does not have the attribute aria-controls, and its list is closed.'
				  advice: 'Look at whether a script adds the attribute when it opens the list.' ].
	self
		fail: anAccessibleElement
		because: ('The role {1} needs {2}.' format: {
					 role.
					 (' and ' join: missing) })
		advice: 'Add what is missing, or use an element of HTML that has this role itself.'
]

{ #category : 'private' }
HTML5RequiredAttributesRule >> hasOwnState: anAccessibleElement [

	^ (anAccessibleElement element isHTMLNamed: 'input') and: [
		  #( 'checkbox' 'radio' ) includes: (anAccessibleElement controls typeOf: anAccessibleElement element) ]
]

{ #category : 'private' }
HTML5RequiredAttributesRule >> missingIn: anAccessibleElement [
	"A line between two parts needs a value only when a person can move it. A box to tick has its state from the browser, also in another role such as switch."

	| role |
	role := anAccessibleElement explicitRole.
	(role = 'separator' and: [ anAccessibleElement isFocusable not ]) ifTrue: [ ^ #(  ) ].
	^ (HTML5AriaRole named: role) requiredAttributes reject: [ :each |
		  (anAccessibleElement attributeAt: each) isNotEmpty or: [ each = 'aria-checked' and: [ self hasOwnState: anAccessibleElement ] ] ]
]
