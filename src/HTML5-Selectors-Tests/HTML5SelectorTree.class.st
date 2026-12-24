"
I build a tree from its description in a file of `HTML5SelectorCases`. The parser cannot do that, because a script can make a tree that no page has in its source.

An element is an array: its name, the short name of its namespace, its attributes, its children and, for a template, its content.

```smalltalk
| root |
root := (HTML5SelectorTree on: (STONJSON fromString: '{""kind"":""fragment"",""nodes"":[[""p"",""html"",[[""id"",""a""]],[""Hi""]]]}')) root.
root html. ""'<p id=""""a"""">Hi</p>'""
```
"
Class {
	#name : 'HTML5SelectorTree',
	#superclass : 'Object',
	#instVars : [
		'description'
	],
	#category : 'HTML5-Selectors-Tests-Support',
	#package : 'HTML5-Selectors-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
HTML5SelectorTree class >> on: aDictionary [

	^ self new
		  description: aDictionary;
		  yourself
]

{ #category : 'private' }
HTML5SelectorTree >> add: aCollection to: aNode [

	aCollection do: [ :each | aNode addChild: (self nodeFrom: each) ]
]

{ #category : 'initialization' }
HTML5SelectorTree >> description: aDictionary [

	description := aDictionary
]

{ #category : 'private' }
HTML5SelectorTree >> elementFrom: anArray [

	| attributes element |
	attributes := HTML5Attributes new.
	anArray third do: [ :each |
			attributes add: (HTML5Attribute new
					 name: each first value: each second namespace: (each size = 3 ifTrue: [ each third asSymbol ]);
					 yourself) ].
	element := anArray size = 5
		           ifTrue: [ HTML5TemplateElement new ]
		           ifFalse: [ HTML5Element new ].
	element
		name: (HTML5NameTable default nameFor: anArray first)
		namespace: (anArray second ifEmpty: [ nil ] ifNotEmpty: [ :name | name asSymbol ])
		attributes: attributes.
	self add: anArray fourth to: element.
	anArray size = 5 ifTrue: [ self add: anArray fifth to: element content ].
	^ element
]

{ #category : 'private' }
HTML5SelectorTree >> nodeFrom: anObject [

	anObject isString ifTrue: [ ^ HTML5Text with: anObject ].
	anObject isDictionary ifFalse: [ ^ self elementFrom: anObject ].
	anObject at: 'comment' ifPresent: [ :text | ^ HTML5Comment with: text ].
	^ HTML5DocumentType new
		  name: (anObject at: 'doctype') publicIdentifier: nil systemIdentifier: nil;
		  yourself
]

{ #category : 'private' }
HTML5SelectorTree >> page [
	"Parse the page. The description has the names of its elements, because the answers count them."

	| document names |
	document := HTML5Parser parse: (description at: 'source').
	names := (document elementsSelect: [ :each | true ]) collect: [ :each | each name asString ].
	names asArray = (description at: 'names') ifFalse: [ self error: 'The page has other elements: ' , (description at: 'source') ].
	^ document
]

{ #category : 'accessing' }
HTML5SelectorTree >> root [

	| kind root |
	kind := description at: 'kind'.
	kind = 'element' ifTrue: [ ^ self nodeFrom: (description at: 'nodes') first ].
	kind = 'page' ifTrue: [ ^ self page ].
	root := self rootOfKind: kind.
	self add: (description at: 'nodes') to: root.
	^ root
]

{ #category : 'private' }
HTML5SelectorTree >> rootOfKind: aString [
	"A shadow tree is in quirks mode when the document of its host is."

	| document host |
	aString = 'fragment' ifTrue: [ ^ HTML5DocumentFragment new ].
	document := HTML5Document new.
	document quirksMode: ((description includesKey: 'quirks')
			 ifTrue: [ #quirks ]
			 ifFalse: [ #noQuirks ]).
	aString = 'document' ifTrue: [ ^ document ].
	host := HTML5Element named: 'div'.
	document addChild: host.
	^ HTML5ShadowRoot new
		  host: host attributes: HTML5Attributes new;
		  yourself
]
