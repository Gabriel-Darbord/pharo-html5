"
A part of an SVG picture that says with its role that it is a picture must have a name, for example from a title element.
"
Class {
	#name : 'HTML5DrawingNameRule',
	#superclass : 'HTML5NameRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5DrawingNameRule class >> criteria [

	^ #( '1.1.1' )
]

{ #category : 'accessing' }
HTML5DrawingNameRule class >> id [

	^ '7d6734'
]

{ #category : 'accessing' }
HTML5DrawingNameRule class >> title [

	^ 'SVG element with explicit role has non-empty accessible name'
]

{ #category : 'private' }
HTML5DrawingNameRule >> advice [
	^ 'Add a title element as the first child, or the attribute aria-label.'
]

{ #category : 'checking' }
HTML5DrawingNameRule >> appliesTo: anAccessibleElement [
	^ anAccessibleElement element isSVG and: [
		  (#( 'img' 'graphics-document' 'graphics-symbol' ) includes: anAccessibleElement explicitRole) and: [ anAccessibleElement isIncluded ] ]
]
