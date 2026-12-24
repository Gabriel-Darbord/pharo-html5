"
I am a pseudo-element, such as `::before`. I am right in a selector and count for its specificity, but I match nothing: a pseudo-element is no element of the tree.

```smalltalk
(HTML5Selector on: 'p::before') specificity. ""#(0 0 2)""
((HTML5Parser parse: '<p>') querySelectorAll: 'p::before') isEmpty. ""true""
```

My class side knows which pseudo-elements there are, and what can stand after them.
"
Class {
	#name : 'HTML5PseudoElementSelector',
	#superclass : 'HTML5SelectorPart',
	#instVars : [
		'name',
		'argument'
	],
	#category : 'HTML5-Selectors-Pseudo-classes',
	#package : 'HTML5-Selectors',
	#tag : 'Pseudo-classes'
}

{ #category : 'testing' }
HTML5PseudoElementSelector class >> doesElement: aName allow: aPseudoClass [
	"The name of a pseudo-class with an argument ends with parentheses."

	aName = 'slotted' ifTrue: [ ^ false ].
	(#( 'is()' 'where()' 'not()' 'hover' 'active' 'focus' 'focus-visible' 'focus-within' ) includes: aPseudoClass) ifTrue: [ ^ true ].
	(self isRealElement: aName) ifFalse: [ ^ false ].
	^ (#( 'root' 'scope' 'empty' 'first-child' 'last-child' 'only-child' 'first-of-type' 'last-of-type' 'only-of-type' 'nth-child()'
	      'nth-last-child()' 'nth-of-type()' 'nth-last-of-type()' 'has()' 'host' 'host()' 'host-context()' ) includes: aPseudoClass)
		  not
]

{ #category : 'accessing' }
HTML5PseudoElementSelector class >> functionNames [

	^ #( 'part' 'slotted' 'highlight' 'cue' 'cue-region' 'picker' 'scroll-button' 'view-transition-group' 'view-transition-image-pair'
	     'view-transition-old' 'view-transition-new' )
]

{ #category : 'testing' }
HTML5PseudoElementSelector class >> isElement: aName function: aBoolean after: anotherName [
	"Can the pseudo-element stand after the other one? That is nil after an element."

	(((aBoolean
		   ifTrue: [ self functionNames ]
		   ifFalse: [ self names ]) includes: aName) or: [ aBoolean not and: [ aName beginsWith: '-webkit-' ] ]) ifFalse: [ ^ false ].
	anotherName ifNil: [ ^ true ].
	(#( 'part' 'slotted' ) includes: aName) ifTrue: [ ^ false ].
	(self isRealElement: anotherName) ifTrue: [ ^ true ].
	anotherName = 'slotted' ifTrue: [
		^ #( 'before' 'after' 'marker' 'placeholder' 'file-selector-button' 'details-content' ) includes: aName ].
	^ (#( 'before' 'after' ) includes: anotherName) and: [ aName = 'marker' ]
]

{ #category : 'testing' }
HTML5PseudoElementSelector class >> isRealElement: aName [
	"Does the pseudo-element stand for an element that a page or a browser has in a shadow tree?"

	^ #( 'part' 'details-content' 'file-selector-button' ) includes: aName
]

{ #category : 'private' }
HTML5PseudoElementSelector class >> named: aString argument: anObject [

	^ self new
		  name: aString argument: anObject;
		  yourself
]

{ #category : 'accessing' }
HTML5PseudoElementSelector class >> names [

	^ #( 'before' 'after' 'first-line' 'first-letter' 'marker' 'placeholder' 'selection' 'backdrop' 'cue' 'cue-region' 'file-selector-button'
	     'details-content' 'checkmark' 'picker-icon' 'target-text' 'search-text' 'spelling-error' 'grammar-error' 'column' 'scroll-marker'
	     'scroll-marker-group' 'view-transition' )
]

{ #category : 'testing' }
HTML5PseudoElementSelector >> isPseudoElement [

	^ true
]

{ #category : 'private - matching' }
HTML5PseudoElementSelector >> matches: anElement in: aSearch [
	"An element is no pseudo-element."

	^ false
]

{ #category : 'initialization' }
HTML5PseudoElementSelector >> name: aString argument: anObject [
	"The argument is a selector, a text or nil."

	name := aString.
	argument := anObject
]

{ #category : 'printing' }
HTML5PseudoElementSelector >> printOn: aStream [

	aStream
		nextPutAll: '::';
		nextPutAll: name.
	argument ifNil: [ ^ self ].
	aStream
		nextPut: $(;
		nextPutAll: argument asString;
		nextPut: $)
]

{ #category : 'private' }
HTML5PseudoElementSelector >> weight [

	^ 1 + ((argument isNil or: [ argument isString ])
		   ifTrue: [ 0 ]
		   ifFalse: [ argument weight ])
]
