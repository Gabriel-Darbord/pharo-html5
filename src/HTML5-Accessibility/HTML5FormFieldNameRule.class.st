"
A field of a form must have a name. A label element gives the best one, because everybody sees it.
"
Class {
	#name : 'HTML5FormFieldNameRule',
	#superclass : 'HTML5NameRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5FormFieldNameRule class >> criteria [

	^ #( '4.1.2' )
]

{ #category : 'accessing' }
HTML5FormFieldNameRule class >> id [

	^ 'e086e5'
]

{ #category : 'accessing' }
HTML5FormFieldNameRule class >> title [

	^ 'Form field has non-empty accessible name'
]

{ #category : 'private' }
HTML5FormFieldNameRule >> advice [
	^ 'Add a label element for the field. When there is no place for one, use the attribute aria-label.'
]

{ #category : 'checking' }
HTML5FormFieldNameRule >> appliesTo: anAccessibleElement [
	^ anAccessibleElement isField and: [ anAccessibleElement isIncluded ]
]
