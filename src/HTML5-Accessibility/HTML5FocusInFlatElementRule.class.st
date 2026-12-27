"
In a button and some other elements, a screen reader gets only the text. So nothing in them may take the focus: a person comes to it with the Tab key and hears nothing.
"
Class {
	#name : 'HTML5FocusInFlatElementRule',
	#superclass : 'HTML5AccessibilityRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5FocusInFlatElementRule class >> criteria [

	^ #( '4.1.2' )
]

{ #category : 'accessing' }
HTML5FocusInFlatElementRule class >> id [

	^ '307n5z'
]

{ #category : 'accessing' }
HTML5FocusInFlatElementRule class >> title [

	^ 'Element with presentational children has no focusable content'
]

{ #category : 'checking' }
HTML5FocusInFlatElementRule >> appliesTo: anAccessibleElement [

	^ (self isHTMLorSVG: anAccessibleElement) and: [ anAccessibleElement hidesChildren ]
]

{ #category : 'checking' }
HTML5FocusInFlatElementRule >> checkElement: anAccessibleElement [

	| found |
	found := self reachableIn: anAccessibleElement element.
	found ifNil: [ ^ self pass: anAccessibleElement because: 'Nothing in it takes the focus.' ].
	self
		fail: anAccessibleElement
		because: ('The Tab key comes to the element {1} in it, but for a screen reader there is only text in {2}.' format: {
					 found name.
					 (self roleTextOf: anAccessibleElement) })
		advice: 'Put the inner element outside, or give it the attribute tabindex="-1" when nobody needs it.'
]

{ #category : 'private' }
HTML5FocusInFlatElementRule >> reachableIn: anElement [
	"A page can be very deep, so I use no recursion."

	| waiting node |
	waiting := OrderedCollection withAll: (tree flat childrenOf: anElement).
	[ waiting isEmpty ] whileFalse: [
			node := waiting removeFirst.
			node isElement ifTrue: [
					(tree at: node) isReachable ifTrue: [ ^ node ].
					waiting addAllFirst: (tree flat childrenOf: node) ] ].
	^ nil
]
