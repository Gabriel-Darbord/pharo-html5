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
HTML5FormattingSegment >> equalsOf: anEntry [

	bySignature ifNil: [
			bySignature := Dictionary new.
			byName := IdentityDictionary new ].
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
	(self equalsOf: anEntry) addLast: anEntry.
	(byName at: anEntry tag name ifAbsentPut: [ OrderedCollection new ]) addLast: anEntry
]

{ #category : 'accessing' }
HTML5FormattingSegment >> last [

	^ last
]

{ #category : 'finding' }
HTML5FormattingSegment >> lastNamed: aString [
	"Answer the last entry with this name, or nil."

	| entries |
	byName ifNil: [ ^ nil ].
	entries := byName at: aString ifAbsent: [ ^ nil ].
	[ entries isEmpty or: [ entries last isActive ] ] whileFalse: [ entries removeLast ].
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
	"13.2.4.3: push onto the list of active formatting elements. Of four equal entries the first one goes, which is the Noah's Ark clause."

	| equals |
	equals := self equalsOf: anEntry.
	equals removeAllSuchThat: [ :each | each isActive not ].
	equals size >= 3 ifTrue: [ self remove: equals removeFirst ].
	self insert: anEntry after: last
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
