"
I am the parent of the rules about the attributes whose name starts with aria-. I give a result for each attribute, not for each element.
"
Class {
	#name : 'HTML5AriaAttributeRule',
	#superclass : 'HTML5AccessibilityRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'checking' }
HTML5AriaAttributeRule >> appliesTo: anAccessibleElement [

	^ (self isHTMLorSVG: anAccessibleElement) and: [ anAccessibleElement isIncluded ]
]

{ #category : 'checking' }
HTML5AriaAttributeRule >> appliesToAttribute: aName value: aString [

	^ (HTML5AriaAttribute named: aName) isNotNil
]

{ #category : 'checking' }
HTML5AriaAttributeRule >> checkAttribute: aName value: aString of: anAccessibleElement [

	^ self subclassResponsibility
]

{ #category : 'checking' }
HTML5AriaAttributeRule >> checkElement: anAccessibleElement [
	"The parser writes the names in lowercase. Each check adds one result."

	anAccessibleElement element attributes do: [ :each |
			((each name beginsWith: 'aria-') and: [ self appliesToAttribute: each name value: each value ]) ifTrue: [
					self checkAttribute: each name value: each value of: anAccessibleElement.
					results last attribute: each name ] ]
]
