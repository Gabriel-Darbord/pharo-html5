"
A page must have a title with a text. It is the first thing that a screen reader says of a page, and it is in the list of the open tabs.
"
Class {
	#name : 'HTML5PageTitleRule',
	#superclass : 'HTML5PageRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5PageTitleRule class >> criteria [

	^ #( '2.4.2' )
]

{ #category : 'accessing' }
HTML5PageTitleRule class >> id [

	^ '2779a5'
]

{ #category : 'accessing' }
HTML5PageTitleRule class >> title [

	^ 'HTML page has non-empty title'
]

{ #category : 'checking' }
HTML5PageTitleRule >> advice [

	^ 'Say in a title element in the head what the page is about.'
]

{ #category : 'checking' }
HTML5PageTitleRule >> checkPage: anAccessibleElement [
	"The first title counts, wherever it is. A shadow tree and an SVG picture have others that do not count."

	| title text |
	title := anAccessibleElement element firstElementSelect: [ :each | each isHTMLNamed: 'title' ].
	title ifNil: [ ^ self fail: anAccessibleElement because: 'The page has no title.' advice: self advice ].
	text := title text trimBoth.
	text
		ifEmpty: [ self fail: anAccessibleElement because: 'The title of the page is empty.' advice: self advice ]
		ifNotEmpty: [ self pass: anAccessibleElement because: ('The title is "{1}".' format: { text }) ]
]
