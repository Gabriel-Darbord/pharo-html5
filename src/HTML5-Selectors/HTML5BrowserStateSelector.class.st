"
I am a pseudo-class that only a browser can answer, such as `:hover` or `:visited`. No page says in its source what a person or a script does with it, so I match nothing.

```smalltalk
((HTML5Parser parse: '<a href=x>') querySelectorAll: 'a:hover') isEmpty. ""true""
((HTML5Parser parse: '<a href=x>') querySelectorAll: 'a:not(:hover)') size. ""1""
```
"
Class {
	#name : 'HTML5BrowserStateSelector',
	#superclass : 'HTML5PseudoClassSelector',
	#instVars : [
		'argument'
	],
	#category : 'HTML5-Selectors-Pseudo-classes',
	#package : 'HTML5-Selectors',
	#tag : 'Pseudo-classes'
}

{ #category : 'private' }
HTML5BrowserStateSelector class >> named: aString argument: anObject [

	^ (self named: aString)
		  argument: anObject;
		  yourself
]

{ #category : 'accessing' }
HTML5BrowserStateSelector class >> names [
	"Answer the names of the pseudo-classes without an argument that match nothing here, because their answer comes from the user, from a script or from a shadow tree."

	^ #( 'hover' 'active' 'focus' 'focus-visible' 'focus-within' 'target' 'target-current' 'target-before' 'target-after'
	     'visited' 'user-valid' 'user-invalid' 'autofill' 'fullscreen' 'modal' 'popover-open' 'picture-in-picture'
	     'interest-source' 'interest-target' 'playing' 'paused' 'seeking' 'buffering' 'stalled' 'muted' 'volume-locked'
	     'current' 'past' 'future' 'host' 'has-slotted' 'active-view-transition' )
]

{ #category : 'initialization' }
HTML5BrowserStateSelector >> argument: anObject [

	argument := anObject
]

{ #category : 'testing' }
HTML5BrowserStateSelector >> hasArgument [

	^ argument isNotNil
]

{ #category : 'private - matching' }
HTML5BrowserStateSelector >> matches: anElement in: aSearch [
	"No page says in its source what the user does, or what a script did."

	^ false
]

{ #category : 'printing' }
HTML5BrowserStateSelector >> printArgumentOn: aStream [

	argument isArray
		ifTrue: [ argument do: [ :each | self class printIdentifier: each on: aStream ] separatedBy: [ aStream nextPutAll: ', ' ] ]
		ifFalse: [ aStream print: argument ]
]

{ #category : 'private' }
HTML5BrowserStateSelector >> weight [

	^ self classWeight + ((argument isNil or: [ argument isArray ])
		   ifTrue: [ 0 ]
		   ifFalse: [ argument weight ])
]
