"
I am a pseudo-class without an argument whose answer is in the page, such as `:empty` or `:checked`. I send my message to `HTML5ElementState`, which knows the answers.

```smalltalk
((HTML5Parser parse: '<input type=checkbox checked><input type=checkbox>') querySelectorAll: ':checked') size. ""1""
```
"
Class {
	#name : 'HTML5StateSelector',
	#superclass : 'HTML5PseudoClassSelector',
	#instVars : [
		'test'
	],
	#category : 'HTML5-Selectors-Pseudo-classes',
	#package : 'HTML5-Selectors',
	#tag : 'Pseudo-classes'
}

{ #category : 'private' }
HTML5StateSelector class >> named: aString [
	"Answer nil when the standard has no such pseudo-class without an argument, or when only a browser knows its answer."

	^ HTML5ElementState tests
		  at: aString
		  ifPresent: [ :test |
				  (super named: aString)
					  test: test;
					  yourself ]
		  ifAbsent: [ nil ]
]

{ #category : 'testing' }
HTML5StateSelector >> hasArgument [

	^ false
]

{ #category : 'private - matching' }
HTML5StateSelector >> matches: anElement in: aSearch [

	^ aSearch states perform: test with: anElement
]

{ #category : 'initialization' }
HTML5StateSelector >> test: aSymbol [

	test := aSymbol
]
