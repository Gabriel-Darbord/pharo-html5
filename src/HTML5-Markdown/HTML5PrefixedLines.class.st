"
I write lines that all start with the same characters, as in a quote or in an item of a list. The first line of an item starts with its bullet, and the others with as many spaces.

```smalltalk
| text lines |
text := String streamContents: [ :stream |
	lines := HTML5PrefixedLines on: stream.
	lines indent: '> ' then: '> ' while: [
		lines indent: '- ' then: '  ' while: [
			lines line: 'one'; line: ''; line: 'two' ] ] ].
text lines. ""#('> - one' '>' '>   two')""
```

I keep one string for all open prefixes, and not one for each, so deep lists take no more memory than their text.
"
Class {
	#name : 'HTML5PrefixedLines',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'prefix',
		'prefixSize',
		'opened',
		'openedAt'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Markdown-Blocks',
	#package : 'HTML5-Markdown',
	#tag : 'Blocks'
}

{ #category : 'instance creation' }
HTML5PrefixedLines class >> on: aStream [

	^ self new
		  stream: aStream;
		  yourself
]

{ #category : 'private' }
HTML5PrefixedLines >> appendToPrefix: aString [

	| size |
	size := prefixSize + aString size.
	size > prefix size ifTrue: [ prefix := prefix , (String new: (prefix size max: size)) ].
	prefix
		replaceFrom: prefixSize + 1
		to: size
		with: aString
		startingAt: 1.
	prefixSize := size
]

{ #category : 'indenting' }
HTML5PrefixedLines >> indent: aString then: anotherString [
	"The next line starts with the first string, after what it starts with already, and those after it with the second one. Answer what outdentTo: needs to end this."

	| size |
	size := prefixSize.
	(opened isNil and: [ aString ~= anotherString ]) ifTrue: [
			openedAt := prefixSize.
			opened := WriteStream on: String new ].
	opened ifNotNil: [ opened nextPutAll: aString ].
	self appendToPrefix: anotherString.
	^ size
]

{ #category : 'indenting' }
HTML5PrefixedLines >> indent: aString then: anotherString while: aBlock [

	| size |
	size := self indent: aString then: anotherString.
	aBlock value.
	self outdentTo: size
]

{ #category : 'initialization' }
HTML5PrefixedLines >> initialize [

	super initialize.
	prefix := String new: 32.
	prefixSize := 0
]

{ #category : 'testing' }
HTML5PrefixedLines >> isInOpenedLine [
	"Answer whether the next line starts with a string that only this line has, such as a bullet."

	^ opened isNotNil
]

{ #category : 'writing' }
HTML5PrefixedLines >> line: aString [

	self writePrefix: aString isEmpty.
	stream
		nextPutAll: aString;
		nextPut: LineFeed
]

{ #category : 'writing' }
HTML5PrefixedLines >> lines: aString [

	(aString includes: LineFeed)
		ifTrue: [ (aString splitOn: LineFeed) do: [ :each | self line: each ] ]
		ifFalse: [ self line: aString ]
]

{ #category : 'accessing' }
HTML5PrefixedLines >> openedText [
	"Answer what only the next line starts with."

	^ opened ifNil: [ '' ] ifNotNil: [ opened contents ]
]

{ #category : 'indenting' }
HTML5PrefixedLines >> outdentTo: anInteger [

	prefixSize := anInteger
]

{ #category : 'accessing' }
HTML5PrefixedLines >> prefixSize [
	"Answer how many characters are before the text of a line."

	^ prefixSize
]

{ #category : 'indenting' }
HTML5PrefixedLines >> replaceLastOpened: aString [
	"Change the end of what only the next line starts with. It keeps its size."

	opened
		position: opened position - aString size;
		nextPutAll: aString
]

{ #category : 'initialization' }
HTML5PrefixedLines >> stream: aStream [

	stream := aStream
]

{ #category : 'private' }
HTML5PrefixedLines >> write: aString size: anInteger trimmed: aBoolean [
	"Answer whether something was written."

	| size |
	size := anInteger.
	aBoolean ifTrue: [ [ size > 0 and: [ (aString at: size) == Space ] ] whileTrue: [ size := size - 1 ] ].
	stream next: size putAll: aString startingAt: 1.
	^ size > 0
]

{ #category : 'private' }
HTML5PrefixedLines >> writePrefix: isEmptyLine [
	"No line ends with spaces of its prefix."

	opened ifNil: [ ^ self write: prefix size: prefixSize trimmed: isEmptyLine ].
	self write: prefix size: openedAt trimmed: false.
	self write: opened contents size: opened position trimmed: isEmptyLine.
	opened := nil
]
