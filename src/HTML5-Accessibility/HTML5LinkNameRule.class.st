"
A link must have a name. A link around a picture has the text of the picture.
"
Class {
	#name : 'HTML5LinkNameRule',
	#superclass : 'HTML5NameRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5LinkNameRule class >> criteria [

	^ #( '2.4.4' '2.4.9' '4.1.2' )
]

{ #category : 'accessing' }
HTML5LinkNameRule class >> id [

	^ 'c487ae'
]

{ #category : 'accessing' }
HTML5LinkNameRule class >> title [

	^ 'Link has non-empty accessible name'
]

{ #category : 'private' }
HTML5LinkNameRule >> advice [
	^ 'Write a text in the link that says where it goes. When it shows only a picture, give the picture a text.'
]

{ #category : 'checking' }
HTML5LinkNameRule >> appliesTo: anAccessibleElement [
	^ anAccessibleElement element isHTML and: [ (anAccessibleElement is: 'link') and: [ anAccessibleElement isIncluded ] ]
]
