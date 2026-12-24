"
I am a start tag or an end tag token of the HTML Standard: a name in lowercase, attributes, and whether the tag ends with `/>`.

The tokenizer says which of the two I am by the message it sends to the tree construction. The attributes are nil when the tag has none.

The tree construction acknowledges the `/>` of the elements that can have it. That of another element is a parse error.
"
Class {
	#name : 'HTML5Tag',
	#superclass : 'Object',
	#instVars : [
		'name',
		'attributes',
		'isSelfClosing',
		'isSelfClosingAcknowledged'
	],
	#category : 'HTML5-Tokenizer',
	#package : 'HTML5',
	#tag : 'Tokenizer'
}

{ #category : 'changing' }
HTML5Tag >> acknowledgeSelfClosing [

	isSelfClosingAcknowledged := true
]

{ #category : 'accessing' }
HTML5Tag >> addAttribute: anAttribute [
	"Answer whether the name was new. The standard keeps the first of two attributes with one name."

	attributes ifNil: [ attributes := HTML5Attributes new ].
	(attributes includesName: anAttribute name) ifTrue: [ ^ false ].
	attributes add: anAttribute.
	^ true
]

{ #category : 'accessing' }
HTML5Tag >> attributeAt: aString [
	"Answer the value, or nil."

	^ attributes ifNotNil: [ (attributes named: aString) ifNotNil: [ :attribute | attribute value ] ]
]

{ #category : 'accessing' }
HTML5Tag >> attributes [

	^ attributes
]

{ #category : 'accessing' }
HTML5Tag >> attributes: anHTML5Attributes [

	attributes := anHTML5Attributes
]

{ #category : 'changing' }
HTML5Tag >> beSelfClosing [

	isSelfClosing := true
]

{ #category : 'accessing' }
HTML5Tag >> declaredEncoding [
	"13.2.6.4.4 The 'in head' insertion mode: answer the encoding that a meta element names, or nil."

	| encoding |
	encoding := (self attributeAt: 'charset') ifNotNil: [ :label | HTML5Encoding named: label ].
	(encoding isNil and: [ (HTML5Characters lowercase: ((self attributeAt: 'http-equiv') ifNil: [ '' ])) = 'content-type' ]) ifTrue: [
		encoding := (self attributeAt: 'content') ifNotNil: [ :content | HTML5Encoding namedInContent: content ] ].
	^ encoding ifNotNil: [ encoding declared ]
]

{ #category : 'testing' }
HTML5Tag >> hasUnacknowledgedSelfClosing [

	^ isSelfClosing and: [ isSelfClosingAcknowledged not ]
]

{ #category : 'testing' }
HTML5Tag >> includesAttribute: aString [

	^ attributes isNotNil and: [ attributes includesName: aString ]
]

{ #category : 'initialization' }
HTML5Tag >> initialize [

	super initialize.
	isSelfClosing := false.
	isSelfClosingAcknowledged := false
]

{ #category : 'testing' }
HTML5Tag >> isHiddenInput [
	"13.2.6.4.7: an input tag with the type hidden shows nothing."

	^ (self attributeAt: 'type') ifNil: [ false ] ifNotNil: [ :type | (HTML5Characters lowercase: type) = 'hidden' ]
]

{ #category : 'testing' }
HTML5Tag >> isSelfClosing [

	^ isSelfClosing
]

{ #category : 'accessing' }
HTML5Tag >> name [

	^ name
]

{ #category : 'accessing' }
HTML5Tag >> name: aString [

	name := aString
]

{ #category : 'printing' }
HTML5Tag >> printOn: aStream [

	aStream
		nextPut: $<;
		nextPutAll: name.
	attributes ifNotNil: [
			attributes do: [ :each |
					aStream
						space;
						print: each ] ].
	isSelfClosing ifTrue: [ aStream nextPutAll: ' /' ].
	aStream nextPut: $>
]
