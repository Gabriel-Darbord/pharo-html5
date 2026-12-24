"
I am the name of an element, such as `p`, or `*` for all of them. I can have the prefix of a namespace before me: `svg|a`.

```smalltalk
| page |
page := HTML5Parser parse: '<a>1</a><svg><a></a><linearGradient/></svg>'.
(page querySelectorAll: 'a') size. ""2""
(page querySelectorAll: 'A') size. ""1""
(page querySelectorAll: 'linearGradient') size. ""1""
((HTML5Selector on: 'svg|a' namespaces: { 'svg' -> 'http://www.w3.org/2000/svg' } asDictionary) allIn: page) size. ""1""
```

Capital and small letters are the same for an element of HTML, but not for one of SVG or MathML.
"
Class {
	#name : 'HTML5TypeSelector',
	#superclass : 'HTML5SelectorPart',
	#instVars : [
		'prefix',
		'namespace',
		'name',
		'lowercaseName'
	],
	#category : 'HTML5-Selectors-Syntax',
	#package : 'HTML5-Selectors',
	#tag : 'Syntax'
}

{ #category : 'testing' }
HTML5TypeSelector >> isUniversal [

	^ name isNil and: [ prefix isNil ]
]

{ #category : 'private - matching' }
HTML5TypeSelector >> matches: anElement in: aSearch [
	"The names of HTML elements have no difference between capital and small letters."

	(namespace == #any or: [ anElement namespace == namespace ]) ifFalse: [ ^ false ].
	name ifNil: [ ^ true ].
	^ anElement isNamed: (anElement isHTML
			   ifTrue: [ lowercaseName ]
			   ifFalse: [ name ])
]

{ #category : 'initialization' }
HTML5TypeSelector >> name: aString prefix: aPrefix namespace: aSymbol [
	"The name is nil for an asterisk. The prefix is nil when it changes nothing."

	name := aString.
	lowercaseName := aString ifNotNil: [ HTML5NameTable default nameFor: (HTML5Characters lowercase: aString) ].
	prefix := aPrefix.
	namespace := aSymbol
]

{ #category : 'printing' }
HTML5TypeSelector >> printOn: aStream [

	prefix ifNotNil: [
			prefix = '*'
				ifTrue: [ aStream nextPut: $* ]
				ifFalse: [ self class printIdentifier: prefix on: aStream ].
			aStream nextPut: $| ].
	name ifNil: [ aStream nextPut: $* ] ifNotNil: [ self class printIdentifier: name on: aStream ]
]

{ #category : 'private' }
HTML5TypeSelector >> weight [

	^ name ifNil: [ 0 ] ifNotNil: [ 1 ]
]
