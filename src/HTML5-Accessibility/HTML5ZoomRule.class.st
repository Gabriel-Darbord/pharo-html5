"
A page must not forbid a person to make it larger on a telephone.
"
Class {
	#name : 'HTML5ZoomRule',
	#superclass : 'HTML5AccessibilityRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5ZoomRule class >> criteria [

	^ #( '1.4.4' )
]

{ #category : 'accessing' }
HTML5ZoomRule class >> id [

	^ 'b4f0c3'
]

{ #category : 'testing' }
HTML5ZoomRule class >> readsStyles [

	^ false
]

{ #category : 'accessing' }
HTML5ZoomRule class >> title [

	^ 'Meta viewport allows for zoom'
]

{ #category : 'private' }
HTML5ZoomRule >> advice [

	^ 'Remove user-scalable and maximum-scale from the attribute content.'
]

{ #category : 'checking' }
HTML5ZoomRule >> appliesTo: anAccessibleElement [

	^ (anAccessibleElement element isHTMLNamed: 'meta') and: [
			  (anAccessibleElement wordAt: 'name') = 'viewport' and: [
				  #( 'user-scalable' 'maximum-scale' ) anySatisfy: [ :each | (self settingsOf: anAccessibleElement) includesKey: each ] ] ]
]

{ #category : 'checking' }
HTML5ZoomRule >> checkElement: anAccessibleElement [

	| settings scalable maximum |
	settings := self settingsOf: anAccessibleElement.
	scalable := settings at: 'user-scalable' ifAbsent: [ 'yes' ].
	maximum := settings at: 'maximum-scale' ifAbsent: [ 'device-width' ].
	(self letsZoom: scalable) ifFalse: [
			^ self
				  fail: anAccessibleElement
				  because: ('user-scalable={1} forbids to make the page larger.' format: { scalable })
				  advice: self advice ].
	(self isLarge: maximum)
		ifTrue: [ self pass: anAccessibleElement because: 'A person can make the page larger.' ]
		ifFalse: [
				self
					fail: anAccessibleElement
					because: ('maximum-scale={1} does not let the page become twice as large.' format: { maximum })
					advice: self advice ]
]

{ #category : 'private' }
HTML5ZoomRule >> isLarge: aString [
	"A browser drops a negative number."

	| number |
	(#( 'device-width' 'device-height' ) includes: aString) ifTrue: [ ^ true ].
	number := self numberIn: aString.
	^ number < 0 or: [ number >= 2 ]
]

{ #category : 'private' }
HTML5ZoomRule >> letsZoom: aString [

	(#( 'yes' 'device-width' 'device-height' ) includes: aString) ifTrue: [ ^ true ].
	^ (self numberIn: aString) abs >= 1
]

{ #category : 'private' }
HTML5ZoomRule >> numberIn: aString [
	"Answer the number that the text starts with. For any other text a browser takes 0."

	| size |
	size := aString detectIndex: [ :each | ('+-.0123456789' includes: each) not ] ifNone: [ aString size + 1 ].
	size = 1 ifTrue: [ ^ 0 ].
	^ (HTML5StyleLength readNumber: (aString first: size - 1)) ifNil: [ 0 ]
]

{ #category : 'private' }
HTML5ZoomRule >> readSettingOn: aStream do: aBlock [
	"What is between the name and the equals sign has no meaning. A name without a value is no setting."

	| name |
	self skip: ',;=' , HTML5Characters whitespace asString on: aStream.
	name := self readWordOn: aStream.
	[ aStream atEnd or: [ ',;=' includes: aStream peek ] ] whileFalse: [ aStream next ].
	self skip: '=' , HTML5Characters whitespace asString on: aStream.
	(aStream atEnd or: [ ',;' includes: aStream peek ]) ifFalse: [ aBlock value: name value: (self readWordOn: aStream) ]
]

{ #category : 'private' }
HTML5ZoomRule >> readWordOn: aStream [

	^ String streamContents: [ :word |
			  [ aStream atEnd or: [ (',;=' includes: aStream peek) or: [ HTML5Characters whitespace includes: aStream peek ] ] ]
				  whileFalse: [ word nextPut: aStream next ] ]
]

{ #category : 'private' }
HTML5ZoomRule >> settingsOf: anAccessibleElement [
	"The text is a list such as width=device-width, user-scalable=no. I read it as https://www.w3.org/TR/css-viewport-1/#parsing-algorithm says: spaces can be around the equals sign, and a space can stand between two settings. The last value of a name counts."

	| settings stream |
	settings := Dictionary new.
	stream := (anAccessibleElement wordAt: 'content') readStream.
	[ stream atEnd ] whileFalse: [ self readSettingOn: stream do: [ :name :value | settings at: name put: value ] ].
	^ settings
]

{ #category : 'private' }
HTML5ZoomRule >> skip: aString on: aStream [

	[ aStream atEnd not and: [ aString includes: aStream peek ] ] whileTrue: [ aStream next ]
]
