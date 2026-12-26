"
The language of the page must be one that the registry of IANA has: see HTML5LanguageTag. Only the first part counts, so en-anything is right.
"
Class {
	#name : 'HTML5PageLanguageTagRule',
	#superclass : 'HTML5PageRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5PageLanguageTagRule class >> criteria [

	^ #( '3.1.1' )
]

{ #category : 'accessing' }
HTML5PageLanguageTagRule class >> id [

	^ 'bf051a'
]

{ #category : 'accessing' }
HTML5PageLanguageTagRule class >> title [

	^ 'HTML page lang attribute has valid language tag'
]

{ #category : 'checking' }
HTML5PageLanguageTagRule >> checkPage: anAccessibleElement [

	(self isBlank: (anAccessibleElement attributeAt: 'lang')) ifFalse: [ self checkLanguageOf: anAccessibleElement ]
]
