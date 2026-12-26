"
I test the fast answer to whether a page has an article.
"
Class {
	#name : 'HTML5ArticleQuickTestTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Article-Tests-Units',
	#package : 'HTML5-Article-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5ArticleQuickTestTest >> assert: aBoolean for: aString [

	self assert: (HTML5ArticleQuickTest new passes: (HTML5Parser parse: aString)) equals: aBoolean
]

{ #category : 'tests' }
HTML5ArticleQuickTestTest >> testElements [

	#( '<pre>' '<article>' '<div><br>' '<ul></ul><p>' ) do: [ :each | self assert: true for: each , (self text: 600) ].
	#( '' '<div>' '<ul><li><p>' '<p hidden>' '<p class=comment>' '<p><script>' '<p><!--' ) do: [ :each |
		self assert: false for: each , (self text: 600) ]
]

{ #category : 'tests' }
HTML5ArticleQuickTestTest >> testLength [
	"A paragraph gives the square root of its length over 140. The sum must be more than 20."

	self
		assert: false for: '<p>' , (self text: 540);
		assert: true for: '<p>' , (self text: 541);
		assert: false for: '<p>' , (self text: 540) , '<p>' , (self text: 140);
		assert: true for: '<p>' , (self text: 540) , '<p>' , (self text: 141)
]

{ #category : 'tests' }
HTML5ArticleQuickTestTest >> testWhiteSpaceAtTheEnds [

	| space |
	space := String new: 100 withAll: Character space.
	self
		assert: false for: '<p>' , space , '<b>' , space , (self text: 540) , '</b>' , space , '</p>';
		assert: true for: '<p>' , (self text: 270) , space , (self text: 171)
]

{ #category : 'tests' }
HTML5ArticleQuickTestTest >> testWithoutSpaces [
	"Each of these characters says as much as three letters."

	self
		assert: true for: '<p>' , (String new: 181 withAll: (Character value: 16r4E00));
		assert: false for: '<p>' , (String new: 180 withAll: (Character value: 16r4E00))
]

{ #category : 'private' }
HTML5ArticleQuickTestTest >> text: aNumber [

	^ String new: aNumber withAll: $a
]
