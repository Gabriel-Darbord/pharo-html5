"
I look for the encoding that a page names in its first bytes, by the algorithm of 13.2.3.2 to prescan a byte stream. It is simpler than the parser: it knows comments and tags, but also reads what is in a script.

```smalltalk
(HTML5EncodingPrescan on: '<title>x</title><meta charset=utf-8>' asByteArray) encoding name. ""'UTF-8'""
(HTML5EncodingPrescan on: '<!-- <meta charset=utf-8> -->' asByteArray) encoding. ""nil""
```
"
Class {
	#name : 'HTML5EncodingPrescan',
	#superclass : 'Object',
	#instVars : [
		'text',
		'lowercase',
		'position',
		'name',
		'value'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Encodings',
	#package : 'HTML5',
	#tag : 'Encodings'
}

{ #category : 'instance creation' }
HTML5EncodingPrescan class >> on: aByteArray [
	"I look at the first 1024 bytes, as the standard proposes."

	^ self new
		  text: (aByteArray first: (aByteArray size min: 1024)) asString;
		  yourself
]

{ #category : 'private' }
HTML5EncodingPrescan >> advance [

	position := position + 1
]

{ #category : 'private' }
HTML5EncodingPrescan >> current [
	"Answer nil after the last character."

	^ position > lowercase size ifFalse: [ lowercase at: position ]
]

{ #category : 'accessing' }
HTML5EncodingPrescan >> encoding [
	"Answer the encoding that the bytes name, or nil. That of an XML declaration in ASCII counts last."

	(text beginsWith: #[ 16r3C 0 16r3F 0 16r78 0 ] asString) ifTrue: [ ^ HTML5Encoding named: 'utf-16le' ].
	(text beginsWith: #[ 0 16r3C 0 16r3F 0 16r78 ] asString) ifTrue: [ ^ HTML5Encoding named: 'utf-16be' ].
	[ (position := lowercase indexOf: $< startingAt: position) = 0 ] whileFalse: [
			self readMarkup ifNotNil: [ :encoding | ^ encoding ].
			position := position + 1 ].
	^ self encodingOfXML
]

{ #category : 'reading' }
HTML5EncodingPrescan >> encodingOfMeta [
	"The text of the attribute content counts only together with http-equiv. An element that the bytes do not have to its end names nothing."

	| names encoding hasPragma needsPragma |
	names := OrderedCollection new.
	hasPragma := needsPragma := false.
	[ self readAttribute ] whileTrue: [
			(names includes: name) ifFalse: [
					names add: name.
					(name = 'http-equiv' and: [ value = 'content-type' ]) ifTrue: [ hasPragma := true ].
					(name = 'content' and: [ (names includes: 'charset') not ]) ifTrue: [
							encoding := HTML5Encoding namedInContent: value.
							needsPragma := true ].
					name = 'charset' ifTrue: [
							encoding := HTML5Encoding named: value.
							needsPragma := false ] ] ].
	(encoding isNil or: [ self current isNil or: [ needsPragma and: [ hasPragma not ] ] ]) ifTrue: [ ^ nil ].
	^ encoding declared
]

{ #category : 'reading' }
HTML5EncodingPrescan >> encodingOfXML [
	"The steps to get an XML encoding."

	| end quote start |
	(text beginsWith: '<?xml') ifFalse: [ ^ nil ].
	end := text indexOf: $>.
	start := text findString: 'encoding' startingAt: 1.
	(start = 0 or: [ start > end ]) ifTrue: [ ^ nil ].
	position := start + 'encoding' size.
	self skipControls.
	self current == $= ifFalse: [ ^ nil ].
	self advance.
	self skipControls.
	quote := self current.
	(quote == $" or: [ quote == $' ]) ifFalse: [ ^ nil ].
	self advance.
	start := position.
	end := text indexOf: quote startingAt: start.
	end = 0 ifTrue: [ ^ nil ].
	value := text copyFrom: start to: end - 1.
	(value anySatisfy: [ :each | each <= Space ]) ifTrue: [ ^ nil ].
	^ (HTML5Encoding named: value) ifNotNil: [ :encoding |
			  encoding isUTF16
				  ifTrue: [ encoding declared ]
				  ifFalse: [ encoding ] ]
]

{ #category : 'testing' }
HTML5EncodingPrescan >> isAtWhitespace [

	^ position <= lowercase size and: [ Whitespace includes: (lowercase at: position) ]
]

{ #category : 'testing' }
HTML5EncodingPrescan >> looksAt: aString [

	| end |
	end := position + aString size - 1.
	^ end <= lowercase size and: [ (lowercase copyFrom: position to: end) = aString ]
]

{ #category : 'testing' }
HTML5EncodingPrescan >> looksAtMeta [

	| next |
	(self looksAt: '<meta') ifFalse: [ ^ false ].
	next := lowercase at: position + 5 ifAbsent: [ ^ false ].
	^ next == $/ or: [ Whitespace includes: next ]
]

{ #category : 'testing' }
HTML5EncodingPrescan >> looksAtTag [

	| index |
	index := position + ((self looksAt: '</')
		          ifTrue: [ 2 ]
		          ifFalse: [ 1 ]).
	^ index <= lowercase size and: [ (lowercase at: index) between: $a and: $z ]
]

{ #category : 'reading' }
HTML5EncodingPrescan >> readAttribute [
	"The steps to get an attribute. Answer whether there is one."

	[ self isAtWhitespace or: [ self current == $/ ] ] whileTrue: [ self advance ].
	value := ''.
	(self current isNil or: [ self current == $> ]) ifTrue: [ ^ false ].
	self readName.
	self skipWhitespace.
	self current == $= ifFalse: [ ^ true ].
	self advance.
	self skipWhitespace.
	self readValue.
	^ true
]

{ #category : 'reading' }
HTML5EncodingPrescan >> readMarkup [
	"Go to the last character of what starts here. Answer the encoding when that is a meta element that names one."

	(self looksAt: '<!--') ifTrue: [
			position := position + 2.
			self skipPast: '-->'.
			^ nil ].
	self looksAtMeta ifTrue: [
			position := position + 5.
			^ self encodingOfMeta ].
	self looksAtTag ifTrue: [
			[ self current isNil or: [ self current == $> or: [ self isAtWhitespace ] ] ] whileFalse: [ self advance ].
			[ self readAttribute ] whileTrue.
			^ nil ].
	(#( '<!' '</' '<?' ) anySatisfy: [ :each | self looksAt: each ]) ifTrue: [ self skipPast: '>' ].
	^ nil
]

{ #category : 'reading' }
HTML5EncodingPrescan >> readName [
	"An equals sign can only be the first character."

	| start |
	start := position.
	self advance.
	[ self current isNil or: [ self isAtWhitespace or: [ '/>=' includes: self current ] ] ] whileFalse: [ self advance ].
	name := lowercase copyFrom: start to: position - 1
]

{ #category : 'reading' }
HTML5EncodingPrescan >> readValue [

	| quote start |
	quote := self current.
	(quote == $" or: [ quote == $' ]) ifTrue: [
			self advance.
			start := position.
			[ self current isNil or: [ self current == quote ] ] whileFalse: [ self advance ].
			value := lowercase copyFrom: start to: position - 1.
			^ self advance ].
	start := position.
	[ self current isNil or: [ self isAtWhitespace or: [ self current == $> ] ] ] whileFalse: [ self advance ].
	value := lowercase copyFrom: start to: position - 1
]

{ #category : 'private' }
HTML5EncodingPrescan >> skipControls [

	[ self current isNil or: [ self current > Space ] ] whileFalse: [ self advance ]
]

{ #category : 'private' }
HTML5EncodingPrescan >> skipPast: aString [
	"Go to the last character of the string, or to the end."

	position := lowercase findString: aString startingAt: position.
	position := position = 0
		            ifTrue: [ lowercase size ]
		            ifFalse: [ position + aString size - 1 ]
]

{ #category : 'private' }
HTML5EncodingPrescan >> skipWhitespace [

	[ self isAtWhitespace ] whileTrue: [ self advance ]
]

{ #category : 'initialization' }
HTML5EncodingPrescan >> text: aString [
	"The bytes, as characters with the same codes. The rest of the page does not count, so nor does what goes on after them."

	text := aString.
	lowercase := HTML5Characters lowercase: aString.
	position := 1
]
