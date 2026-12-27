"
An attribute whose name starts with aria- must be one of WAI-ARIA. A browser ignores all others, for example one with a spelling mistake.

The draft of WAI-ARIA 1.3 has some new ones. For those I cannot tell, because some browsers know them already.
"
Class {
	#name : 'HTML5AriaAttributeExistsRule',
	#superclass : 'HTML5AriaAttributeRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5AriaAttributeExistsRule class >> id [

	^ '5f99a7'
]

{ #category : 'testing' }
HTML5AriaAttributeExistsRule class >> readsStyles [

	^ false
]

{ #category : 'accessing' }
HTML5AriaAttributeExistsRule class >> title [

	^ 'ARIA attribute is defined in WAI-ARIA'
]

{ #category : 'checking' }
HTML5AriaAttributeExistsRule >> appliesTo: anAccessibleElement [

	^ true
]

{ #category : 'checking' }
HTML5AriaAttributeExistsRule >> appliesToAttribute: aName value: aString [

	^ true
]

{ #category : 'checking' }
HTML5AriaAttributeExistsRule >> checkAttribute: aName value: aString of: anAccessibleElement [

	(HTML5AriaAttribute named: aName) ifNotNil: [ ^ self pass: anAccessibleElement because: aName , ' is an attribute of WAI-ARIA.' ].
	(HTML5AriaAttribute draftNames includes: aName) ifTrue: [
			^ self
				  doubt: anAccessibleElement
				  because: aName , ' is only in the draft of WAI-ARIA 1.3.'
				  advice: 'Try the page with the browsers and the screen readers that your readers use.' ].
	self
		fail: anAccessibleElement
		because: aName , ' is no attribute of WAI-ARIA.'
		advice: 'Correct the name, or remove the attribute.'
]
