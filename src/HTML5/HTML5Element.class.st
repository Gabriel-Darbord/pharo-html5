"
I am an element: a name, attributes and children.

```smalltalk
| link |
link := (HTML5Parser parse: '<A HREF=""/map?a=1&amp;b=2"" class=""big red"">The <i>map</i></A>') firstElementNamed: 'a'.
link name. ""#a""
link attributeAt: 'href'. ""'/map?a=1&b=2'""
link attributeAt: 'title'. ""nil""
link classes. ""#('big' 'red')""
link text. ""'The map'""
link attributeAt: 'title' put: 'A map'.
link html. ""'<a href=""""/map?a=1&amp;b=2"""" class=""""big red"""" title=""""A map"""">The <i>map</i></a>'""
```

My namespace is `#html`, `#svg` or `#mathml`. The names of HTML elements are in lowercase, however the page writes them; some of SVG have capitals, such as `linearGradient`.
"
Class {
	#name : 'HTML5Element',
	#superclass : 'HTML5ParentNode',
	#instVars : [
		'name',
		'namespace',
		'attributes',
		'shadowRoot'
	],
	#category : 'HTML5-Nodes',
	#package : 'HTML5',
	#tag : 'Nodes'
}

{ #category : 'instance creation' }
HTML5Element class >> named: aString [
	"Answer a new element of HTML, with no attributes and in no tree."

	| name |
	name := HTML5NameTable default nameFor: (HTML5Characters lowercase: aString).
	^ (name == #template
		   ifTrue: [ HTML5TemplateElement ]
		   ifFalse: [ HTML5Element ]) new
		  name: name namespace: #html attributes: nil;
		  yourself
]

{ #category : 'attributes' }
HTML5Element >> attributeAt: aString [
	"Answer the value of the attribute, or nil when I do not have it."

	^ attributes ifNotNil: [ (attributes named: aString) ifNotNil: [ :attribute | attribute value ] ]
]

{ #category : 'attributes' }
HTML5Element >> attributeAt: aString ifAbsent: aBlock [

	^ (self attributeAt: aString) ifNil: aBlock
]

{ #category : 'attributes' }
HTML5Element >> attributeAt: aString put: aValue [
	"Change the attribute, or add it. Answer the value."

	| old |
	old := self attributes named: aString.
	attributes put: (HTML5Attribute new
			 name: (old ifNil: [ aString ] ifNotNil: [ old name ]) value: aValue namespace: (old ifNotNil: [ old namespace ]);
			 yourself).
	^ aValue
]

{ #category : 'attributes' }
HTML5Element >> attributes [
	"Answer my attributes, in the order of the page."

	^ attributes ifNil: [ attributes := HTML5Attributes new ]
]

{ #category : 'private - writing' }
HTML5Element >> attributesDo: aBlock [

	attributes ifNotNil: [ attributes do: aBlock ]
]

{ #category : 'attributes' }
HTML5Element >> classes [
	"Answer the words of my class attribute."

	^ (self attributeAt: 'class') ifNil: [ #(  ) ] ifNotNil: [ :value | (value substrings: HTML5Characters whitespace) asArray ]
]

{ #category : 'private - converting' }
HTML5Element >> coerceWith: aCoercion [

	aCoercion coerceElement: self
]

{ #category : 'private - writing' }
HTML5Element >> contentNode [
	"Answer the node that has as children what the page has between my tags."

	^ self
]

{ #category : 'private - copying' }
HTML5Element >> copyPartsTo: aNode waiting: anOrderedCollection [

	super copyPartsTo: aNode waiting: anOrderedCollection.
	(shadowRoot isNotNil and: [ shadowRoot isClonable ]) ifFalse: [ ^ self ].
	aNode shadowRoot: (shadowRoot copyFor: aNode).
	anOrderedCollection addLast: shadowRoot -> aNode shadowRoot
]

{ #category : 'testing' }
HTML5Element >> hasClass: aString [
	"Answer whether this is one of the words of my class attribute."

	| value |
	value := self attributeAt: 'class'.
	^ value isNotNil and: [ (value includesSubstring: aString) and: [ self classes includes: aString ] ]
]

{ #category : 'attributes' }
HTML5Element >> id [

	^ self attributeAt: 'id'
]

{ #category : 'attributes' }
HTML5Element >> includesAttribute: aString [

	^ attributes isNotNil and: [ attributes includesName: aString ]
]

{ #category : 'enumerating' }
HTML5Element >> innerTreesDo: aBlock [

	shadowRoot ifNotNil: aBlock
]

{ #category : 'testing' }
HTML5Element >> isElement [

	^ true
]

{ #category : 'testing' }
HTML5Element >> isHTML [

	^ namespace == #html
]

{ #category : 'testing' }
HTML5Element >> isHTMLNamed: aString [

	^ namespace == #html and: [ self isNamed: aString ]
]

{ #category : 'testing' }
HTML5Element >> isMathML [

	^ namespace == #mathml
]

{ #category : 'testing' }
HTML5Element >> isNamed: aString [
	"Answer whether this is my name, whatever my namespace."

	^ name == aString or: [ name = aString ]
]

{ #category : 'testing' }
HTML5Element >> isSVG [

	^ namespace == #svg
]

{ #category : 'testing' }
HTML5Element >> isTemplate [

	^ false
]

{ #category : 'accessing' }
HTML5Element >> name [

	^ name
]

{ #category : 'initialization' }
HTML5Element >> name: aString namespace: aSymbol attributes: anHTML5Attributes [
	"The attributes are nil when there are none."

	name := aString.
	namespace := aSymbol.
	attributes := anHTML5Attributes
]

{ #category : 'accessing' }
HTML5Element >> namespace [
	"Answer #html, #svg or #mathml."

	^ namespace
]

{ #category : 'accessing' }
HTML5Element >> namespaceAddress [
	"Answer the address that names my namespace in the DOM and in XML."

	namespace == #svg ifTrue: [ ^ 'http://www.w3.org/2000/svg' ].
	namespace == #mathml ifTrue: [ ^ 'http://www.w3.org/1998/Math/MathML' ].
	^ 'http://www.w3.org/1999/xhtml'
]

{ #category : 'copying' }
HTML5Element >> postCopy [

	super postCopy.
	attributes := attributes copy.
	shadowRoot := nil
]

{ #category : 'printing' }
HTML5Element >> printOn: aStream [
	"My start tag."

	aStream
		nextPut: $<;
		nextPutAll: name.
	attributes ifNotNil: [
			attributes do: [ :each |
					aStream
						space;
						print: each ] ].
	aStream nextPut: $>
]

{ #category : 'attributes' }
HTML5Element >> removeAttribute: aString [
	"Answer the value the attribute had, or nil when I did not have it."

	^ attributes ifNotNil: [ (attributes removeNamed: aString) ifNotNil: [ :old | old value ] ]
]

{ #category : 'accessing' }
HTML5Element >> shadowRoot [
	"Answer the shadow tree that the page declares for me, or nil."

	^ shadowRoot
]

{ #category : 'private' }
HTML5Element >> shadowRoot: aShadowRoot [

	shadowRoot := aShadowRoot
]

{ #category : 'private - writing' }
HTML5Element >> writeContentWith: aWriter [

	aWriter writeContentOfElement: self
]

{ #category : 'private - writing' }
HTML5Element >> writeWith: aWriter [

	aWriter writeElement: self
]
