"
Some roles must not have some attributes. The one that pages get wrong most is a name for an element without a meaning, such as aria-label on a div: many screen readers do not say it.
"
Class {
	#name : 'HTML5AriaAttributeProhibitedRule',
	#superclass : 'HTML5AriaAttributeRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5AriaAttributeProhibitedRule class >> id [

	^ 'kb1m8s'
]

{ #category : 'accessing' }
HTML5AriaAttributeProhibitedRule class >> title [

	^ 'ARIA global properties not used where prohibited'
]

{ #category : 'checking' }
HTML5AriaAttributeProhibitedRule >> appliesToAttribute: aName value: aString [

	^ (HTML5AriaAttribute named: (self withoutBraille: aName)) ifNil: [ false ] ifNotNil: [ :attribute | attribute isGlobal ]
]

{ #category : 'checking' }
HTML5AriaAttributeProhibitedRule >> checkAttribute: aName value: aString of: anAccessibleElement [

	| isProhibited |
	isProhibited := anAccessibleElement roleObject
		                ifNil: [ false ]
		                ifNotNil: [ :role | role prohibitedAttributes includes: (self withoutBraille: aName) ].
	isProhibited ifFalse: [
			^ self pass: anAccessibleElement because: ('{1} may be on {2}.' format: {
						   aName.
						   (self roleTextOf: anAccessibleElement) }) ].
	anAccessibleElement isMadeByScript ifTrue: [
			^ self
				  doubt: anAccessibleElement
				  because: aName , ' must not be on an element without a role, and a script says what this element is.'
				  advice: 'Look at the role that the script gives it.' ].
	self
		fail: anAccessibleElement
		because: ('{1} must not be on {2}.' format: {
					 aName.
					 (self roleTextOf: anAccessibleElement) })
		advice: 'Remove the attribute, or give the element a role that says what it is.'
]

{ #category : 'private' }
HTML5AriaAttributeProhibitedRule >> withoutBraille: aName [
	"WAI-ARIA 1.3 brings two attributes with a text for a braille display. The rule asks for them too, and each must not be where the attribute without the word braille must not be."

	^ (aName beginsWith: 'aria-braille')
		  ifTrue: [ 'aria-' , (aName allButFirst: 'aria-braille' size) ]
		  ifFalse: [ aName ]
]
