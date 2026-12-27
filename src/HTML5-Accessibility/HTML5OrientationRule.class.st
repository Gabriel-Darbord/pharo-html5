"
A page must not turn itself back when a person turns the telephone. I compare the angle of each element on a screen that is upright with that on one that lies.
"
Class {
	#name : 'HTML5OrientationRule',
	#superclass : 'HTML5AccessibilityRule',
	#instVars : [
		'turned'
	],
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5OrientationRule class >> criteria [

	^ #( '1.3.4' )
]

{ #category : 'accessing' }
HTML5OrientationRule class >> id [

	^ 'b33eff'
]

{ #category : 'accessing' }
HTML5OrientationRule class >> title [

	^ 'Orientation of the page is not restricted using CSS transforms'
]

{ #category : 'checking' }
HTML5OrientationRule >> appliesTo: anAccessibleElement [

	| element |
	element := anAccessibleElement element.
	^ element isHTML and: [
			  ({
				   self styles.
				   turned } anySatisfy: [ :each | self turns: element with: each ]) and: [ self showsSomething: element ] ]
]

{ #category : 'checking' }
HTML5OrientationRule >> check [
	"To read the styles for a second screen takes time, and few pages need it."

	self styles hasOrientationRules ifFalse: [ ^ self ].
	turned := self styles turned.
	turned readAll.
	super check
]

{ #category : 'checking' }
HTML5OrientationRule >> checkElement: anAccessibleElement [

	| first second difference |
	first := self styles degreesOf: anAccessibleElement element.
	second := turned degreesOf: anAccessibleElement element.
	(first isNil or: [ second isNil ]) ifTrue: [
		^ self doubt: anAccessibleElement because: 'I cannot read by how much the styles turn it.' advice: 'Turn a telephone and look.' ].
	difference := (first - second) abs \\ 180.
	(difference between: 89 and: 91) ifFalse: [
		^ self pass: anAccessibleElement because: 'It does not turn back when a person turns the screen.' ].
	self
		fail: anAccessibleElement
		because: 'The styles turn it back when a person turns the screen.'
		advice: 'Remove the rotation from the media query, and let the page fit both ways to hold the screen.'
]

{ #category : 'testing' }
HTML5OrientationRule >> hasStyles [
	"A sheet can count only on the screen that a person turned."

	^ super hasStyles and: [ turned isComplete ]
]

{ #category : 'testing' }
HTML5OrientationRule >> isUnsure [

	^ super isUnsure or: [ turned isNotNil and: [ turned isUnsure ] ]
]

{ #category : 'private' }
HTML5OrientationRule >> turns: anElement with: someStyles [
	"Do the styles turn the element only for one way to hold the screen? An angle of zero counts too."

	^ #( 'transform' 'rotate' ) anySatisfy: [ :each |
			  (someStyles declarationOf: each for: anElement) ifNil: [ false ] ifNotNil: [ :found |
					  (someStyles isForOrientation: found) and: [
						  each = 'rotate' or: [ #( 'rotate' 'matrix' ) anySatisfy: [ :name | found value asLowercase includesSubstring: name ] ] ] ] ]
]
