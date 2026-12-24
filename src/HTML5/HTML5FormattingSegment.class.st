"
I am the part of the list of active formatting elements between two markers (13.2.4.3 of the HTML Standard). The parser only works with the part after the last marker, so it has a chain of segments in place of a list with markers in it.

I find an entry by its name, and the entries that are equal to a new one, without a walk through all entries. A page can keep a great many of them open.
"
Class {
	#name : 'HTML5FormattingSegment',
	#superclass : 'Object',
	#instVars : [
		'previous',
		'last',
		'byName',
		'bySignature'
	],
	#category : 'HTML5-Tree Construction',
	#package : 'HTML5',
	#tag : 'Tree Construction'
}

{ #category : 'initialization' }
HTML5FormattingSegment >> after: aSegment [
	"The segment before the marker, or nil."

	previous := aSegment
]

{ #category : 'private' }
HTML5FormattingSegment >> entriesNamed: aString [
	"Answer the entries with this name. The last one is in the list, and others can have left it."

	| entries |
	byName ifNil: [ byName := IdentityDictionary new ].
	entries := byName at: aString ifAbsentPut: [ OrderedCollection new ].
	[ entries isEmpty or: [ entries last isActive ] ] whileFalse: [ entries removeLast ].
	^ entries
]

{ #category : 'private' }
HTML5FormattingSegment >> equalsOf: anEntry [

	bySignature ifNil: [ bySignature := Dictionary new ].
	^ bySignature at: anEntry signature ifAbsentPut: [ OrderedCollection new: 3 ]
]

{ #category : 'finding' }
HTML5FormattingSegment >> firstClosed [
	"Answer the first of the entries at the end that are not in the stack of open elements, or nil when the last one is."

	| entry |
	entry := last.
	(entry isNil or: [ entry isOpen ]) ifTrue: [ ^ nil ].
	[ entry earlier isNil or: [ entry earlier isOpen ] ] whileFalse: [ entry := entry earlier ].
	^ entry
]

{ #category : 'changing' }
HTML5FormattingSegment >> insert: anEntry after: another [
	"The entry must be the last one with its name."

	| next |
	next := another ifNotNil: [ another later ].
	anEntry
		isActive: true;
		earlier: another;
		later: next.
	another ifNotNil: [ another later: anEntry ].
	next ifNil: [ last := anEntry ] ifNotNil: [ next earlier: anEntry ].
	(self entriesNamed: anEntry tag name) addLast: anEntry
]

{ #category : 'accessing' }
HTML5FormattingSegment >> last [

	^ last
]

{ #category : 'finding' }
HTML5FormattingSegment >> lastNamed: aString [
	"Answer the last entry with this name, or nil."

	| entries |
	(byName isNil or: [ (byName includesKey: aString) not ]) ifTrue: [ ^ nil ].
	entries := self entriesNamed: aString.
	^ entries isEmpty
		  ifTrue: [ nil ]
		  ifFalse: [ entries last ]
]

{ #category : 'accessing' }
HTML5FormattingSegment >> previous [

	^ previous
]

{ #category : 'changing' }
HTML5FormattingSegment >> push: anEntry [
	"13.2.4.3: push onto the list of active formatting elements. Of four equal entries the first one goes, which is the Noah's Ark clause. Entries are compared only when enough of them have the same name."

	| namesakes equals |
	namesakes := self entriesNamed: anEntry tag name.
	namesakes size < 3 ifTrue: [ ^ self insert: anEntry after: last ].
	self sortUnsignedOf: namesakes.
	equals := self equalsOf: anEntry.
	equals removeAllSuchThat: [ :each | each isActive not ].
	equals size >= 3 ifTrue: [ self remove: equals removeFirst ].
	self insert: anEntry after: last.
	equals addLast: anEntry
]

{ #category : 'changing' }
HTML5FormattingSegment >> remove: anEntry [
	"The collections of names and signatures drop it when they see it again."

	| earlier later |
	earlier := anEntry earlier.
	later := anEntry later.
	earlier ifNotNil: [ earlier later: later ].
	later ifNil: [ last := earlier ] ifNotNil: [ later earlier: earlier ].
	anEntry
		isActive: false;
		earlier: nil;
		later: nil
]

{ #category : 'private' }
HTML5FormattingSegment >> sortUnsignedOf: aCollection [
	"Put the entries that were not compared yet among their equals. They are the last ones."

	| index |
	index := aCollection size.
	[ index > 0 and: [ (aCollection at: index) isSigned not ] ] whileTrue: [ index := index - 1 ].
	index + 1 to: aCollection size do: [ :each |
			| entry |
			entry := aCollection at: each.
			(self equalsOf: entry) addLast: entry ]
]
