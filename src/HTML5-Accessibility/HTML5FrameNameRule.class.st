"
An iframe must have a name. A person hears it before the page in the frame, and can go past it.
"
Class {
	#name : 'HTML5FrameNameRule',
	#superclass : 'HTML5NameRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5FrameNameRule class >> criteria [

	^ #( '4.1.2' )
]

{ #category : 'accessing' }
HTML5FrameNameRule class >> id [

	^ 'cae760'
]

{ #category : 'accessing' }
HTML5FrameNameRule class >> title [

	^ 'Iframe element has non-empty accessible name'
]

{ #category : 'private' }
HTML5FrameNameRule >> advice [
	^ 'Say with the attribute title what is in the frame.'
]

{ #category : 'checking' }
HTML5FrameNameRule >> appliesTo: anAccessibleElement [
	^ (anAccessibleElement element isHTMLNamed: 'iframe') and: [
		  (anAccessibleElement tabIndex ifNil: [ 0 ]) >= 0 and: [ anAccessibleElement isMarkedDecorative not and: [ anAccessibleElement isIncluded ] ] ]
]
