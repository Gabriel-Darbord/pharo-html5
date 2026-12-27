"
An attribute of WAI-ARIA must have a value that it can have, such as true or false. When it has the id of an element that is not there, the value is still right.
"
Class {
	#name : 'HTML5AriaAttributeValueRule',
	#superclass : 'HTML5AriaAttributeRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5AriaAttributeValueRule class >> id [

	^ '6a7281'
]

{ #category : 'testing' }
HTML5AriaAttributeValueRule class >> readsStyles [

	^ false
]

{ #category : 'accessing' }
HTML5AriaAttributeValueRule class >> title [

	^ 'ARIA state or property has valid value'
]

{ #category : 'checking' }
HTML5AriaAttributeValueRule >> appliesTo: anAccessibleElement [
	"The rule is about hidden elements too."

	^ self isHTMLorSVG: anAccessibleElement
]

{ #category : 'checking' }
HTML5AriaAttributeValueRule >> appliesToAttribute: aName value: aString [

	^ aString isNotEmpty and: [ super appliesToAttribute: aName value: aString ]
]

{ #category : 'checking' }
HTML5AriaAttributeValueRule >> checkAttribute: aName value: aString of: anAccessibleElement [

	| attribute |
	attribute := HTML5AriaAttribute named: aName.
	(attribute allows: aString)
		ifTrue: [
				self pass: anAccessibleElement because: ('{1} can be "{2}".' format: {
							 aName.
							 aString }) ]
		ifFalse: [
				self
					fail: anAccessibleElement
					because: ('{1} cannot be "{2}".' format: {
								 aName.
								 aString })
					advice: ('Write {1}, or remove the attribute.' format: { attribute valueText }) ]
]
