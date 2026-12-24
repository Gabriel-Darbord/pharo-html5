"
I change a tree so that XML can hold it, as 13.2.9 Coercing an HTML DOM into an infoset says. A page can have names, comments and characters that XML does not allow.

```smalltalk
| fragment |
fragment := HTML5Parser parseFragment: '<foo<bar a:b=1 xmlns=x><!--a--b-->'.
HTML5XmlCoercion applyTo: fragment.
fragment html. ""'<fooU00003Cbar aU00003Ab=""""1""""><!--a- -b--></fooU00003Cbar>'""
```

I do all that the standard permits there for a tool that needs it, but I keep the document type and the content of templates. I change the tree itself; `copyTree` keeps the old one.
"
Class {
	#name : 'HTML5XmlCoercion',
	#superclass : 'Object',
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Writing',
	#package : 'HTML5',
	#tag : 'Writing'
}

{ #category : 'converting' }
HTML5XmlCoercion class >> applyTo: aNode [

	self new applyTo: aNode
]

{ #category : 'testing' }
HTML5XmlCoercion >> allows: aCharacter at: index [

	aCharacter == $: ifTrue: [ ^ false ].
	^ index = 1
		  ifTrue: [ HTML5Characters isXMLNameStart: aCharacter ]
		  ifFalse: [ HTML5Characters isXMLNameCharacter: aCharacter ]
]

{ #category : 'converting' }
HTML5XmlCoercion >> applyTo: aNode [
	"Change the node and all that is in it. The content of a template and a shadow root are trees of their own, and wait."

	| trees node top |
	trees := OrderedCollection with: aNode.
	[ trees isEmpty ] whileFalse: [
			top := node := trees removeLast.
			[ node isNil ] whileFalse: [
					node coerceWith: self.
					node innerTreesDo: [ :each | trees addLast: each ].
					node := node nextNodeInside: top ] ]
]

{ #category : 'names' }
HTML5XmlCoercion >> attributeNameFor: anAttribute [
	"Answer nil for a declaration of a namespace: the names of the tree do not need it. An attribute of SVG or MathML such as xlink:href keeps its prefix."

	| name |
	name := anAttribute name.
	(name = 'xmlns' or: [ name beginsWith: 'xmlns:' ]) ifTrue: [ ^ nil ].
	^ anAttribute namespace ifNil: [ self coerceName: name ] ifNotNil: [ name ]
]

{ #category : 'nodes' }
HTML5XmlCoercion >> coerceComment: aComment [
	"Two hyphens in a row get a space between them, and one at the end gets a space after it."

	aComment data: (String streamContents: [ :stream |
				 | isAfterHyphen |
				 isAfterHyphen := false.
				 (self coerceText: aComment data) do: [ :each |
						 (isAfterHyphen and: [ each == $- ]) ifTrue: [ stream space ].
						 stream nextPut: each.
						 isAfterHyphen := each == $- ].
				 isAfterHyphen ifTrue: [ stream space ] ])
]

{ #category : 'nodes' }
HTML5XmlCoercion >> coerceElement: anElement [

	| attributes |
	attributes := HTML5Attributes new.
	anElement attributesDo: [ :each |
			| name |
			name := self attributeNameFor: each.
			name ifNotNil: [ attributes put: (each copyNamed: name value: (self coerceText: each value)) ] ].
	anElement name: (self coerceName: anElement name) namespace: anElement namespace attributes: attributes
]

{ #category : 'names' }
HTML5XmlCoercion >> coerceName: aString [
	"Write each character that XML does not allow in a local name as U and six hexadecimal digits."

	(self isName: aString) ifTrue: [ ^ aString ].
	^ String streamContents: [ :stream |
			  aString withIndexDo: [ :each :index |
					  (self allows: each at: index)
						  ifTrue: [ stream nextPut: each ]
						  ifFalse: [
								  stream nextPut: $U.
								  each asInteger
									  printOn: stream
									  base: 16
									  length: 6
									  padded: true ] ] ]
]

{ #category : 'nodes' }
HTML5XmlCoercion >> coerceText: aString [
	"A form feed becomes a space, and what else is not a character of XML becomes U+FFFD."

	(aString allSatisfy: [ :each | HTML5Characters isXMLCode: each asInteger ]) ifTrue: [ ^ aString ].
	^ String streamContents: [ :stream |
			  aString do: [ :each |
					  stream nextPut: (each == FormFeed
							   ifTrue: [ Space ]
							   ifFalse: [
									   (HTML5Characters isXMLCode: each asInteger)
										   ifTrue: [ each ]
										   ifFalse: [ ReplacementCharacter ] ]) ] ]
]

{ #category : 'testing' }
HTML5XmlCoercion >> isName: aString [

	aString withIndexDo: [ :each :index | (self allows: each at: index) ifFalse: [ ^ false ] ].
	^ true
]
