"
A page may go to another one at once, or after more than 20 hours.
"
Class {
	#name : 'HTML5RefreshDelayRule',
	#superclass : 'HTML5RefreshRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5RefreshDelayRule class >> criteria [

	^ #( '2.2.1' '2.2.4' '3.2.5' )
]

{ #category : 'accessing' }
HTML5RefreshDelayRule class >> id [

	^ 'bc659a'
]

{ #category : 'accessing' }
HTML5RefreshDelayRule class >> title [

	^ 'Meta element has no refresh delay'
]

{ #category : 'private' }
HTML5RefreshDelayRule >> allows: aNumber [
	"WCAG makes an exception for more than 20 hours."

	^ aNumber > (20 * 60 * 60)
]
