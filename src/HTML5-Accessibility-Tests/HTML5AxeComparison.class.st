"
I compare the answers of this library with those of axe-core, the checker that most people use. The program `scripts/accessibility/axe.mjs` writes the answers of axe-core to a file.

I look at each element of each page. There is a difference when

- one of the two finds a fault in the element, and the other finds none with a rule about the same;
- both give the element to a screen reader, and they give it another role or another name;
- only one of the two gives the element to a screen reader.

I compare the faults only for the rules that both have. axe-core says itself which rules of the W3C its rules are about.

```st
comparison := HTML5AxeComparison new readFile: 'axe.json' asFileReference folder: nil.
comparison compare size.
comparison unexplained isEmpty.
```

An HTML5AxeDifference says what I found, and an HTML5AxeExplanation says why.
"
Class {
	#name : 'HTML5AxeComparison',
	#superclass : 'Object',
	#instVars : [
		'data',
		'cases',
		'folder',
		'rules',
		'differences',
		'treeMaker'
	],
	#category : 'HTML5-Accessibility-Tests-Suites',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Suites'
}

{ #category : 'private' }
HTML5AxeComparison >> add: aSymbol to: anElement in: anAnswer ours: anObject theirs: anotherObject [

	^ differences add: (HTML5AxeDifference new
			   page: (anAnswer at: 'key')
			   element: anElement
			   kind: aSymbol
			   ours: anObject
			   theirs: anotherObject)
]

{ #category : 'running' }
HTML5AxeComparison >> compare [
	"Answer the differences. I leave out a page in an encoding that this library does not have."

	differences := OrderedCollection new.
	(data at: 'pages') do: [ :each |
			[ self compare: each ]
				on: HTML5UnsupportedEncoding
				do: [ :signal | signal return ] ].
	^ differences
]

{ #category : 'private' }
HTML5AxeComparison >> compare: anAnswer [
	"Neither of the two has the other sheets of the page. axe-core says nothing of it, so I ignore them too."

	| page tree elements |
	page := self pageAt: (anAnswer at: 'key').
	tree := treeMaker value: page.
	tree styles ignoreUnreadSheets.
	elements := self elementsOf: page.
	page isElement ifTrue: [ elements addFirst: page ].
	(elements collect: [ :each | each name ] as: Array) = (anAnswer at: 'tags') ifFalse: [
		self error: ('The trees of {1} differ' format: { (anAnswer at: 'key') }) ].
	elements
		with: (anAnswer at: 'said')
		do: [ :each :said | said ifNotNil: [ self compare: (tree at: each) with: said in: anAnswer ] ].
	self compareFaultsOf: tree elements: elements in: anAnswer
]

{ #category : 'private' }
HTML5AxeComparison >> compare: anElement with: anArray in: anAnswer [
	"The array has the role, the name, and 1 when a screen reader gets the element."

	| isSeen role name |
	isSeen := anArray last = 1.
	anElement isHidden = isSeen ifTrue: [
			^ self
				  add: #hidden
				  to: anElement
				  in: anAnswer
				  ours: isSeen
				  theirs: isSeen not ].
	isSeen ifFalse: [ ^ self ].
	role := anArray first.
	(anElement role ifNil: [ '' ]) = role ifFalse: [
			self
				add: #role
				to: anElement
				in: anAnswer
				ours: anElement role
				theirs: role ].
	name := ' ' join: (anArray second substrings: HTML5AccessibleName spaces).
	anElement name = name ifFalse: [
			self
				add: #name
				to: anElement
				in: anAnswer
				ours: anElement name
				theirs: name ]
]

{ #category : 'private' }
HTML5AxeComparison >> compareFaults: ourFaults doubts: ourDoubts with: theirFaults doubts: theirDoubts of: anElement in: anAnswer [

	| ours theirs |
	ours := ourFaults reject: [ :id | theirFaults anySatisfy: [ :name | self does: name speakOf: { id } ] ].
	theirs := theirFaults reject: [ :name | self does: name speakOf: ourFaults ].
	(ours isEmpty and: [ theirs isEmpty ]) ifTrue: [ ^ self ].
	(self
		 add: #fault
		 to: anElement
		 in: anAnswer
		 ours: ours asArray sort
		 theirs: theirs asArray sort) isDoubt: ((theirDoubts anySatisfy: [ :name | self does: name speakOf: ours ]) or: [
			 theirs anySatisfy: [ :name | self does: name speakOf: ourDoubts ] ])
]

{ #category : 'private' }
HTML5AxeComparison >> compareFaultsOf: aTree elements: elements in: anAnswer [

	| results |
	results := OrderedCollection new.
	HTML5AccessibilityRule allRules do: [ :rule |
		(rules values anySatisfy: [ :each | each includes: rule id ]) ifTrue: [ results addAll: (rule checkTree: aTree) ] ].
	results := results groupedBy: [ :each | each element ].
	elements withIndexDo: [ :each :index |
			| mine |
			mine := results at: each ifAbsent: [ #(  ) ].
			self
				compareFaults: (self idsOf: (mine select: [ :one | one isFailed ]))
				doubts: (self idsOf: (mine select: [ :one | one isCannotTell ]))
				with: (self rulesIn: anAnswer that: 'fault' at: index)
				doubts: (self rulesIn: anAnswer that: 'unsure' at: index)
				of: (aTree at: each)
				in: anAnswer ]
]

{ #category : 'private' }
HTML5AxeComparison >> does: aRuleName speakOf: someIds [
	"Answer whether the rule of axe-core is about one of these rules of the W3C."

	^ (rules at: aRuleName) anySatisfy: [ :each | someIds includes: each ]
]

{ #category : 'private' }
HTML5AxeComparison >> elementsOf: aNode [
	"Answer them in the order of axe.mjs: those of a shadow tree come right after their host."

	| all |
	all := OrderedCollection new.
	aNode childElements do: [ :each |
			all add: each.
			each shadowRoot ifNotNil: [ :shadow | all addAll: (self elementsOf: shadow) ].
			all addAll: (self elementsOf: each) ].
	^ all
]

{ #category : 'private' }
HTML5AxeComparison >> idsOf: someResults [

	^ someResults collect: [ :each | each rule id ] as: Set
]

{ #category : 'initialization' }
HTML5AxeComparison >> initialize [

	super initialize.
	cases := HTML5AccessibilityCases new.
	treeMaker := [ :page | HTML5AccessibilityTree on: page ]
]

{ #category : 'private' }
HTML5AxeComparison >> pageAt: aKey [
	"jsdom reads a real page as a browser does that runs no scripts. The cases have no page where that matters."

	| file charset |
	folder ifNil: [ ^ cases pageOf: (cases cases detect: [ :each | aKey endsWith: (each at: 'id') ]) ].
	file := folder / aKey.
	charset := file withExtension: 'charset'.
	^ HTML5Parser new
		  isScripting: false;
		  allowDeclarativeShadowRoots: true;
		  parseBytes: file binaryReadStream upToEnd charset: (charset exists ifTrue: [ charset contents ])
]

{ #category : 'initialization' }
HTML5AxeComparison >> readFile: aFileReference folder: aFolderOrNil [
	"The folder has the pages, when the answers are about real pages."

	data := STONJSON fromString: aFileReference contents.
	folder := aFolderOrNil.
	rules := Dictionary new.
	(data at: 'rules') keysAndValuesDo: [ :id :names |
			(HTML5AccessibilityRule ruleWithId: id) ifNotNil: [
				names do: [ :each | (rules at: each ifAbsentPut: [ OrderedCollection new ]) add: id ] ] ]
]

{ #category : 'private' }
HTML5AxeComparison >> rulesIn: anAnswer that: aWord at: aNumber [
	"Answer the names of the rules of axe-core that say it about the element with the number. The word is fault or unsure."

	| found |
	found := OrderedCollection new.
	(anAnswer at: 'answers') keysAndValuesDo: [ :name :said |
		((rules includesKey: name) and: [ (said at: aWord ifAbsent: [ #(  ) ]) includes: aNumber ]) ifTrue: [ found add: name ] ].
	^ found
]

{ #category : 'initialization' }
HTML5AxeComparison >> treeMaker: aBlock [
	"The block takes a page and answers its tree. A test gives me a tree with a fault."

	treeMaker := aBlock
]

{ #category : 'running' }
HTML5AxeComparison >> unexplained [
	"Answer the differences that no HTML5AxeExplanation explains."

	| all |
	all := HTML5AxeExplanation all.
	^ self compare reject: [ :each | all anySatisfy: [ :one | one explains: each ] ]
]
