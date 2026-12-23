"
I fill the selectedcontent elements of a page while it is parsed (4.10.17 The selectedcontent element). The tree builder tells me each option and each selectedcontent that it opens, and the end of the page.

I do nothing for a page without a selectedcontent, and nearly no page has one.

```smalltalk
(HTML5Parser parse: '<select><button><selectedcontent></selectedcontent></button><option>One<option selected>Two</select>') body html. """"'<body><select><button><selectedcontent>Two</selectedcontent></button><option>One</option><option selected="""""""">Two</option></select></body>'""""
```
"
Class {
	#name : 'HTML5SelectedContentUpdater',
	#superclass : 'Object',
	#instVars : [
		'stack',
		'selects'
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

	selects ifNotNil: [ selects valuesDo: [ :each | each finish ] ]
]

{ #category : 'private' }
HTML5SelectedContentUpdater >> is: anEntry below: anInteger [

	^ anEntry isNotNil and: [ anEntry depth > anInteger ]
]

{ #category : 'testing' }
HTML5SelectedContentUpdater >> isConnected [
	"Answer whether the parser is outside the content of a template. A shadow root and a patch are in the document."

	^ (stack lastNamed: #template) ifNil: [ true ] ifNotNil: [ :entry | entry container ~~ entry element content ]
]

{ #category : 'updating' }
HTML5SelectedContentUpdater >> openContent: anEntry [
	"The entry of a selectedcontent, now the last of the stack. One that is in an option, in another selectedcontent or in two selects stays as it is."

	| entry base |
	entry := stack lastNamed: #select.
	base := self depthOfTemplate.
	(self is: entry below: base) ifFalse: [ ^ self ].
	((self is: entry olderNamesake below: base) or: [
		 (self is: (stack lastNamed: #option) below: base) or: [ self is: anEntry olderNamesake below: base ] ]) ifTrue: [ ^ self ].
	(entry element includesAttribute: 'multiple') ifTrue: [ ^ self ].
	selects ifNil: [ selects := IdentityDictionary new ].
	(selects at: entry element ifAbsentPut: [
			 HTML5SelectWithContent new
				 select: entry element;
				 yourself ]) openContent: anEntry isConnected: self isConnected
]

{ #category : 'updating' }
HTML5SelectedContentUpdater >> openOption: anEntry before: aNode [
	"The entry of an option, now the last of the stack. The node is the one that the option was put before, or nil."

	selects ifNil: [ ^ self ].
	(self selectOf: anEntry) ifNotNil: [ :entry |
		selects at: entry element ifPresent: [ :select | select openOption: anEntry element before: aNode ] ]
]

{ #category : 'private' }
HTML5SelectedContentUpdater >> selectOf: anEntry [
	"Get the nearest ancestor select. Answer its entry, or nil."

	| entry group |
	entry := stack lastNamed: #select.
	(self is: entry below: self depthOfTemplate) ifFalse: [ ^ nil ].
	((self is: anEntry olderNamesake below: entry depth) or: [ self is: (stack lastNamed: #datalist) below: entry depth ]) ifTrue: [
		^ nil ].
	group := stack lastNamed: #optgroup.
	^ ((self is: group below: entry depth) and: [ self is: group olderNamesake below: entry depth ]) ifFalse: [ entry ]
]

{ #category : 'initialization' }
HTML5SelectedContentUpdater >> stack: anHTML5OpenElementStack [

	stack := anHTML5OpenElementStack
]
