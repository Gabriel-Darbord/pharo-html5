"
I am a whole CSS selector: one or more complex selectors between commas. An element matches me when it matches one of them.

Read me once and use me many times: I do not change, and I hold nothing of the pages I searched.

```smalltalk
| links page |
links := HTML5Selector on: 'a[href^=""https:""], area[href]'.
page := HTML5Parser parse: '<p><a href=""https://pharo.org"">Pharo</a> <a href=""/map"">Map</a>'.
(links allIn: page) size. ""1""
(links firstIn: page) text. ""'Pharo'""
links matches: page body. ""false""
links specificity. ""#(0 1 1)""
links printString. ""'a[href^=""""https:""""], area[href]'""
```

The messages `querySelectorAll:`, `querySelector:`, `matches:` and `closest:` of the nodes take me or a text.
"
Class {
	#name : 'HTML5Selector',
	#superclass : 'HTML5SelectorPart',
	#instVars : [
		'alternatives'
	],
	#category : 'HTML5-Selectors-Syntax',
	#package : 'HTML5-Selectors',
	#tag : 'Syntax'
}

{ #category : 'private' }
HTML5Selector class >> alternatives: anArray [

	^ self new
		  alternatives: anArray;
		  yourself
]

{ #category : 'instance creation' }
HTML5Selector class >> on: aString [
	"Signal an HTML5SelectorError when the text is no selector."

	^ HTML5SelectorParser new parse: aString
]

{ #category : 'instance creation' }
HTML5Selector class >> on: aString namespaces: aDictionary [
	"The keys are the prefixes that the selector uses, such as 'svg', and the values are the addresses of the namespaces. The key '' is for the names without a prefix."

	^ HTML5SelectorParser new
		  namespaces: aDictionary;
		  parse: aString
]

{ #category : 'finding' }
HTML5Selector >> allIn: aNode [
	"Answer the elements in the node that I match, in the order of the document. The node is a document, a fragment or an element."

	| search |
	search := HTML5SelectorSearch on: aNode.
	^ aNode elementsSelect: [ :each | self matches: each in: search ]
]

{ #category : 'accessing' }
HTML5Selector >> alternatives [
	"Answer the selectors between the commas."

	^ alternatives
]

{ #category : 'initialization' }
HTML5Selector >> alternatives: anArray [

	alternatives := anArray
]

{ #category : 'converting' }
HTML5Selector >> asHTML5Selector [

	^ self
]

{ #category : 'finding' }
HTML5Selector >> closestTo: anElement [
	"Answer the element or its nearest ancestor that I match, or nil. For :scope, the argument stays the element where the search starts."

	| search element |
	search := HTML5SelectorSearch on: anElement.
	element := anElement.
	[ element isNil or: [ self matches: element in: search ] ] whileFalse: [ element := search parentElementOf: element ].
	^ element
]

{ #category : 'finding' }
HTML5Selector >> firstIn: aNode [
	"Answer the first element in the node that I match, or nil."

	| search |
	search := HTML5SelectorSearch on: aNode.
	^ aNode firstElementSelect: [ :each | self matches: each in: search ]
]

{ #category : 'finding' }
HTML5Selector >> matches: anElement [

	^ self matches: anElement in: (HTML5SelectorSearch on: anElement)
]

{ #category : 'private - matching' }
HTML5Selector >> matches: anElement in: aSearch [
	"This loop is the fastest one: a search comes here with every element."

	1 to: alternatives size do: [ :index | ((alternatives at: index) matches: anElement in: aSearch) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'printing' }
HTML5Selector >> printOn: aStream [

	self print: alternatives on: aStream
]

{ #category : 'private' }
HTML5Selector >> weight [

	^ self highestWeightOf: alternatives
]
