"
I write the labels and the tables of the Encoding Standard into the class HTML5Encoding, from the files that the standard publishes. The repository keeps them in `data/encoding`, and `scripts/fetch-data.sh` downloads them.

```smalltalk
(HTML5EncodingsGenerator on: 'data/encoding' asFileReference) generate
```

A test runs me and compares the methods that I would write with those that are there.
"
Class {
	#name : 'HTML5EncodingsGenerator',
	#superclass : 'Object',
	#instVars : [
		'directory'
	],
	#category : 'HTML5-Generator',
	#package : 'HTML5-Generator'
}

{ #category : 'instance creation' }
HTML5EncodingsGenerator class >> on: aFileReference [
	"The directory with the files."

	^ self new
		  directory: aFileReference;
		  yourself
]

{ #category : 'private' }
HTML5EncodingsGenerator >> codesIn: aFileReference [
	"A line has the number of the byte, from 0 for 80, and the code of its character."

	| codes |
	codes := Array new: 128.
	aFileReference contents linesDo: [ :line |
			| parts |
			parts := line substrings.
			(parts isEmpty or: [ parts first = '#' ]) ifFalse: [
				codes at: parts first asInteger + 1 put: (Integer readFrom: (parts second allButFirst: 2) base: 16) ] ].
	^ codes
]

{ #category : 'initialization' }
HTML5EncodingsGenerator >> directory: aFileReference [

	directory := aFileReference
]

{ #category : 'private' }
HTML5EncodingsGenerator >> encodings [

	| groups |
	groups := directory / 'encodings.json' readStreamDo: [ :stream | STONJSON fromStream: stream ].
	^ groups flatCollect: [ :each | each at: 'encodings' ]
]

{ #category : 'generating' }
HTML5EncodingsGenerator >> generate [

	HTML5Encoding class
		compile: self labelsSource classified: 'data';
		compile: self tablesSource classified: 'data'.
	HTML5Encoding reset
]

{ #category : 'private' }
HTML5EncodingsGenerator >> indexFiles [

	^ (directory files select: [ :each | each basename beginsWith: 'index-' ]) sorted: [ :each | each basename ] ascending
]

{ #category : 'generating' }
HTML5EncodingsGenerator >> labelsSource [

	^ self
		  sourceOf: 'labels'
		  comment: 'Each encoding, and its labels.'
		  lines: (self encodings collect: [ :each | (each at: 'name') , '=' , (' ' join: (each at: 'labels')) ])
]

{ #category : 'private' }
HTML5EncodingsGenerator >> nameOf: aFileReference [

	^ aFileReference basenameWithoutExtension allButFirst: 'index-' size
]

{ #category : 'private' }
HTML5EncodingsGenerator >> runIn: anArray from: start [

	| index |
	(anArray at: start) ifNil: [ ^ 1 ].
	index := start + 1.
	[ index <= anArray size and: [ (anArray at: index) = ((anArray at: start) + index - start) ] ] whileTrue: [ index := index + 1 ].
	^ index - start
]

{ #category : 'private' }
HTML5EncodingsGenerator >> sourceOf: aSelector comment: aString lines: aCollection [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: aSelector;
				  cr;
				  tab;
				  nextPut: $";
				  nextPutAll: aString;
				  nextPutAll: ' HTML5EncodingsGenerator writes me."';
				  cr;
				  cr;
				  tab;
				  nextPutAll: '^ '''.
			  aCollection do: [ :line | stream nextPutAll: line ] separatedBy: [ stream cr ].
			  stream nextPut: $' ]
]

{ #category : 'private' }
HTML5EncodingsGenerator >> tableIn: aFileReference [

	| codes start |
	codes := self codesIn: aFileReference.
	start := 1.
	^ String streamContents: [ :stream |
			  [ start > 128 ] whileFalse: [
					  | count |
					  count := self runIn: codes from: start.
					  start > 1 ifTrue: [ stream space ].
					  (codes at: start) ifNil: [ stream nextPut: $- ] ifNotNil: [ :code | code printOn: stream base: 16 ].
					  count > 1 ifTrue: [
							  stream nextPut: $*.
							  count printOn: stream base: 16 ].
					  start := start + count ] ]
]

{ #category : 'generating' }
HTML5EncodingsGenerator >> tablesSource [

	^ self
		  sourceOf: 'tables'
		  comment:
		  'Each encoding with one byte for a character, and the codes of the bytes from 80 to FF. All numbers are hexadecimal. The part A0*60 is A0 and the numbers after it, 60 in all, and a - is a byte without a character.'
		  lines: (self indexFiles collect: [ :each | (self nameOf: each) , '=' , (self tableIn: each) ])
]
