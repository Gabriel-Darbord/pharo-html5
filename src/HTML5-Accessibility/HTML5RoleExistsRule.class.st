"
The attribute role must have at least one role that is there and that a page may use. Some roles are there only for what others inherit from them.

The draft of WAI-ARIA 1.3 has some new ones. For those I cannot tell, because some browsers know them already.
"
Class {
	#name : 'HTML5RoleExistsRule',
	#superclass : 'HTML5AccessibilityRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5RoleExistsRule class >> id [

	^ '674b10'
]

{ #category : 'accessing' }
HTML5RoleExistsRule class >> title [

	^ 'Role attribute has valid value'
]

{ #category : 'checking' }
HTML5RoleExistsRule >> appliesTo: anAccessibleElement [

	^ (self isHTMLorSVG: anAccessibleElement) and: [
		  (self isBlank: (anAccessibleElement attributeAt: 'role')) not and: [ anAccessibleElement isHidden not ] ]
]

{ #category : 'checking' }
HTML5RoleExistsRule >> checkElement: anAccessibleElement [

	| words |
	anAccessibleElement explicitRole ifNotNil: [ :role |
		^ self pass: anAccessibleElement because: ('There is a role {1}.' format: { role }) ].
	words := self wordsIn: (anAccessibleElement wordAt: 'role').
	words detect: [ :each | HTML5AriaRole draftNames includes: each ] ifFound: [ :found |
			^ self
				  doubt: anAccessibleElement
				  because: ('The role {1} is only in the draft of WAI-ARIA 1.3.' format: { found })
				  advice: 'Try the page with the browsers and the screen readers that your readers use.' ].
	self
		fail: anAccessibleElement
		because: ('There is no role {1} that a page may use.' format: { (' ' join: words) })
		advice: 'Correct the role, or remove the attribute.'
]
