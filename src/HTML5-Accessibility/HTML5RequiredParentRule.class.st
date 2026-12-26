"
Some roles have a meaning only in an element of another role. An item must be in a list, and a tab in a tablist.
"
Class {
	#name : 'HTML5RequiredParentRule',
	#superclass : 'HTML5AccessibilityRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5RequiredParentRule class >> criteria [

	^ #( '1.3.1' )
]

{ #category : 'accessing' }
HTML5RequiredParentRule class >> id [

	^ 'ff89c9'
]

{ #category : 'accessing' }
HTML5RequiredParentRule class >> title [

	^ 'ARIA required context role'
]

{ #category : 'checking' }
HTML5RequiredParentRule >> appliesTo: anAccessibleElement [

	| role |
	role := anAccessibleElement explicitRole ifNil: [ ^ false ] ifNotNil: [ :name | HTML5AriaRole named: name ].
	^ role isOfCore and: [
			  role contextRoles isNotEmpty and: [
					  role name ~= anAccessibleElement implicitRole and: [
						  (self isHTMLorSVG: anAccessibleElement) and: [ anAccessibleElement isIncluded ] ] ] ]
]

{ #category : 'checking' }
HTML5RequiredParentRule >> checkElement: anAccessibleElement [

	| allowed parent |
	allowed := (HTML5AriaRole named: anAccessibleElement explicitRole) contextRoles.
	parent := anAccessibleElement readerParent.
	(parent isNotNil and: [ allowed includes: parent role ]) ifTrue: [
		^ self pass: anAccessibleElement because: ('It is in an element with the role {1}.' format: { parent role }) ].
	(anAccessibleElement nearest: #madeOrMeaning detect: [ :each | each isPlain not or: [ each isMadeByScript ] ]) ifNotNil: [ :found |
		found isMadeByScript ifTrue: [ ^ self doubtParent: found of: anAccessibleElement ] ].
	self
		fail: anAccessibleElement
		because: ('The role {1} must be in {2}, but it is in {3}.' format: {
					 anAccessibleElement explicitRole.
					 (self textOf: allowed).
					 (parent ifNil: [ 'no other element with a role' ] ifNotNil: [ self roleTextOf: parent ]) })
		advice: 'Put it in such an element, or remove the role.'
]

{ #category : 'private' }
HTML5RequiredParentRule >> doubtParent: aParent of: anAccessibleElement [

	self
		doubt: anAccessibleElement
		because: ('It is in the element {1}, and a script says what that is.' format: { aParent element name })
		advice: ('Look at whether the script gives it one of these roles: {1}.' format:
				 { (', ' join: (HTML5AriaRole named: anAccessibleElement explicitRole) contextRoles) })
]

{ #category : 'private' }
HTML5RequiredParentRule >> textOf: someRoles [

	^ ' or ' join: someRoles
]
