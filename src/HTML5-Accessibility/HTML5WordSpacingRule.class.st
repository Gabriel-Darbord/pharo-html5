"
The space between words must be at least 0.16 times the size of the font.
"
Class {
	#name : 'HTML5WordSpacingRule',
	#superclass : 'HTML5TextSpacingRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5WordSpacingRule class >> criteria [

	^ #( '1.4.12' )
]

{ #category : 'accessing' }
HTML5WordSpacingRule class >> id [

	^ '9e45ec'
]

{ #category : 'accessing' }
HTML5WordSpacingRule class >> title [

	^ 'Important word spacing in style attributes is wide enough'
]

{ #category : 'private' }
HTML5WordSpacingRule >> property [

	^ 'word-spacing'
]

{ #category : 'private' }
HTML5WordSpacingRule >> smallest [

	^ 0.16
]
