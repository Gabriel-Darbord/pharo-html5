"
I read the attributes in the data of a processing instruction, by the rules of the recommendation xml-stylesheet (https://www.w3.org/TR/xml-stylesheet/, part 3), which the DOM Standard refers to. They are stricter than those of a tag: when one attribute is wrong, or is there twice, there are none.

```smalltalk
(HTML5PseudoAttributeReader on: 'name=""a &amp; b"" id=''1''') attributes at: 'name'. ""'a & b'""
(HTML5PseudoAttributeReader on: 'name=a') attributes size. ""0""
```
"
Class {
	#name : 'HTML5PseudoAttributeReader',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'attributes'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Nodes',
	#package : 'HTML5',
	#tag : 'Nodes'
}

{ #category : 'instance creation' }
HTML5PseudoAttributeReader class >> on: aString [

	^ self new on: aString
]

{ #category : 'accessing' }
HTML5PseudoAttributeReader >> attributes [
	"Answer a dictionary, which is empty when the string breaks the rules."

	attributes := OrderedDictionary new.
	self skipWhitespace.
	[ stream atEnd ] whileFalse: [
		(self readAttribute and: [ self skipWhitespace or: [ stream atEnd ] ]) ifFalse: [ ^ OrderedDictionary new ] ].
	^ attributes
]

{ #category : 'testing' }
HTML5PseudoAttributeReader >> isNameCharacter: aCharacter [
	"The production NameChar of XML."

	| code |
	(self isNameStart: aCharacter) ifTrue: [ ^ true ].
	((aCharacter between: $0 and: $9) or: [ aCharacter == $- or: [ aCharacter == $. ] ]) ifTrue: [ ^ true ].
	code := aCharacter asInteger.
	^ code = 16rB7 or: [ (code between: 16r300 and: 16r36F) or: [ code between: 16r203F and: 16r2040 ] ]
]

{ #category : 'testing' }
HTML5PseudoAttributeReader >> isNameStart: aCharacter [
	"The production NameStartChar of XML."

	| code |
	(aCharacter == $: or: [ aCharacter == $_ ]) ifTrue: [ ^ true ].
	((aCharacter between: $a and: $z) or: [ aCharacter between: $A and: $Z ]) ifTrue: [ ^ true ].
	code := aCharacter asInteger.
	^ #( #( 16rC0 16rD6 ) #( 16rD8 16rF6 ) #( 16rF8 16r2FF ) #( 16r370 16r37D ) #( 16r37F 16r1FFF ) #( 16r200C 16r200D )
	     #( 16r2070 16r218F ) #( 16r2C00 16r2FEF ) #( 16r3001 16rD7FF ) #( 16rF900 16rFDCF ) #( 16rFDF0 16rFFFD )
	     #( 16r10000 16rEFFFF ) ) anySatisfy: [ :each | code between: each first and: each last ]
]

{ #category : 'testing' }
HTML5PseudoAttributeReader >> isXMLCode: code [

	^ (#( 9 10 13 ) includes: code) or: [
		  (code between: 16r20 and: 16rD7FF) or: [ (code between: 16rE000 and: 16rFFFD) or: [ code between: 16r10000 and: 16r10FFFF ] ] ]
]

{ #category : 'private' }
HTML5PseudoAttributeReader >> number: aString base: aBase [
	"Answer zero, which is no character of XML, when it is not a number."

	^ aString inject: 0 into: [ :sum :each |
			  | digit |
			  digit := each asUppercase digitValue.
			  (each asInteger < 128 and: [ digit between: 0 and: aBase - 1 ]) ifFalse: [ ^ 0 ].
			  sum * aBase + digit min: 16r110000 ]
]

{ #category : 'initialization' }
HTML5PseudoAttributeReader >> on: aString [

	stream := aString readStream
]

{ #category : 'private' }
HTML5PseudoAttributeReader >> readAttribute [
	"Answer whether there was a new and correct one."

	| name value |
	name := self readName.
	(name isEmpty or: [ attributes includesKey: name ]) ifTrue: [ ^ false ].
	self skipWhitespace.
	(stream peekFor: $=) ifFalse: [ ^ false ].
	self skipWhitespace.
	value := self readValue.
	value ifNil: [ ^ false ].
	attributes at: name put: value.
	^ true
]

{ #category : 'private' }
HTML5PseudoAttributeReader >> readName [

	^ String streamContents: [ :name |
			  (stream atEnd or: [ (self isNameStart: stream peek) not ]) ifFalse: [
				  [ stream atEnd or: [ (self isNameCharacter: stream peek) not ] ] whileFalse: [ name nextPut: stream next ] ] ]
]

{ #category : 'private' }
HTML5PseudoAttributeReader >> readReference [
	"Answer the character, or nil. XML has five names, and numbers for all the characters it allows."

	| name code |
	name := stream upTo: $;.
	(name beginsWith: '#') ifFalse: [
			^ Dictionary new
				  at: 'amp' put: $&;
				  at: 'lt' put: $<;
				  at: 'gt' put: $>;
				  at: 'quot' put: $";
				  at: 'apos' put: $';
				  at: name ifAbsent: [ nil ] ].
	code := (name beginsWith: '#x')
		        ifTrue: [ self number: (name allButFirst: 2) base: 16 ]
		        ifFalse: [ self number: name allButFirst base: 10 ].
	^ (self isXMLCode: code)
		  ifTrue: [ code asCharacter ]
		  ifFalse: [ nil ]
]

{ #category : 'private' }
HTML5PseudoAttributeReader >> readValue [
	"Answer the value between the quotes, with its references replaced, or nil when it is wrong."

	| quote character |
	quote := stream next.
	(quote == $" or: [ quote == $' ]) ifFalse: [ ^ nil ].
	^ String streamContents: [ :value |
			  [ (character := stream next) == quote ] whileFalse: [
					  (character isNil or: [ character == $< ]) ifTrue: [ ^ nil ].
					  character == $& ifTrue: [ character := self readReference ifNil: [ ^ nil ] ].
					  value nextPut: character ] ]
]

{ #category : 'private' }
HTML5PseudoAttributeReader >> skipWhitespace [
	"Answer whether there was some. A form feed is none in XML."

	| start |
	start := stream position.
	[ stream atEnd or: [ stream peek == FormFeed or: [ (Whitespace includes: stream peek) not ] ] ] whileFalse: [ stream next ].
	^ stream position > start
]
