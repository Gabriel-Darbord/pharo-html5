"
A page may go to another one at once, but never later. This is stricter than HTML5RefreshDelayRule: its criteria are of the level AAA.
"
Class {
	#name : 'HTML5AnyRefreshDelayRule',
	#superclass : 'HTML5RefreshRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5AnyRefreshDelayRule class >> criteria [

	^ #( '2.2.4' '3.2.5' )
]

{ #category : 'accessing' }
HTML5AnyRefreshDelayRule class >> id [

	^ 'bisz58'
]

{ #category : 'accessing' }
HTML5AnyRefreshDelayRule class >> title [

	^ 'Meta element has no refresh delay (no exception)'
]

{ #category : 'private' }
HTML5AnyRefreshDelayRule >> allows: aNumber [

	^ false
]
