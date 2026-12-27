"
A picture must have a text, or must say that it means nothing, with an empty attribute alt.
"
Class {
	#name : 'HTML5ImageNameRule',
	#superclass : 'HTML5NameRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5ImageNameRule class >> criteria [

	^ #( '1.1.1' )
]

{ #category : 'accessing' }
HTML5ImageNameRule class >> id [

	^ '23a2a8'
]

{ #category : 'accessing' }
HTML5ImageNameRule class >> title [

	^ 'Image has non-empty accessible name'
]

{ #category : 'private' }
HTML5ImageNameRule >> advice [
	^ 'Say with the attribute alt what the picture shows. When it is only there to look nice, write alt="".'
]

{ #category : 'checking' }
HTML5ImageNameRule >> appliesTo: anAccessibleElement [
	^ anAccessibleElement element isHTML and: [
		  ((anAccessibleElement element isNamed: 'img') or: [ anAccessibleElement role = 'img' ]) and: [ anAccessibleElement isHidden not ] ]
]

{ #category : 'checking' }
HTML5ImageNameRule >> checkElement: anAccessibleElement [
	anAccessibleElement isPresentational
		ifTrue: [ self pass: anAccessibleElement because: 'The page says that the picture means nothing.' ]
		ifFalse: [ super checkElement: anAccessibleElement ]
]
