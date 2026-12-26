"
A button that is a picture must have a name. The browser has one for it, ""Submit Query"", but that says nothing.
"
Class {
	#name : 'HTML5ImageButtonNameRule',
	#superclass : 'HTML5NameRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5ImageButtonNameRule class >> criteria [

	^ #( '1.1.1' '4.1.2' )
]

{ #category : 'accessing' }
HTML5ImageButtonNameRule class >> id [

	^ '59796f'
]

{ #category : 'accessing' }
HTML5ImageButtonNameRule class >> title [

	^ 'Image button has non-empty accessible name'
]

{ #category : 'private' }
HTML5ImageButtonNameRule >> advice [
	^ 'Say with the attribute alt what the button does.'
]

{ #category : 'checking' }
HTML5ImageButtonNameRule >> appliesTo: anAccessibleElement [
	^ anAccessibleElement isImageButton and: [ anAccessibleElement isIncluded ]
]

{ #category : 'private' }
HTML5ImageButtonNameRule >> nameOf: anAccessibleElement [
	"The name that the browser gives does not count."

	| name |
	name := super nameOf: anAccessibleElement.
	^ name = 'Submit Query'
		  ifTrue: [ '' ]
		  ifFalse: [ name ]
]
