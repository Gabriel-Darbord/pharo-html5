"
I write the named character references of the HTML Standard into the class HTML5NamedReferences, from the file `entities.json` that the standard publishes. The repository keeps that file in `data`, and `scripts/fetch-data.sh` downloads it.

```smalltalk
(HTML5NamedReferencesGenerator on: 'data/entities.json' asFileReference) generate
```

A test runs me and compares the method that I would write with the one that is there.
"
Class {
	#name : 'HTML5NamedReferencesGenerator',
	#superclass : 'Object',
	#instVars : [
		'entities'
	],
	#category : 'HTML5-Generator',
	#package : 'HTML5-Generator'
}

{ #category : 'instance creation' }
HTML5NamedReferencesGenerator class >> on: aFileReference [

	^ self new readFrom: aFileReference
]

{ #category : 'accessing' }
HTML5NamedReferencesGenerator >> entities [

	^ entities
]

{ #category : 'private' }
HTML5NamedReferencesGenerator >> entriesInLines [

	| lines line |
	lines := OrderedCollection new.
	line := WriteStream on: String new.
	entities keys sorted do: [ :name |
			line position > 120 ifTrue: [
					lines add: line contents.
					line := WriteStream on: String new ].
			line position > 0 ifTrue: [ line space ].
			line
				nextPutAll: name allButFirst;
				nextPut: $=.
			((entities at: name) at: 'codepoints') do: [ :code | code printOn: line base: 16 ] separatedBy: [ line nextPut: $, ] ].
	lines add: line contents.
	^ lines
]

{ #category : 'generating' }
HTML5NamedReferencesGenerator >> generate [

	HTML5NamedReferences class compile: self source classified: 'data'.
	HTML5NamedReferences reset
]

{ #category : 'initialization' }
HTML5NamedReferencesGenerator >> readFrom: aFileReference [

	entities := aFileReference readStreamDo: [ :stream | STONJSON fromStream: stream ]
]

{ #category : 'generating' }
HTML5NamedReferencesGenerator >> source [
	"The names come in the order of the file, without their &, a few on each line."

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'data';
				  cr;
				  tab;
				  nextPutAll: '"Each name, and the codes of its characters in hexadecimal. HTML5NamedReferencesGenerator writes me."';
				  cr;
				  cr;
				  tab;
				  nextPutAll: '^ '''.
			  self entriesInLines do: [ :line | stream nextPutAll: line ] separatedBy: [ stream cr ].
			  stream nextPut: $' ]
]
