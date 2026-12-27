"
The summary of a details element is a button, so it must have a name. The triangle in front of it is none.
"
Class {
	#name : 'HTML5SummaryNameRule',
	#superclass : 'HTML5NameRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5SummaryNameRule class >> criteria [

	^ #( '4.1.2' )
]

{ #category : 'accessing' }
HTML5SummaryNameRule class >> id [

	^ '2t702h'
]

{ #category : 'accessing' }
HTML5SummaryNameRule class >> title [

	^ 'Summary element has non-empty accessible name'
]

{ #category : 'private' }
HTML5SummaryNameRule >> advice [
	^ 'Write a text in the summary element.'
]

{ #category : 'checking' }
HTML5SummaryNameRule >> appliesTo: anAccessibleElement [
	^ anAccessibleElement isSummary and: [
		  (anAccessibleElement explicitRole isNil or: [ anAccessibleElement isMarkedDecorative ]) and: [ anAccessibleElement isIncluded ] ]
]
