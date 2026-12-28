"
I am simple selectors without a combinator between them, such as `a.new[href]`. An element must match all of them.

```smalltalk
(HTML5Selector on: 'a.new[href]') alternatives first compounds first parts size. ""3""
```
"
Class {
	#name : 'HTML5CompoundSelector',
	#superclass : 'HTML5SelectorPart',
	#instVars : [
		'parts'
	],
	#category : 'HTML5-Selectors-Syntax',
	#package : 'HTML5-Selectors',
	#tag : 'Syntax'
}

{ #category : 'private' }
HTML5CompoundSelector class >> parts: anArray [

	^ self new
		  parts: anArray;
		  yourself
]

{ #category : 'testing' }
HTML5CompoundSelector >> hasPseudoElement [

	^ parts anySatisfy: [ :each | each isPseudoElement ]
]

{ #category : 'testing' }
HTML5CompoundSelector >> hasType [
	"Is there a name or an asterisk?"

	^ parts first isType
]

{ #category : 'private - matching' }
HTML5CompoundSelector >> matches: anElement in: aSearch [

	1 to: parts size do: [ :index | ((parts at: index) matches: anElement in: aSearch) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'accessing' }
HTML5CompoundSelector >> parts [

	^ parts
]

{ #category : 'initialization' }
HTML5CompoundSelector >> parts: anArray [

	parts := anArray
]

{ #category : 'printing' }
HTML5CompoundSelector >> printOn: aStream [

	(parts size > 1 and: [ parts first isSilent ])
		ifTrue: [ parts allButFirstDo: [ :each | aStream print: each ] ]
		ifFalse: [ parts do: [ :each | aStream print: each ] ]
]

{ #category : 'private' }
HTML5CompoundSelector >> weight [
	"The message sum: asks the first part two times, which doubles the time at each level of nested selectors."

	^ parts sumNumbers: [ :each | each weight ]
]
