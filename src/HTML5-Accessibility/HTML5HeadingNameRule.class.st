"
A heading must have a text. Many people go through a page from heading to heading.
"
Class {
	#name : 'HTML5HeadingNameRule',
	#superclass : 'HTML5NameRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5HeadingNameRule class >> id [

	^ 'ffd0e9'
]

{ #category : 'accessing' }
HTML5HeadingNameRule class >> title [

	^ 'Heading has non-empty accessible name'
]

{ #category : 'private' }
HTML5HeadingNameRule >> advice [
	^ 'Write a text in the heading, or remove the element.'
]

{ #category : 'checking' }
HTML5HeadingNameRule >> appliesTo: anAccessibleElement [
	^ anAccessibleElement element isHTML and: [ anAccessibleElement role = 'heading' and: [ anAccessibleElement isIncluded ] ]
]
