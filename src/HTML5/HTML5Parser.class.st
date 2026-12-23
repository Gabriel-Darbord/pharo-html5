"
I parse HTML as the HTML Standard says, so I answer the tree that a browser builds, for any page. No text is too broken for me: I never signal an error for one. What was wrong is in the `parseErrors` of the result.

```smalltalk
| document |
document := HTML5Parser parse: '<p>One<p>Two <b>three'.
(document elementsNamed: 'p') size. ""2""
document body text. ""'OneTwo three'""
```

A part of a page parses as the content of an element, its context, because what a tag means depends on what is around it:

```smalltalk
(HTML5Parser parseFragment: '<td>1' in: 'tr') firstChild name. ""#td""
(HTML5Parser parseFragment: '<td>1' in: 'div') firstChild isText. ""true""
```

Take the links of a page, and a table as an array of rows:

```smalltalk
| page rows |
page := HTML5Parser parse: '<a href=/one>1</a> <a href=/two>2</a>
	<table><tr><th>City<th>People<tr><td>Oslo<td>700000<tr><td>Bergen<td>290000</table>'.
(page elementsNamed: 'a') collect: [ :each | each attributeAt: 'href' ]. ""#('/one' '/two')""
rows := (page firstElementNamed: 'table') elementsNamed: 'tr'.
rows collect: [ :row | row childElements collect: [ :cell | cell text ] ]. ""#(#('City' 'People') #('Oslo' '700000') #('Bergen' '290000'))""
```

For other settings make an instance. A browser runs scripts, and then the inside of `noscript` is text and not elements. That is also what I do; `isScripting: false` gives what a browser without scripts shows. I never run a script myself, and I load nothing.
"
Class {
	#name : 'HTML5Parser',
	#superclass : 'Object',
	#instVars : [
		'isScripting',
		'allowsShadowRoots',
		'defaultEncoding'
	],
	#category : 'HTML5-Parsing',
	#package : 'HTML5',
	#tag : 'Parsing'
}

{ #category : 'parsing' }
HTML5Parser class >> parse: aString [
	"Answer the document."

	^ self new parse: aString
]

{ #category : 'parsing' }
HTML5Parser class >> parseBytes: aByteArray [
	"The bytes themselves say in what encoding they are."

	^ self new parseBytes: aByteArray
]

{ #category : 'parsing' }
HTML5Parser class >> parseBytes: aByteArray charset: aLabelOrNil [
	"The label is what a server said of the page: the charset in its Content-Type, or nil."

	^ self new parseBytes: aByteArray charset: aLabelOrNil
]

{ #category : 'parsing' }
HTML5Parser class >> parseFile: aFileReferenceOrPath [

	^ self new parseFile: aFileReferenceOrPath
]

{ #category : 'parsing' }
HTML5Parser class >> parseFragment: aString [
	"Answer a fragment, for a text that can go anywhere: the context is a template element."

	^ self new parseFragment: aString
]

{ #category : 'parsing' }
HTML5Parser class >> parseFragment: aString in: aNameOrElement [
	"Answer a fragment for a text that goes into an element of HTML with this name, or into this element."

	^ self new parseFragment: aString in: aNameOrElement
]

{ #category : 'parsing' }
HTML5Parser class >> parseStream: aStream [
	"The stream has characters or bytes."

	^ self new parseStream: aStream
]

{ #category : 'settings' }
HTML5Parser >> allowDeclarativeShadowRoots: aBoolean [
	"Make a shadow root of a template with the attribute shadowrootmode. A browser does so for a page that it opens. The default is not to, as for the parser that a script can use."

	allowsShadowRoots := aBoolean
]

{ #category : 'settings' }
HTML5Parser >> defaultEncoding: aLabel [
	"The encoding for bytes that nothing says the encoding of. It is windows-1252 when I am new, as in a browser for most languages."

	(HTML5Encoding named: aLabel) ifNil: [ ^ self error: 'No encoding has the label ' , aLabel ].
	defaultEncoding := aLabel
]

{ #category : 'initialization' }
HTML5Parser >> initialize [

	super initialize.
	isScripting := true.
	allowsShadowRoots := false.
	defaultEncoding := 'windows-1252'
]

{ #category : 'settings' }
HTML5Parser >> isScripting: aBoolean [
	"Parse for a browser that runs scripts, or for one that does not. Only noscript depends on it."

	isScripting := aBoolean
]

{ #category : 'private' }
HTML5Parser >> newBuilder [

	^ HTML5TreeBuilder new
		  isScripting: isScripting;
		  allowsShadowRoots: allowsShadowRoots;
		  yourself
]

{ #category : 'parsing' }
HTML5Parser >> parse: aString [

	^ self parse: aString onMeta: nil
]

{ #category : 'private' }
HTML5Parser >> parse: aSniffer in: anHTML5Encoding onMeta: aBlock [

	^ (self parse: (aSniffer textIn: anHTML5Encoding) onMeta: aBlock)
		  encoding: anHTML5Encoding name;
		  yourself
]

{ #category : 'private' }
HTML5Parser >> parse: aString onMeta: aBlock [

	| builder tokenizer |
	builder := self newBuilder.
	builder metaListener: aBlock.
	tokenizer := HTML5Tokenizer on: aString sink: builder.
	builder tokenizer: tokenizer.
	tokenizer run.
	^ builder document
		  errorLog: tokenizer errors;
		  yourself
]

{ #category : 'parsing' }
HTML5Parser >> parseBytes: aByteArray [
	"The bytes themselves say in what encoding they are."

	^ self parseBytes: aByteArray charset: nil
]

{ #category : 'parsing' }
HTML5Parser >> parseBytes: aByteArray charset: aLabelOrNil [
	"The label is what a server said of the page: the charset in its Content-Type, or nil. A byte order mark in the page wins from it. The document knows the encoding in the end."

	| sniffer isTentative |
	sniffer := HTML5EncodingSniffer on: aByteArray charset: aLabelOrNil default: defaultEncoding.
	isTentative := sniffer isCertain not.
	^ self
		  parse: sniffer
		  in: sniffer encoding
		  onMeta: [ :tag | "13.2.3.4 Changing the encoding while parsing: start again with the bytes."
				  (isTentative
					   ifTrue: [ tag declaredEncoding ]
					   ifFalse: [ nil ]) ifNotNil: [ :encoding |
						  isTentative := false.
						  encoding == sniffer encoding ifFalse: [ ^ self parse: sniffer in: encoding onMeta: nil ] ] ]
]

{ #category : 'parsing' }
HTML5Parser >> parseFile: aFileReferenceOrPath [

	^ aFileReferenceOrPath asFileReference binaryReadStreamDo: [ :stream | self parseBytes: stream upToEnd ]
]

{ #category : 'parsing' }
HTML5Parser >> parseFragment: aString [

	^ self parseFragment: aString in: 'template'
]

{ #category : 'parsing' }
HTML5Parser >> parseFragment: aString in: aNameOrElement [

	| builder tokenizer fragment element |
	element := aNameOrElement isString
		           ifTrue: [
				           HTML5Element new
					           name: (HTML5NameTable default nameFor: aNameOrElement) namespace: #html attributes: nil;
					           yourself ]
		           ifFalse: [ aNameOrElement ].
	builder := self newBuilder.
	tokenizer := HTML5Tokenizer on: aString sink: builder.
	builder tokenizer: tokenizer.
	element document ifNotNil: [ :document | builder document quirksMode: document quirksMode ].
	fragment := builder parseFragmentIn: element.
	tokenizer run.
	^ fragment
		  errorLog: tokenizer errors;
		  yourself
]

{ #category : 'parsing' }
HTML5Parser >> parseStream: aStream [
	"The stream has characters, or bytes that say themselves in what encoding they are."

	| contents |
	contents := aStream upToEnd.
	^ contents isString
		  ifTrue: [ self parse: contents ]
		  ifFalse: [ self parseBytes: contents asByteArray ]
]
