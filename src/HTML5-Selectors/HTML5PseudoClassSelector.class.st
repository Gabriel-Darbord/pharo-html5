"
I am a pseudo-class: a colon and a name, such as `:first-child`. My subclasses have the pseudo-classes that need a class of their own, because of their argument.

```smalltalk
((HTML5Parser parse: '<p>1<p>2') querySelector: 'p:nth-child(2)') text. ""'2'""
```
"
Class {
	#name : 'HTML5PseudoClassSelector',
	#superclass : 'HTML5SelectorPart',
	#instVars : [
		'name'
	],
	#category : 'HTML5-Selectors-Pseudo-classes',
	#package : 'HTML5-Selectors',
	#tag : 'Pseudo-classes'
}

{ #category : 'private' }
HTML5PseudoClassSelector class >> named: aString [

	^ self new
		  name: aString;
		  yourself
]

{ #category : 'testing' }
HTML5PseudoClassSelector >> hasArgument [

	^ true
]

{ #category : 'accessing' }
HTML5PseudoClassSelector >> name [
	"Answer my name in small letters, without the colon and without an argument."

	^ name
]

{ #category : 'initialization' }
HTML5PseudoClassSelector >> name: aString [

	name := aString
]

{ #category : 'printing' }
HTML5PseudoClassSelector >> printArgumentOn: aStream [
	"The text between the parentheses. Without an argument there is none."

	
]

{ #category : 'printing' }
HTML5PseudoClassSelector >> printOn: aStream [

	aStream
		nextPut: $:;
		nextPutAll: name.
	self hasArgument ifFalse: [ ^ self ].
	aStream nextPut: $(.
	self printArgumentOn: aStream.
	aStream nextPut: $)
]

{ #category : 'private' }
HTML5PseudoClassSelector >> weight [

	^ self classWeight
]
