"
The space between letters must be at least 0.12 times the size of the font.
"
Class {
	#name : 'HTML5LetterSpacingRule',
	#superclass : 'HTML5TextSpacingRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5LetterSpacingRule class >> criteria [

	^ #( '1.4.12' )
]

{ #category : 'accessing' }
HTML5LetterSpacingRule class >> id [

	^ '24afc2'
]

{ #category : 'accessing' }
HTML5LetterSpacingRule class >> title [

	^ 'Important letter spacing in style attributes is wide enough'
]

{ #category : 'private' }
HTML5LetterSpacingRule >> property [

	^ 'letter-spacing'
]

{ #category : 'private' }
HTML5LetterSpacingRule >> smallest [

	^ 0.12
]
