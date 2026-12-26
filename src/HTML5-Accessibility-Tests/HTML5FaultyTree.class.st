"
I am a tree with a planted fault: another class finds the names, or another class stands for the elements. HTML5AccessibilityFaultsTest checks that the tests see the difference.
"
Class {
	#name : 'HTML5FaultyTree',
	#superclass : 'HTML5AccessibilityTree',
	#instVars : [
		'nameClass',
		'elementClass'
	],
	#category : 'HTML5-Accessibility-Tests-Faults',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Faults'
}

{ #category : 'private' }
HTML5FaultyTree >> classFor: anElement [

	^ (elementClass isNotNil and: [ anElement isHTML ])
		  ifTrue: [ elementClass ]
		  ifFalse: [ super classFor: anElement ]
]

{ #category : 'accessing' }
HTML5FaultyTree >> elementClass: aClass [

	elementClass := aClass
]

{ #category : 'accessing' }
HTML5FaultyTree >> nameClass [

	^ nameClass ifNil: [ super nameClass ]
]

{ #category : 'accessing' }
HTML5FaultyTree >> nameClass: aClass [

	nameClass := aClass
]
