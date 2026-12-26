"
An object element that shows a picture, or that plays a sound or a film, must have a name. What is between its tags is no name: a browser shows it only when it cannot show the object.

I look at the attribute type, and then at the end of the address. When neither says what the object is, I cannot tell.
"
Class {
	#name : 'HTML5ObjectNameRule',
	#superclass : 'HTML5NameRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5ObjectNameRule class >> criteria [

	^ #( '1.1.1' )
]

{ #category : 'accessing' }
HTML5ObjectNameRule class >> id [

	^ '8fc3b6'
]

{ #category : 'accessing' }
HTML5ObjectNameRule class >> title [

	^ 'Object element rendering non-text content has non-empty accessible name'
]

{ #category : 'private' }
HTML5ObjectNameRule >> advice [
	^ 'Say with the attribute title what the object shows. The text between its tags does not count.'
]

{ #category : 'checking' }
HTML5ObjectNameRule >> appliesTo: anAccessibleElement [
	^ (anAccessibleElement element isHTMLNamed: 'object') and: [
		  anAccessibleElement explicitRole isNil and: [ (self showsMedia: anAccessibleElement) ~= false and: [ anAccessibleElement isIncluded ] ] ]
]

{ #category : 'checking' }
HTML5ObjectNameRule >> checkElement: anAccessibleElement [
	(anAccessibleElement name isEmpty and: [ (self showsMedia: anAccessibleElement) isNil ]) ifFalse: [ ^ super checkElement: anAccessibleElement ].
	self
		doubt: anAccessibleElement
		because: 'It has no name, and the page does not say what it shows.'
		advice: 'If it shows a picture, or plays a sound or a film, say with the attribute title what that is.'
]

{ #category : 'private' }
HTML5ObjectNameRule >> mediaEndings [
	^ #( 'apng' 'avif' 'bmp' 'gif' 'ico' 'jpeg' 'jpg' 'png' 'svg' 'webp' "sounds" 'aac' 'flac' 'm4a' 'mid' 'mp3' 'oga' 'ogg' 'opus'
	   'wav' "films" 'avi' 'm4v' 'mov' 'mp4' 'mpeg' 'mpg' 'ogv' 'webm' 'wmv' )
]

{ #category : 'private' }
HTML5ObjectNameRule >> showsMedia: anAccessibleElement [
	"Is it a picture, a sound or a film? Answer nil when the page does not say it."

	| type address ending |
	type := anAccessibleElement wordAt: 'type'.
	type isEmpty ifFalse: [ ^ #( 'image/' 'audio/' 'video/' ) anySatisfy: [ :each | type beginsWith: each ] ].
	address := ((anAccessibleElement wordAt: 'data') copyUpTo: $?) copyUpTo: $#.
	address isEmpty ifTrue: [ ^ false ].
	ending := ((address splitOn: $/) last splitOn: $.) last.
	(self mediaEndings includes: ending) ifTrue: [ ^ true ].
	^ (#( 'htm' 'html' 'xhtml' 'pdf' 'txt' 'swf' 'xml' ) includes: ending)
		  ifFalse: [ nil ]
		  ifTrue: [ false ]
]
