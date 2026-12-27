"
I am the parent of the rules about a page that loads itself again, or that goes to another one, after some time. A person who reads slowly loses the place.

I look at the first meta element whose text the HTML standard accepts: https://html.spec.whatwg.org/multipage/semantics.html#attr-meta-http-equiv-refresh
"
Class {
	#name : 'HTML5RefreshRule',
	#superclass : 'HTML5PageRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'private' }
HTML5RefreshRule >> allows: aNumber [

	^ self subclassResponsibility
]

{ #category : 'checking' }
HTML5RefreshRule >> check [
	"The first element with a right text counts."

	tree elements
		detect: [ :each |
				(each element isHTMLNamed: 'meta') and: [
					(each wordAt: 'http-equiv') = 'refresh' and: [ (self secondsIn: (each attributeAt: 'content')) isNotNil ] ] ]
		ifFound: [ :each | self checkElement: each ]
]

{ #category : 'checking' }
HTML5RefreshRule >> checkElement: anAccessibleElement [

	| seconds |
	seconds := self secondsIn: (anAccessibleElement attributeAt: 'content').
	seconds = 0 ifTrue: [ ^ self pass: anAccessibleElement because: 'The browser goes to the other page at once.' ].
	(self allows: seconds) ifTrue: [
		^ self pass: anAccessibleElement because: ('The page stays for {1} seconds.' format: { seconds asString }) ].
	self
		fail: anAccessibleElement
		because: ('The page goes away after {1} seconds, whether a person has read it or not.' format: { seconds asString })
		advice: 'Remove the element. When the page has moved, let the server send the reader to the new one.'
]

{ #category : 'private' }
HTML5RefreshRule >> digitsOn: aStream [

	^ String streamContents: [ :found | [ self isDigit: aStream peek ] whileTrue: [ found nextPut: aStream next ] ]
]

{ #category : 'private' }
HTML5RefreshRule >> isDigit: aCharacter [

	^ aCharacter isNotNil and: [ aCharacter between: $0 and: $9 ]
]

{ #category : 'private' }
HTML5RefreshRule >> secondsIn: aString [
	"Answer nil when a browser does not accept the text. After the number there can be an address, but only after a space, a semicolon or a comma. A part behind a point does not count."

	| stream digits |
	stream := (aString trimLeft: [ :each | HTML5Characters whitespace includes: each ]) readStream.
	digits := self digitsOn: stream.
	(digits isEmpty and: [ stream peek ~= $. ]) ifTrue: [ ^ nil ].
	[ stream peek = $. or: [ self isDigit: stream peek ] ] whileTrue: [ stream next ].
	(stream atEnd or: [ ';,' , HTML5Characters whitespace asString includes: stream peek ]) ifFalse: [ ^ nil ].
	^ digits isEmpty
		  ifTrue: [ 0 ]
		  ifFalse: [ digits asInteger ]
]
