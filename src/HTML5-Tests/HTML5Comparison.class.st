"
I parse every page of a folder and write beside it what the parser made of it, so that `scripts/compare/compare.mjs` can compare it with parse5. The page docs/testing.md says how to use both.

	HTML5Comparison new
		folder: 'scripts/compare/cache/pages';
		run

For the page `a.html`, I write its tree in `a.tree`, its HTML in `a.out` and the name of its encoding in `a.encoding`. If it cannot be decoded, I write the reason in `a.error` instead. What the server said of the page is in `a.charset`, if it said something.

parse5 8.1.1 makes comments of processing instructions, so I do the same before I write.
"
Class {
	#name : 'HTML5Comparison',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'charset'
	],
	#category : 'HTML5-Tests-Support',
	#package : 'HTML5-Tests',
	#tag : 'Support'
}

{ #category : 'accessing' }
HTML5Comparison >> charset: aLabel [
	"For the pages that have no file with what the server said."

	charset := aLabel
]

{ #category : 'private' }
HTML5Comparison >> charsetOf: aFile [

	| file |
	file := aFile withExtension: 'charset'.
	^ file exists
		  ifTrue: [ file contents trimBoth ]
		  ifFalse: [ charset ]
]

{ #category : 'accessing' }
HTML5Comparison >> folder: aFileOrPath [

	folder := aFileOrPath asFileReference
]

{ #category : 'private' }
HTML5Comparison >> hideInstructionsIn: aNode [
	"Of an instruction, and of a comment that looks like one, only the question mark stays."

	| nodes |
	nodes := OrderedCollection new.
	aNode descendantsDo: [ :each |
			(each isProcessingInstruction or: [ each isComment and: [ each data beginsWith: '?' ] ]) ifTrue: [ nodes add: each ].
			each innerTreesDo: [ :tree | self hideInstructionsIn: tree ] ].
	nodes do: [ :each |
			each parent insert: (HTML5Comment with: '?') before: each.
			each remove ]
]

{ #category : 'running' }
HTML5Comparison >> run [
	"Answer the number of pages."

	| pages |
	pages := folder files select: [ :each | each extension = 'html' ].
	pages do: [ :each | self runOn: each ].
	^ pages size
]

{ #category : 'private' }
HTML5Comparison >> runOn: aFile [

	| document |
	#( 'tree' 'out' 'encoding' 'error' ) do: [ :each | (aFile withExtension: each) ensureDelete ].
	document := [ HTML5Parser parseBytes: (aFile binaryReadStreamDo: [ :stream | stream upToEnd ]) charset: (self charsetOf: aFile) ]
		            on: HTML5UnsupportedEncoding
		            do: [ :error | ^ self write: error messageText to: (aFile withExtension: 'error') ].
	self hideInstructionsIn: document.
	self write: (HTML5TreeDump of: document) to: (aFile withExtension: 'tree').
	self write: document html to: (aFile withExtension: 'out').
	self write: document encoding to: (aFile withExtension: 'encoding')
]

{ #category : 'private' }
HTML5Comparison >> write: aString to: aFile [

	aFile binaryWriteStreamDo: [ :stream | stream nextPutAll: aString utf8Encoded ]
]
