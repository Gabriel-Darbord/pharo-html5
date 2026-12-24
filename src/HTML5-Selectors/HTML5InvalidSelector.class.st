"
I am a part of `:is()` or `:where()` that nobody can read. The standard wants these two to forgive: I match nothing, and the parts next to me still count.

```smalltalk
((HTML5Parser parse: '<p>1<b>2</b>') querySelectorAll: ':is(b, :new-in-2040)') size. ""1""
```
"
Class {
	#name : 'HTML5InvalidSelector',
	#superclass : 'HTML5SelectorPart',
	#instVars : [
		'text'
	],
	#category : 'HTML5-Selectors-Syntax',
	#package : 'HTML5-Selectors',
	#tag : 'Syntax'
}

{ #category : 'private' }
HTML5InvalidSelector class >> text: aString [

	^ self new
		  text: aString;
		  yourself
]

{ #category : 'private - matching' }
HTML5InvalidSelector >> matches: anElement in: aSearch [

	^ false
]

{ #category : 'printing' }
HTML5InvalidSelector >> printOn: aStream [

	aStream nextPutAll: text
]

{ #category : 'initialization' }
HTML5InvalidSelector >> text: aString [

	text := aString
]

{ #category : 'private' }
HTML5InvalidSelector >> weight [

	^ 0
]
