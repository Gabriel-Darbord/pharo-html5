"
An attribute of WAI-ARIA must fit the role of its element. ARIA in HTML allows some more: https://www.w3.org/TR/2026/REC-html-aria-20260811/ For example a password field has no role, but it may have the attributes of a text field.
"
Class {
	#name : 'HTML5AriaAttributeAllowedRule',
	#superclass : 'HTML5AriaAttributeRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5AriaAttributeAllowedRule class >> id [

	^ '5c01ea'
]

{ #category : 'accessing' }
HTML5AriaAttributeAllowedRule class >> title [

	^ 'ARIA state or property is permitted'
]

{ #category : 'private' }
HTML5AriaAttributeAllowedRule >> allows: aName on: anAccessibleElement [

	(HTML5AriaAttribute named: aName) isGlobal ifTrue: [ ^ true ].
	(self isAttribute: aName ofRole: anAccessibleElement role) ifTrue: [ ^ true ].
	^ anAccessibleElement explicitRole isNil and: [
		  (anAccessibleElement extraAttributes includes: aName) or: [
			  self isAttribute: aName ofRole: anAccessibleElement roleForAttributes ] ]
]

{ #category : 'checking' }
HTML5AriaAttributeAllowedRule >> checkAttribute: aName value: aString of: anAccessibleElement [

	(self allows: aName on: anAccessibleElement) ifTrue: [
			^ self pass: anAccessibleElement because: ('{1} may be on {2}.' format: {
						   aName.
						   (self roleTextOf: anAccessibleElement) }) ].
	anAccessibleElement isMadeByScript ifTrue: [
			^ self
				  doubt: anAccessibleElement
				  because: aName , ' does not belong on an element without a role, and a script says what this element is.'
				  advice: 'Look at the role that the script gives it.' ].
	(self isAttribute: aName ofRole: anAccessibleElement implicitRole) ifTrue: [
			^ self
				  doubt: anAccessibleElement
				  because: ('{1} does not belong on {2}, but on what the element is without the attribute role.' format: {
							   aName.
							   (self roleTextOf: anAccessibleElement) })
				  advice: 'Look at which of both the element is, and remove what does not fit.' ].
	self
		fail: anAccessibleElement
		because: ('{1} does not belong on {2}.' format: {
					 aName.
					 (self roleTextOf: anAccessibleElement) })
		advice: 'Remove the attribute, or give the element the role that the attribute is for.'
]

{ #category : 'private' }
HTML5AriaAttributeAllowedRule >> isAttribute: aName ofRole: aRole [

	^ aRole isNotNil and: [ (HTML5AriaRole named: aRole) allowsAttribute: aName ]
]
