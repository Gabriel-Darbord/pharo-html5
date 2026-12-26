"
An element that says that it means nothing must not have what gives it a meaning again: a name, another attribute of WAI-ARIA, or the focus. A screen reader then says it in spite of all.
"
Class {
	#name : 'HTML5DecorativeRule',
	#superclass : 'HTML5AccessibilityRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5DecorativeRule class >> id [

	^ '46ca7f'
]

{ #category : 'accessing' }
HTML5DecorativeRule class >> title [

	^ 'Element marked as decorative is not exposed'
]

{ #category : 'checking' }
HTML5DecorativeRule >> appliesTo: anAccessibleElement [

	^ anAccessibleElement isMarkedDecorative
]

{ #category : 'checking' }
HTML5DecorativeRule >> checkElement: anAccessibleElement [

	anAccessibleElement isIncluded ifFalse: [ ^ self pass: anAccessibleElement because: 'A screen reader does not say it.' ].
	self
		fail: anAccessibleElement
		because: 'The page says that it means nothing, but ' , (anAccessibleElement isFocusable
				 ifTrue: [ 'a person can reach it with the keyboard.' ]
				 ifFalse: [ 'it has an attribute of WAI-ARIA. So a screen reader says it.' ])
		advice: 'Remove the attribute, or do not mark the element as one that means nothing.'
]
