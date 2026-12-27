"
The html element must say the language of the page. A screen reader chooses the voice by it.
"
Class {
	#name : 'HTML5PageLanguageRule',
	#superclass : 'HTML5PageRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5PageLanguageRule class >> criteria [

	^ #( '3.1.1' )
]

{ #category : 'accessing' }
HTML5PageLanguageRule class >> id [

	^ 'b5c3f8'
]

{ #category : 'accessing' }
HTML5PageLanguageRule class >> title [

	^ 'HTML page has lang attribute'
]

{ #category : 'checking' }
HTML5PageLanguageRule >> checkPage: anAccessibleElement [

	| language |
	language := anAccessibleElement attributeAt: 'lang'.
	(self isBlank: language) ifFalse: [
		^ self pass: anAccessibleElement because: ('The page says that its language is {1}.' format: { language }) ].
	self
		fail: anAccessibleElement
		because: 'The page does not say its language.'
		advice: 'Add the attribute lang to the element html, such as lang="en".'
]
