"
I am an attribute of an element: a name and a value, both strings.

Inside SVG and MathML some attributes are in a namespace. Their `namespace` is then `#xlink`, `#xml` or `#xmlns`, and it is nil otherwise. The name keeps its prefix, so `name` finds and writes both kinds in the same way; `localName` is the name without it.

```smalltalk
| image |
image := (HTML5Parser parse: '<svg><a xlink:href=#b></a></svg>') firstElementNamed: 'a'.
image attributes asArray first name. ""'xlink:href'""
image attributes asArray first localName. ""'href'""
image attributes asArray first namespace. ""#xlink""
```
"
Class {
	#name : 'HTML5Attribute',
	#superclass : 'Object',
	#instVars : [
		'name',
		'value',
		'namespace'
	],
	#category : 'HTML5-Nodes',
	#package : 'HTML5',
	#tag : 'Nodes'
}

{ #category : 'copying' }
HTML5Attribute >> copyNamed: aString value: aValue [
	"Answer an attribute in my namespace."

	^ self class new
		  name: aString value: aValue namespace: namespace;
		  yourself
]

{ #category : 'accessing' }
HTML5Attribute >> localName [
	"The name xmlns is in the namespace XMLNS and has no prefix."

	^ (namespace isNil or: [ (name includes: $:) not ])
		  ifTrue: [ name ]
		  ifFalse: [ name copyAfter: $: ]
]

{ #category : 'accessing' }
HTML5Attribute >> name [

	^ name
]

{ #category : 'initialization' }
HTML5Attribute >> name: aString value: aValue [

	name := aString.
	value := aValue
]

{ #category : 'initialization' }
HTML5Attribute >> name: aString value: aValue namespace: aSymbol [

	self name: aString value: aValue.
	namespace := aSymbol
]

{ #category : 'accessing' }
HTML5Attribute >> namespace [

	^ namespace
]

{ #category : 'printing' }
HTML5Attribute >> printOn: aStream [

	aStream nextPutAll: name.
	value isEmpty ifTrue: [ ^ self ].
	aStream
		nextPutAll: '="';
		nextPutAll: value;
		nextPut: $"
]

{ #category : 'accessing' }
HTML5Attribute >> value [

	^ value
]

{ #category : 'initialization' }
HTML5Attribute >> value: aString [
	"The tokenizer knows the name before the value."

	value := aString
]
