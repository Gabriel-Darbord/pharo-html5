"
I fill the selectedcontent elements of a page while it is parsed (4.10.17 The selectedcontent element). The tree builder tells me each option and each selectedcontent that it opens, each patch that it starts, and the end of the page.

I do nothing for a page without a selectedcontent, and nearly no page has one.

```smalltalk
(HTML5Parser parse: '<select><button><selectedcontent></selectedcontent></button><option>One<option selected>Two</select>') body html. ""'<body><select><button><selectedcontent>Two</selectedcontent></button><option>One</option><option selected="""""""">Two</option></select></body>'""
```

A patch puts its options where the page has a mark, so its select is not among the open elements. The patch knows it.
"
Class {
	#name : 'HTML5SelectedContentUpdater',
	#superclass : 'Object',
	#instVars : [
		'stack',
		'selects',
		'markers',
		'outdated'
	],
	#category : 'HTML5-Tree Construction',
	#package : 'HTML5',
	#tag : 'Tree Construction'
}

{ #category : 'private' }
HTML5SelectedContentUpdater >> depthOfTemplate [
	"What is in a template is in another tree."

	^ (stack lastNamed: #template) ifNil: [ 0 ] ifNotNil: [ :entry | entry depth ]
]

{ #category : 'updating' }
HTML5SelectedContentUpdater >> finish [

	outdated ifNotNil: [ outdated do: [ :each | each update ] ]
]

{ #category : 'private' }
HTML5SelectedContentUpdater >> is: anEntry below: anInteger [

	^ anEntry isNotNil and: [ anEntry depth > anInteger ]
]

{ #category : 'testing' }
HTML5SelectedContentUpdater >> isConnected [
	"Answer whether the parser is outside the content of a template. A shadow root is in the document."

	| entry |
	entry := stack lastNamed: #template.
	entry ifNil: [ ^ true ].
	^ entry isPatch
		  ifTrue: [ entry isConnected ]
		  ifFalse: [ entry container ~~ entry element content ]
]

{ #category : 'private' }
HTML5SelectedContentUpdater >> noteChangeOf: aSelect [

	aSelect isOutdated ifFalse: [ ^ self ].
	outdated ifNil: [ outdated := IdentitySet new ].
	outdated add: aSelect
]

{ #category : 'private' }
HTML5SelectedContentUpdater >> noteChangeOf: aSelect in: aPatch [
	"A patch can put its nodes into a selectedcontent, which then changes at once, like one that is open. The patch can be nil."

	(aSelect isOutdated and: [ aPatch isNotNil and: [ aPatch isInContent ] ]) ifTrue: [ aSelect update ].
	self noteChangeOf: aSelect
]

{ #category : 'updating' }
HTML5SelectedContentUpdater >> openContent: anEntry [
	"The entry of a selectedcontent, now the last of the stack."

	| select |
	select := (self selectOfContent: anEntry) ifNotNil: [ :element | self recordFor: element ].
	select ifNil: [ ^ self ].
	select openContent: anEntry isConnected: self isConnected.
	self noteChangeOf: select
]

{ #category : 'updating' }
HTML5SelectedContentUpdater >> openOption: anEntry [
	"The entry of an option, now the last of the stack."

	| select patch |
	selects ifNil: [ ^ self ].
	select := (self selectOf: anEntry) ifNotNil: [ :element | selects at: element ifAbsent: [ nil ] ].
	select ifNil: [ ^ self ].
	patch := self patch.
	select openOption: anEntry isInTable: (stack lastNamed: #table) isNotNil patch: patch.
	self noteChangeOf: select in: patch
]

{ #category : 'updating' }
HTML5SelectedContentUpdater >> openPatch: aPatch [
	"The entry of a template that is not yet in the stack. The options that it removes can include the selected one."

	| select |
	aPatch isConnected: self isConnected.
	select := aPatch selectOfOptions ifNotNil: [ :element | self recordFor: element ].
	(aPatch removeRange and: [ select isNotNil ]) ifFalse: [ ^ self ].
	select noteRemoval.
	self noteChangeOf: select in: aPatch
]

{ #category : 'private' }
HTML5SelectedContentUpdater >> patch [
	"Answer the patch that the parser is in, or nil."

	^ (stack lastNamed: #template) ifNotNil: [ :entry | entry isPatch ifTrue: [ entry ] ]
]

{ #category : 'private' }
HTML5SelectedContentUpdater >> recordFor: anElement [
	"Answer nil for a select with the attribute multiple: its selectedcontent elements stay as they are."

	(anElement includesAttribute: 'multiple') ifTrue: [ ^ nil ].
	selects ifNil: [ selects := IdentityDictionary new ].
	^ selects at: anElement ifAbsentPut: [
			  HTML5SelectWithContent new
				  select: anElement markers: markers;
				  yourself ]
]

{ #category : 'private' }
HTML5SelectedContentUpdater >> selectOf: anEntry [
	"Get the nearest ancestor select. Answer the element, or nil."

	| entry patch base group |
	base := self depthOfTemplate.
	entry := stack lastNamed: #select.
	(self is: entry below: base)
		ifTrue: [ base := entry depth ]
		ifFalse: [ patch := self patch ifNil: [ ^ nil ] ].
	((self is: anEntry olderNamesake below: base) or: [ self is: (stack lastNamed: #datalist) below: base ]) ifTrue: [ ^ nil ].
	group := stack lastNamed: #optgroup.
	(self is: group below: base) ifTrue: [
		((self is: group olderNamesake below: base) or: [ patch isNotNil and: [ patch hasGroup ] ]) ifTrue: [ ^ nil ] ].
	^ patch ifNil: [ entry element ] ifNotNil: [ patch selectOfOptions ]
]

{ #category : 'private' }
HTML5SelectedContentUpdater >> selectOfContent: anEntry [
	"Recalculate a selectedcontent element's disabledness: one that is in an option, in another selectedcontent or in two selects stays as it is. Answer the select, or nil."

	| entry base |
	base := self depthOfTemplate.
	((self is: (stack lastNamed: #option) below: base) or: [ self is: anEntry olderNamesake below: base ]) ifTrue: [ ^ nil ].
	entry := stack lastNamed: #select.
	(self is: entry below: base) ifFalse: [ ^ self patch ifNotNil: [ :patch | patch selectOfContent ] ].
	(self is: entry olderNamesake below: base) ifTrue: [ ^ nil ].
	^ (self patch isNotNil and: [ self patch isInSelect ]) ifFalse: [ entry element ]
]

{ #category : 'initialization' }
HTML5SelectedContentUpdater >> stack: anHTML5OpenElementStack markers: anHTML5PatchMarkers [

	stack := anHTML5OpenElementStack.
	markers := anHTML5PatchMarkers
]

{ #category : 'updating' }
HTML5SelectedContentUpdater >> update [
	"Make the copies that wait, except those of an option that is still open: they come after its end."

	| waiting |
	outdated ifNil: [ ^ self ].
	waiting := outdated.
	outdated := nil.
	waiting do: [ :each |
			each isSelectedOpen ifFalse: [ each update ].
			self noteChangeOf: each ]
]
