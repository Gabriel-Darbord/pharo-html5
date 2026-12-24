"
I am one case of the tree construction tests of web-platform-tests. The file `tests/wpt/README.md` says how the files are written.
"
Class {
	#name : 'HTML5TreeCase',
	#superclass : 'Object',
	#instVars : [
		'source',
		'sections'
	],
	#category : 'HTML5-Tests-Support',
	#package : 'HTML5-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
HTML5TreeCase class >> allInFile: aFileName [
	"A case starts with a line #data, or with a line #description before it."

	| cases sections |
	cases := OrderedCollection new.
	sections := nil.
	((HTML5Repository contentsAt: 'tests/wpt/' , aFileName) splitOn: Character lf) do: [ :line |
			(line = '#description' or: [ line = '#data' and: [ sections isNil or: [ sections includesKey: '#data' ] ] ]) ifTrue: [
					sections := OrderedDictionary new.
					cases add: sections ].
			(self sectionNames includes: line)
				ifTrue: [ sections at: line put: OrderedCollection new ]
				ifFalse: [ sections ifNotNil: [ sections values last add: line ] ] ].
	^ cases withIndexCollect: [ :each :index | self new source: aFileName -> index sections: each ]
]

{ #category : 'private' }
HTML5TreeCase class >> sectionNames [

	^ #( '#description' '#data' '#errors' '#new-errors' '#document-fragment' '#script-off' '#script-on' '#document' )
]

{ #category : 'accessing' }
HTML5TreeCase >> context [
	"Answer the element that a fragment is parsed in."

	| words |
	words := (sections at: '#document-fragment') first substrings: ' '.
	^ HTML5Element new
		  name: words last namespace: (words size = 1
				   ifTrue: [ #html ]
				   ifFalse: [
						   words first = 'svg'
							   ifTrue: [ #svg ]
							   ifFalse: [ #mathml ] ])
		  attributes: nil;
		  yourself
]

{ #category : 'accessing' }
HTML5TreeCase >> expectedErrors [

	^ (sections at: '#errors') , (sections at: '#new-errors' ifAbsent: [ #(  ) ])
]

{ #category : 'accessing' }
HTML5TreeCase >> expectedTree [
	"Empty lines after the tree separate the cases."

	| lines |
	lines := (sections at: '#document') copy.
	[ lines isNotEmpty and: [ lines last isEmpty ] ] whileTrue: [ lines removeLast ].
	^ (String with: Character lf) join: lines
]

{ #category : 'accessing' }
HTML5TreeCase >> input [

	^ (String with: Character lf) join: (sections at: '#data')
]

{ #category : 'testing' }
HTML5TreeCase >> isFragment [

	^ sections includesKey: '#document-fragment'
]

{ #category : 'accessing' }
HTML5TreeCase >> numberOfExpectedErrors [

	^ (sections at: '#errors') size + (sections at: '#new-errors' ifAbsent: [ #(  ) ]) size
]

{ #category : 'running' }
HTML5TreeCase >> parseScripting: aBoolean [

	| parser |
	parser := HTML5Parser new
		          isScripting: aBoolean;
		          yourself.
	^ self isFragment
		  ifTrue: [ parser parseFragment: self input in: self context ]
		  ifFalse: [ parser parse: self input ]
]

{ #category : 'printing' }
HTML5TreeCase >> printOn: aStream [

	aStream
		print: source;
		space;
		print: self input.
	self isFragment ifTrue: [
			aStream
				nextPutAll: ' in ';
				print: self context ]
]

{ #category : 'accessing' }
HTML5TreeCase >> scriptingModes [
	"A case that names no mode is run in both."

	(sections includesKey: '#script-on') ifTrue: [ ^ #( true ) ].
	(sections includesKey: '#script-off') ifTrue: [ ^ #( false ) ].
	^ #( true false )
]

{ #category : 'accessing' }
HTML5TreeCase >> source [

	^ source
]

{ #category : 'initialization' }
HTML5TreeCase >> source: anAssociation sections: aDictionary [

	source := anAssociation.
	sections := aDictionary
]
