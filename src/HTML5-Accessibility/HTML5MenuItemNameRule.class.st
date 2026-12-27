"
An item of a menu must have a name.
"
Class {
	#name : 'HTML5MenuItemNameRule',
	#superclass : 'HTML5NameRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5MenuItemNameRule class >> criteria [

	^ #( '4.1.2' )
]

{ #category : 'accessing' }
HTML5MenuItemNameRule class >> id [

	^ 'm6b1q3'
]

{ #category : 'accessing' }
HTML5MenuItemNameRule class >> title [

	^ 'Menuitem has non-empty accessible name'
]

{ #category : 'private' }
HTML5MenuItemNameRule >> advice [
	^ 'Write a text in the item, or give it the attribute aria-label.'
]

{ #category : 'checking' }
HTML5MenuItemNameRule >> appliesTo: anAccessibleElement [
	^ anAccessibleElement element isHTML and: [ anAccessibleElement role = 'menuitem' and: [ anAccessibleElement isIncluded ] ]
]
