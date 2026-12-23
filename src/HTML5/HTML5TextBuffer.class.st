"
I join pieces of strings. The parser makes the text nodes, the attribute values and the comments with me.

I copy a piece out of a larger string without a string in between, and a single piece needs one copy only. I take a WideString only when a character needs it: the text of a page with one Chinese title then has one byte for each character everywhere else.

```smalltalk
(HTML5TextBuffer new
	append: 'one, two' from: 1 to: 5;
	append: 'three';
	contents). ""'one, three'""
```
"
Class {
	#name : 'HTML5TextBuffer',
	#superclass : 'Object',
	#instVars : [
		'string',
		'size'
	],
	#category : 'HTML5-Tokenizer',
	#package : 'HTML5',
	#tag : 'Tokenizer'
}

{ #category : 'copying' }
HTML5TextBuffer class >> copyOf: aString from: start to: stop [
	"Answer a part of the string, in one byte for each character when that is enough."

	| copy character |
	aString isWideString ifFalse: [ ^ aString copyFrom: start to: stop ].
	copy := ByteString new: stop - start + 1.
	start to: stop do: [ :index |
			character := aString at: index.
			character asInteger > 255 ifTrue: [ ^ aString copyFrom: start to: stop ].
			copy at: index - start + 1 put: character ].
	^ copy
]

{ #category : 'accessing' }
HTML5TextBuffer >> append: aString [

	self append: aString from: 1 to: aString size
]

{ #category : 'accessing' }
HTML5TextBuffer >> append: aString from: start to: stop [
	"The first piece is kept as it is. The room grows by doubling from the second piece on, so that many pieces take a time in proportion to their characters."

	| count piece |
	count := stop - start + 1.
	count > 0 ifFalse: [ ^ self ].
	size = 0 ifTrue: [
			string := self class copyOf: aString from: start to: stop.
			size := count.
			^ self ].
	piece := self class copyOf: aString from: start to: stop.
	self makeRoomFor: count wide: piece isWideString.
	string isWideString = piece isWideString
		ifTrue: [
				string
					replaceFrom: size + 1
					to: size + count
					with: piece
					startingAt: 1 ]
		ifFalse: [ 1 to: count do: [ :index | string at: size + index put: (piece at: index) ] ].
	size := size + count
]

{ #category : 'accessing' }
HTML5TextBuffer >> appendCharacter: aCharacter [

	| isWide |
	isWide := aCharacter asInteger > 255.
	size = 0
		ifTrue: [
				string := (isWide
					           ifTrue: [ WideString ]
					           ifFalse: [ ByteString ]) new: 8 ]
		ifFalse: [ self makeRoomFor: 1 wide: isWide ].
	size := size + 1.
	string at: size put: aCharacter
]

{ #category : 'accessing' }
HTML5TextBuffer >> contents [

	size = 0 ifTrue: [ ^ '' ].
	^ size = string size
		  ifTrue: [ string ]
		  ifFalse: [ string copyFrom: 1 to: size ]
]

{ #category : 'initialization' }
HTML5TextBuffer >> initialize [

	super initialize.
	size := 0
]

{ #category : 'testing' }
HTML5TextBuffer >> isEmpty [

	^ size = 0
]

{ #category : 'testing' }
HTML5TextBuffer >> isNotEmpty [

	^ size > 0
]

{ #category : 'private' }
HTML5TextBuffer >> makeRoomFor: count wide: isWide [

	| class capacity larger |
	class := (isWide or: [ string isWideString ])
		         ifTrue: [ WideString ]
		         ifFalse: [ ByteString ].
	capacity := string size.
	(class == string class and: [ size + count <= capacity ]) ifTrue: [ ^ self ].
	size + count > capacity ifTrue: [ capacity := size + count max: capacity * 2 ].
	larger := class new: capacity.
	class == string class
		ifTrue: [
				larger
					replaceFrom: 1
					to: size
					with: string
					startingAt: 1 ]
		ifFalse: [ 1 to: size do: [ :index | larger at: index put: (string at: index) ] ].
	string := larger
]

{ #category : 'changing' }
HTML5TextBuffer >> reset [

	string := nil.
	size := 0
]

{ #category : 'accessing' }
HTML5TextBuffer >> size [

	^ size
]

{ #category : 'accessing' }
HTML5TextBuffer >> takeContents [
	"Answer the contents and start again. The answer is no longer mine to change."

	| contents |
	contents := self contents.
	self reset.
	^ contents
]
