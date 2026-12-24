"
I am the stack of open elements (13.2.4.2 of the HTML Standard). My last entry is the current node.

My entries are linked, so that the parser can take one out of the middle. For each name I know the last entry with it, and each entry knows the one before that has its name.
"
Class {
	#name : 'HTML5OpenElementStack',
	#superclass : 'Object',
	#instVars : [
		'first',
		'last',
		'namesakes',
		'otherNamesakes',
		'foreignNamesakes',
		'numberOfUnclosed'
	],
	#category : 'HTML5-Tree Construction',
	#package : 'HTML5',
	#tag : 'Tree Construction'
}

{ #category : 'private' }
HTML5OpenElementStack >> chain: anEntry between: anOlderOne and: aNewerOne [
	"Put the entry among those of its name. An argument is nil when there is none above, or none below."

	anEntry
		olderNamesake: anOlderOne;
		newerNamesake: aNewerOne.
	anOlderOne ifNotNil: [ anOlderOne newerNamesake: anEntry ].
	aNewerOne ifNil: [ self lastNamesakeOf: anEntry put: anEntry ] ifNotNil: [ aNewerOne olderNamesake: anEntry ]
]

{ #category : 'private' }
HTML5OpenElementStack >> countUnclosed: anEntry by: anInteger [

	anEntry kind mayStayOpen ifFalse: [ numberOfUnclosed := numberOfUnclosed + anInteger ]
]

{ #category : 'accessing' }
HTML5OpenElementStack >> first [
	"Answer the entry of the html element, or nil before there is one."

	^ first
]

{ #category : 'finding' }
HTML5OpenElementStack >> firstSpecialBelow: anEntry [
	"Answer the topmost special entry that is lower than this one, which is not special, or nil. The entries in between are formatting elements that the caller takes out, or ordinary ones."

	| entry |
	anEntry special == last special ifTrue: [ ^ nil ].
	entry := anEntry below.
	[ entry kind isSpecial ] whileFalse: [ entry := entry below ].
	^ entry
]

{ #category : 'testing' }
HTML5OpenElementStack >> hasUnclosedElements [
	"Answer whether an element is open that is a parse error at the end of the page."

	^ numberOfUnclosed > 0
]

{ #category : 'finding' }
HTML5OpenElementStack >> inButtonScope: aString [

	| entry |
	entry := self lastNamed: aString.
	^ (entry isNotNil and: [ entry buttonScopeBoundary == last buttonScopeBoundary ])
		  ifTrue: [ entry ]
		  ifFalse: [ nil ]
]

{ #category : 'finding' }
HTML5OpenElementStack >> inListScope: aString [

	| entry |
	entry := self lastNamed: aString.
	^ (entry isNotNil and: [ entry listScopeBoundary == last listScopeBoundary ])
		  ifTrue: [ entry ]
		  ifFalse: [ nil ]
]

{ #category : 'finding' }
HTML5OpenElementStack >> inScope: aString [
	"13.2.4.2: has a particular element in scope. Answer its entry, or nil."

	| entry |
	entry := self lastNamed: aString.
	^ (entry isNotNil and: [ entry scopeBoundary == last scopeBoundary ])
		  ifTrue: [ entry ]
		  ifFalse: [ nil ]
]

{ #category : 'finding' }
HTML5OpenElementStack >> inTableScope: aString [

	| entry |
	entry := self lastNamed: aString.
	^ (entry isNotNil and: [ entry tableScopeBoundary == last tableScopeBoundary ])
		  ifTrue: [ entry ]
		  ifFalse: [ nil ]
]

{ #category : 'initialization' }
HTML5OpenElementStack >> initialize [

	super initialize.
	namesakes := Array new: HTML5ElementKind numberOfHTMLKinds.
	otherNamesakes := Dictionary new.
	foreignNamesakes := Dictionary new.
	numberOfUnclosed := 0
]

{ #category : 'finding' }
HTML5OpenElementStack >> isInScope: anEntry [

	^ anEntry isOpen and: [ anEntry scopeBoundary == last scopeBoundary ]
]

{ #category : 'accessing' }
HTML5OpenElementStack >> last [
	"Answer the entry of the current node, or nil before there is one."

	^ last
]

{ #category : 'finding' }
HTML5OpenElementStack >> lastForeignNamed: aString [
	"Answer the last entry of an element of SVG or MathML that has this name in its tag, or nil."

	^ foreignNamesakes at: aString ifAbsent: [ nil ]
]

{ #category : 'finding' }
HTML5OpenElementStack >> lastNamed: aString [
	"Answer the last entry of an element of HTML with this name, or nil."

	| kind |
	kind := HTML5ElementKind html: aString.
	^ kind number ifNil: [ otherNamesakes at: aString ifAbsent: [ nil ] ] ifNotNil: [ :number | namesakes at: number ]
]

{ #category : 'private' }
HTML5OpenElementStack >> lastNamesakeOf: anEntry [

	anEntry isHTML ifFalse: [ ^ foreignNamesakes at: anEntry chainName ifAbsent: [ nil ] ].
	^ anEntry kind number
		  ifNil: [ otherNamesakes at: anEntry chainName ifAbsent: [ nil ] ]
		  ifNotNil: [ :number | namesakes at: number ]
]

{ #category : 'private' }
HTML5OpenElementStack >> lastNamesakeOf: anEntry put: another [

	| others |
	anEntry kind number ifNotNil: [ :number | anEntry isHTML ifTrue: [ ^ namesakes at: number put: another ] ].
	others := anEntry isHTML
		          ifTrue: [ otherNamesakes ]
		          ifFalse: [ foreignNamesakes ].
	another ifNil: [ others removeKey: anEntry chainName ifAbsent: [ ] ] ifNotNil: [ others at: anEntry chainName put: another ]
]

{ #category : 'changing' }
HTML5OpenElementStack >> pop [
	"Answer the entry of the element that was the current node."

	| entry |
	entry := last.
	self remove: entry.
	^ entry
]

{ #category : 'changing' }
HTML5OpenElementStack >> popTo: anEntry [
	"Pop entries until this one has been popped."

	[ self pop == anEntry ] whileFalse
]

{ #category : 'changing' }
HTML5OpenElementStack >> push: anEntry [

	anEntry openBelow: last.
	last ifNil: [ first := anEntry ] ifNotNil: [ last below: anEntry ].
	last := anEntry.
	self chain: anEntry between: (self lastNamesakeOf: anEntry) and: nil.
	self countUnclosed: anEntry by: 1
]

{ #category : 'changing' }
HTML5OpenElementStack >> remove: anEntry [

	| above below |
	above := anEntry above.
	below := anEntry below.
	above ifNil: [ first := below ] ifNotNil: [ above below: below ].
	below ifNil: [ last := above ] ifNotNil: [ below above: above ].
	self unchain: anEntry.
	self countUnclosed: anEntry by: -1.
	anEntry close
]

{ #category : 'changing' }
HTML5OpenElementStack >> replace: anEntry with: another below: aThird [
	"Take the first entry out and put the second one just below the third one, which is lower than the first. No entry between them has the name of the first two."

	| older newer |
	older := anEntry olderNamesake.
	newer := anEntry newerNamesake.
	self remove: anEntry.
	another openBetween: aThird and: aThird below.
	aThird below ifNil: [ last := another ] ifNotNil: [ :next | next above: another ].
	aThird below: another.
	self chain: another between: older and: newer.
	self countUnclosed: another by: 1
]

{ #category : 'private' }
HTML5OpenElementStack >> unchain: anEntry [

	| older newer |
	older := anEntry olderNamesake.
	newer := anEntry newerNamesake.
	older ifNotNil: [ older newerNamesake: newer ].
	newer ifNil: [ self lastNamesakeOf: anEntry put: older ] ifNotNil: [ newer olderNamesake: older ]
]
