"
I am one thing of a page that its text or its Markdown does not say: an element, or an attribute of an element. A writer collects its losses.

```smalltalk
| writer |
writer := HTML5MarkdownWriter new keepNoHTML; yourself.
writer textOf: (HTML5Parser parse: '<p>H<sub>2</sub>O'). ""'H2O'""
writer losses. ""an OrderedCollection(<sub>)""
```
"
Class {
	#name : 'HTML5OutlineLoss',
	#superclass : 'Object',
	#instVars : [
		'element',
		'attribute'
	],
	#category : 'HTML5-Markdown-Writing',
	#package : 'HTML5-Markdown',
	#tag : 'Writing'
}

{ #category : 'instance creation' }
HTML5OutlineLoss class >> element: anElement attribute: aStringOrNil [

	^ self new
		  element: anElement attribute: aStringOrNil;
		  yourself
]

{ #category : 'accessing' }
HTML5OutlineLoss >> attribute [
	"Answer the name of the attribute, or nil when I am about the element as a whole."

	^ attribute
]

{ #category : 'accessing' }
HTML5OutlineLoss >> element [

	^ element
]

{ #category : 'initialization' }
HTML5OutlineLoss >> element: anElement attribute: aStringOrNil [

	element := anElement.
	attribute := aStringOrNil
]

{ #category : 'testing' }
HTML5OutlineLoss >> isAttribute [

	^ attribute isNotNil
]

{ #category : 'printing' }
HTML5OutlineLoss >> printOn: aStream [

	element isElement ifFalse: [ ^ element printOn: aStream ].
	aStream
		nextPut: $<;
		nextPutAll: element name.
	attribute ifNotNil: [ :name |
			aStream
				space;
				nextPutAll: name;
				nextPut: $=;
				print: (element attributeAt: name) ].
	aStream nextPut: $>
]
