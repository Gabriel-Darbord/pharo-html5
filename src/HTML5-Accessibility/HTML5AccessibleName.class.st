"
I find the name of an element, or its description, by the steps of Accessible Name and Description Computation 1.2: https://www.w3.org/TR/2026/WD-accname-1.2-20261216/

- text is the result.
- source says where it comes from: #labelledby, #ariaLabel, #host for a label, an alt or a caption, #content, #title, #placeholder, or nil when there is no text.
- consulted has the elements whose text I took already. Each one counts once.
- isInReference is true while I read what aria-labelledby names. I do not follow a second one from there.
- showsHidden is true while I read an element that is hidden, but that a reference or a label names.

```smalltalk
| page tree |
page := HTML5Parser parse: '<label for=a>First <b hidden>not this</b> name</label><input id=a title=x>'.
tree := HTML5AccessibilityTree on: page.
(tree at: (page firstElementNamed: 'input')) name ""'First name'""
```
"
Class {
	#name : 'HTML5AccessibleName',
	#superclass : 'Object',
	#instVars : [
		'root',
		'text',
		'source',
		'consulted',
		'isInReference',
		'showsHidden'
	],
	#classVars : [
		'Spaces'
	],
	#category : 'HTML5-Accessibility-Tree',
	#package : 'HTML5-Accessibility',
	#tag : 'Tree'
}

{ #category : 'instance creation' }
HTML5AccessibleName class >> authorNameOf: anAccessibleElement [
	"Look only at what the author wrote for the name, and not at the role or the content."

	^ self new
		  root: anAccessibleElement;
		  findAuthorName;
		  yourself
]

{ #category : 'instance creation' }
HTML5AccessibleName class >> descriptionOf: anAccessibleElement [

	^ self new
		  root: anAccessibleElement;
		  findDescription;
		  yourself
]

{ #category : 'class initialization' }
HTML5AccessibleName class >> initialize [

	Spaces := HTML5Characters whitespace
	          ,
		          ((#( 16r0B 16r85 16rA0 16r1680 ) , (16r2000 to: 16r200A) , #( 16r2028 16r2029 16r202F 16r205F 16r3000 ) collect: [
			            :each | Character value: each ]) as: String)
]

{ #category : 'instance creation' }
HTML5AccessibleName class >> nameOf: anAccessibleElement [

	^ self new
		  root: anAccessibleElement;
		  findName;
		  yourself
]

{ #category : 'accessing' }
HTML5AccessibleName class >> spaces [
	"Answer the string of the characters that a name shows as a space. A no-break space is one of them. See https://act-rules.github.io/glossary/#whitespace"

	^ Spaces
]

{ #category : 'traversing' }
HTML5AccessibleName >> contentOf: anAccessibleElement [
	"A line break in a text is a space. Text in two boxes is not one word."

	| element styles |
	element := anAccessibleElement element.
	styles := self tree styles.
	consulted add: element.
	^ String streamContents: [ :stream |
			  (styles contentOf: element pseudo: 'before') ifNotNil: [ :found | stream nextPutAll: found ].
			  (self tree flat childrenOf: element) do: [ :each |
					  each isText
						  ifTrue: [ (showsHidden or: [ (self tree isHidden: each) not ]) ifTrue: [ stream nextPutAll: each text ] ]
						  ifFalse: [ each isElement ifTrue: [ self writeChild: each on: stream ] ] ].
			  (styles contentOf: element pseudo: 'after') ifNotNil: [ :found | stream nextPutAll: found ] ]
]

{ #category : 'computing' }
HTML5AccessibleName >> findAuthorName [

	self takeFirstOf: { #labelledby. #ariaLabel. #host. #title }
]

{ #category : 'computing' }
HTML5AccessibleName >> findDescription [
	"The first source that the page uses counts, even when it gives no text."

	root isHidden ifTrue: [ ^ self ].
	(self tree elementsNamedBy: 'aria-describedby' of: root element) ifNotEmpty: [ :found |
			source := #describedby.
			^ text := self flat: (self textOfReferences: found) ].
	(root element includesAttribute: 'aria-description') ifTrue: [
			source := #ariaDescription.
			^ text := self flat: (root attributeAt: 'aria-description') ].
	source := #host.
	text := self flat: (root hostDescriptionIn: self).
	(text isNotEmpty or: [ root nameSource == #title ]) ifTrue: [ ^ self ].
	source := #title.
	text := self flat: (root attributeAt: 'title')
]

{ #category : 'computing' }
HTML5AccessibleName >> findName [
	"The name of an element that is hidden is empty: who needs it reads it through a reference."

	(root isNameProhibited or: [ root isHidden ]) ifTrue: [ ^ self ].
	self takeFirstOf: { #labelledby. #ariaLabel. #host. #content. #title }
]

{ #category : 'private' }
HTML5AccessibleName >> flat: aString [
	"Put one space for any number of them, and none at the ends."

	^ String streamContents: [ :stream |
		  (aString substrings: self class spaces) do: [ :each | stream nextPutAll: each ] separatedBy: [ stream space ] ]
]

{ #category : 'private' }
HTML5AccessibleName >> hasNoText: anElement [
	"Even in an element that is hidden, a style sheet is no text."

	^ (anElement isNamed: 'script') or: [
		  (anElement isNamed: 'style') or: [ (anElement isHTMLNamed: 'template') or: [ anElement isHTMLNamed: 'noscript' ] ] ]
]

{ #category : 'private' }
HTML5AccessibleName >> hostOrContentOf: node [
	"What a part of the text comes from does not change the source of the whole."

	| found lastSource |
	found := node isPresentational
		         ifTrue: [ '' ]
		         ifFalse: [ node hostTextIn: self ].
	(self isBlank: found) ifFalse: [ ^ found ].
	found := self contentOf: node.
	(self isBlank: found) ifFalse: [ ^ found ].
	lastSource := source.
	found := found , (node lastTextIn: self).
	source := lastSource.
	^ found
]

{ #category : 'initialization' }
HTML5AccessibleName >> initialize [

	super initialize.
	text := ''.
	consulted := IdentitySet new.
	isInReference := showsHidden := false
]

{ #category : 'testing' }
HTML5AccessibleName >> isBlank: aString [
	"A text of only white space names nothing."

	^ aString allSatisfy: [ :each | self class spaces includes: each ]
]

{ #category : 'initialization' }
HTML5AccessibleName >> root: anAccessibleElement [

	root := anAccessibleElement
]

{ #category : 'private' }
HTML5AccessibleName >> rootTextFrom: aSource [

	aSource == #labelledby ifTrue: [ ^ self textOfReferences: (self tree elementsNamedBy: 'aria-labelledby' of: root element) ].
	aSource == #ariaLabel ifTrue: [ ^ root attributeAt: 'aria-label' ].
	aSource == #host ifTrue: [
			^ root isPresentational
				  ifTrue: [ '' ]
				  ifFalse: [ root hostTextIn: self ] ].
	aSource == #title ifTrue: [ ^ root lastTextIn: self ].
	^ root takesNameFromContent
		  ifTrue: [ self contentOf: root ]
		  ifFalse: [ '' ]
]

{ #category : 'accessing' }
HTML5AccessibleName >> source [

	^ source
]

{ #category : 'accessing' }
HTML5AccessibleName >> source: aSymbol [

	source := aSymbol
]

{ #category : 'private' }
HTML5AccessibleName >> takeFirstOf: someSources [
	"Take the first source that gives a text. Each source is a new try, so no element counts as read before it."

	someSources do: [ :each |
			source := each.
			consulted := IdentitySet new.
			text := self flat: (self rootTextFrom: each).
			text isEmpty ifFalse: [ ^ self ] ].
	source := nil
]

{ #category : 'accessing' }
HTML5AccessibleName >> text [

	^ text
]

{ #category : 'traversing' }
HTML5AccessibleName >> textOf: anElement [
	"Answer the text of an element that the root names, or that is in one."

	| node found |
	((consulted includes: anElement) or: [
		 (self hasNoText: anElement) or: [ showsHidden not and: [ self tree isHidden: anElement ] ] ]) ifTrue: [ ^ '' ].
	consulted add: anElement.
	node := self tree at: anElement.
	isInReference ifFalse: [
			found := self textOfReferences:
				         ((self tree elementsNamedBy: 'aria-labelledby' of: anElement) reject: [ :each | consulted includes: each ]).
			(self isBlank: found) ifFalse: [ ^ found ] ].
	(node == root ifFalse: [ node fieldTextIn: self ]) ifNotNil: [ :field | ^ field ].
	found := node attributeAt: 'aria-label'.
	^ (self isBlank: found)
		  ifTrue: [ self hostOrContentOf: node ]
		  ifFalse: [ found ]
]

{ #category : 'traversing' }
HTML5AccessibleName >> textOfLabels: someElements [
	"Two labels can name each other's controls, so each counts once."

	^ ' ' join: (someElements reject: [ :each | consulted includes: each ] thenCollect: [ :each | self textOfNamed: each ])
]

{ #category : 'traversing' }
HTML5AccessibleName >> textOfNamed: anElement [

	| didShowHidden |
	didShowHidden := showsHidden.
	showsHidden := showsHidden or: [ self tree isHidden: anElement ].
	^ [ self textOf: anElement ] ensure: [ showsHidden := didShowHidden ]
]

{ #category : 'traversing' }
HTML5AccessibleName >> textOfReferences: someElements [
	"A reference to an element that is hidden shows all that is hidden in it."

	| wasInReference |
	wasInReference := isInReference.
	isInReference := true.
	^ [ ' ' join: (someElements collect: [ :each | self textOfNamed: each ]) ] ensure: [ isInReference := wasInReference ]
]

{ #category : 'private' }
HTML5AccessibleName >> tree [

	^ root tree
]

{ #category : 'private' }
HTML5AccessibleName >> writeChild: anElement on: aStream [
	"The root can be in what names it. In a label around it, it is no part of its own name. In what aria-labelledby names, only its content counts, once: the value of a field is no part of its own name either."

	| isInline |
	anElement == root element ifTrue: [
			aStream space.
			(isInReference and: [ root takesNameFromContent and: [ (consulted includes: anElement) not ] ]) ifTrue: [
				aStream nextPutAll: (self contentOf: root) ].
			^ aStream space ].
	isInline := (self tree styles isInline: anElement) and: [ (anElement isHTMLNamed: 'br') not ].
	isInline ifFalse: [ aStream space ].
	aStream nextPutAll: (self textOf: anElement).
	isInline ifFalse: [ aStream space ]
]
