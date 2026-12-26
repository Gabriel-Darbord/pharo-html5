"
I make relative addresses absolute, by the rules of RFC 3986.

```smalltalk
| base |
base := HTML5BaseAddress on: 'https://example.org/a/b.html?x=1'.
base resolve: '../c.html'. ""'https://example.org/c.html'""
base resolve: '//example.net/d'. ""'https://example.net/d'""
base resolve: '#part'. ""'#part'""
```

I work on the strings, and do not change an address that is absolute, not even its percent signs. An address of a place in the page itself, such as `#part`, stays as it is, because the text is then the page.
"
Class {
	#name : 'HTML5BaseAddress',
	#superclass : 'Object',
	#instVars : [
		'origin',
		'path',
		'query',
		'isHierarchical'
	],
	#category : 'HTML5-Markdown-Writing',
	#package : 'HTML5-Markdown',
	#tag : 'Writing'
}

{ #category : 'testing' }
HTML5BaseAddress class >> isASCIILetter: aCharacter [

	^ (aCharacter between: $a and: $z) or: [ aCharacter between: $A and: $Z ]
]

{ #category : 'instance creation' }
HTML5BaseAddress class >> on: aString [

	^ self new
		  address: aString;
		  yourself
]

{ #category : 'accessing' }
HTML5BaseAddress class >> schemeSizeOf: aString [
	"Answer the size of the scheme with its colon, or 0 for an address without one."

	(aString isEmpty or: [ (self isASCIILetter: aString first) not ]) ifTrue: [ ^ 0 ].
	aString withIndexDo: [ :each :index |
			each == $: ifTrue: [ ^ index ].
			((self isASCIILetter: each) or: [ (each between: $0 and: $9) or: [ '+-.' includes: each ] ]) ifFalse: [ ^ 0 ] ].
	^ 0
]

{ #category : 'initialization' }
HTML5BaseAddress >> address: aString [
	"The base is an absolute address. What comes after a # in it does not count."

	| address start |
	address := aString copyUpTo: $#.
	start := (self class schemeSizeOf: address) + 1.
	isHierarchical := start > 1 and: [ start <= address size and: [ (address at: start) == $/ ] ].
	isHierarchical ifFalse: [ ^ self ].
	origin := address copyFrom: 1 to: (self endOfHostIn: address from: start) - 1.
	address := address allButFirst: origin size.
	path := address copyUpTo: $?.
	query := address allButFirst: path size.
	path ifEmpty: [ path := '/' ]
]

{ #category : 'private' }
HTML5BaseAddress >> endOfHostIn: aString from: anInteger [
	"Answer the index after the host, if there is one."

	| index |
	(aString size > anInteger and: [ (aString at: anInteger + 1) == $/ ]) ifFalse: [ ^ anInteger ].
	index := anInteger + 2.
	[ index <= aString size and: [ ('/?' includes: (aString at: index)) not ] ] whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : 'testing' }
HTML5BaseAddress >> isHierarchical [
	"Answer whether other addresses can be relative to me. They cannot be so to mailto:someone."

	^ isHierarchical
]

{ #category : 'private' }
HTML5BaseAddress >> merge: aString [
	"Answer the path from the directory of mine."

	^ (path copyFrom: 1 to: (path lastIndexOf: $/)) , aString
]

{ #category : 'resolving' }
HTML5BaseAddress >> resolve: aString [

	| relative rest |
	(isHierarchical not or: [ (aString beginsWith: '#') or: [ (self class schemeSizeOf: aString) > 0 ] ]) ifTrue: [ ^ aString ].
	(aString beginsWith: '//') ifTrue: [ ^ (origin copyFrom: 1 to: (self class schemeSizeOf: origin)) , aString ].
	aString ifEmpty: [ ^ origin , path , query ].
	aString first == $? ifTrue: [ ^ origin , path , aString ].
	relative := aString copyFrom: 1 to: (self sizeOfPathIn: aString).
	rest := aString allButFirst: relative size.
	relative first == $/ ifFalse: [ relative := self merge: relative ].
	^ origin , (self withoutDots: relative) , rest
]

{ #category : 'private' }
HTML5BaseAddress >> sizeOfPathIn: aString [

	aString withIndexDo: [ :each :index | (each == $? or: [ each == $# ]) ifTrue: [ ^ index - 1 ] ].
	^ aString size
]

{ #category : 'private' }
HTML5BaseAddress >> withoutDots: aPath [
	"The name . is the directory itself, and .. the one above it."

	| names parts |
	parts := aPath allButFirst splitOn: $/.
	names := OrderedCollection new.
	parts withIndexDo: [ :each :index |
			each = '..'
				ifTrue: [ names ifNotEmpty: [ names removeLast ] ]
				ifFalse: [ each = '.' ifFalse: [ names add: each ] ].
			(index = parts size and: [ each = '.' or: [ each = '..' ] ]) ifTrue: [ names add: '' ] ].
	^ String streamContents: [ :stream |
			  names do: [ :each |
					  stream
						  nextPut: $/;
						  nextPutAll: each ] ]
]
