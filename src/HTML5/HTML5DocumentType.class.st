"
I am the doctype of a document. An identifier that the page does not give is an empty string.

```smalltalk
(HTML5Parser parse: '<!DOCTYPE html>') doctype name. ""'html'""
```
"
Class {
	#name : 'HTML5DocumentType',
	#superclass : 'HTML5Node',
	#instVars : [
		'name',
		'publicIdentifier',
		'systemIdentifier'
	],
	#category : 'HTML5-Nodes',
	#package : 'HTML5',
	#tag : 'Nodes'
}

{ #category : 'testing' }
HTML5DocumentType >> isDocumentType [

	^ true
]

{ #category : 'accessing' }
HTML5DocumentType >> name [

	^ name
]

{ #category : 'initialization' }
HTML5DocumentType >> name: aString publicIdentifier: aPublicIdentifier systemIdentifier: aSystemIdentifier [

	name := aString.
	publicIdentifier := aPublicIdentifier.
	systemIdentifier := aSystemIdentifier
]

{ #category : 'printing' }
HTML5DocumentType >> printOn: aStream [

	aStream
		nextPutAll: '<!DOCTYPE ';
		nextPutAll: name;
		nextPut: $>
]

{ #category : 'accessing' }
HTML5DocumentType >> publicIdentifier [

	^ publicIdentifier
]

{ #category : 'accessing' }
HTML5DocumentType >> systemIdentifier [

	^ systemIdentifier
]

{ #category : 'private - writing' }
HTML5DocumentType >> writeWith: aWriter [

	aWriter writeDocumentType: self
]
