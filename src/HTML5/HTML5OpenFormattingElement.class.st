"
I am an element such as `b` or `a`, which goes on in the next block when the page closes the block before it. I am an entry of the list of active formatting elements (13.2.4.3 of the HTML Standard), of the stack of open elements, or of both.

When the parser opens my element again it makes a new one from my tag, and I stay the entry in the list.

My signature is equal for two entries when their tags have the same name and the same attributes, in any order.
"
Class {
	#name : 'HTML5OpenFormattingElement',
	#superclass : 'HTML5OpenElement',
	#instVars : [
		'isActive',
		'earlier',
		'later',
		'signature'
	],
	#category : 'HTML5-Tree Construction',
	#package : 'HTML5',
	#tag : 'Tree Construction'
}

{ #category : 'private' }
HTML5OpenFormattingElement >> computeSignature [
	"No name of an attribute has a space or an equals sign in it but as its first character, and the sizes tell where the values end."

	| parts |
	tag attributes ifNil: [ ^ tag name ].
	parts := tag attributes asArray collect: [ :each |
			         String streamContents: [ :stream |
					         stream
						         nextPutAll: each name;
						         space;
						         print: each value size;
						         space;
						         nextPutAll: each value ] ].
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: tag name;
				  space.
			  parts sort do: [ :each | stream nextPutAll: each ] ]
]

{ #category : 'list' }
HTML5OpenFormattingElement >> earlier [
	"Answer the entry before me in the list, or nil after a marker."

	^ earlier
]

{ #category : 'list' }
HTML5OpenFormattingElement >> earlier: anEntry [

	earlier := anEntry
]

{ #category : 'list' }
HTML5OpenFormattingElement >> element: anElement [
	"The element takes the place of the one I had, in the list and in the stack."

	element := anElement.
	container := anElement
]

{ #category : 'initialization' }
HTML5OpenFormattingElement >> element: anElement kind: aKind tag: aTag [

	super element: anElement kind: aKind tag: aTag.
	isActive := false
]

{ #category : 'testing' }
HTML5OpenFormattingElement >> isActive [

	^ isActive
]

{ #category : 'list' }
HTML5OpenFormattingElement >> isActive: aBoolean [

	isActive := aBoolean
]

{ #category : 'testing' }
HTML5OpenFormattingElement >> isSigned [
	"Whether I was compared with other entries."

	^ signature isNotNil
]

{ #category : 'list' }
HTML5OpenFormattingElement >> later [

	^ later
]

{ #category : 'list' }
HTML5OpenFormattingElement >> later: anEntry [

	later := anEntry
]

{ #category : 'accessing' }
HTML5OpenFormattingElement >> signature [

	^ signature ifNil: [ signature := self computeSignature ]
]
