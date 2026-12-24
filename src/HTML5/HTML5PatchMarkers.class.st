"
I know the processing instructions `marker` and `start` of a page by their name, for the templates that put their content there (find markers, in 4.12.3 of the HTML Standard).

The parser adds each instruction that it makes. A copy in a selectedcontent counts too, because it can come first in the page.
"
Class {
	#name : 'HTML5PatchMarkers',
	#superclass : 'Object',
	#instVars : [
		'instructions'
	],
	#category : 'HTML5-Tree Construction',
	#package : 'HTML5',
	#tag : 'Tree Construction'
}

{ #category : 'adding' }
HTML5PatchMarkers >> add: anInstruction [
	"A template can refer to an instruction marker or start by its name."

	(#( 'marker' 'start' ) includes: anInstruction target) ifFalse: [ ^ self ].
	(anInstruction attributeAt: 'name') ifNotNil: [ :name |
			instructions ifNil: [ instructions := Dictionary new ].
			(instructions at: name ifAbsentPut: [ IdentitySet new ]) add: anInstruction ]
]

{ #category : 'testing' }
HTML5PatchMarkers >> isEmpty [

	^ instructions isNil or: [ instructions isEmpty ]
]

{ #category : 'finding' }
HTML5PatchMarkers >> named: aString in: aNode [
	"Answer the first instruction with this name inside the node, in the order of the document, or nil."

	| candidates |
	candidates := instructions at: aString ifAbsent: [ ^ nil ].
	candidates size = 1 ifTrue: [
			^ (candidates anyOne isInside: aNode)
				  ifTrue: [ candidates anyOne ]
				  ifFalse: [ nil ] ].
	aNode descendantsDo: [ :each | (candidates includes: each) ifTrue: [ ^ each ] ].
	^ nil
]

{ #category : 'adding' }
HTML5PatchMarkers >> remove: anInstruction [
	"A template has used it, so it is no longer in the page."

	instructions at: (anInstruction attributeAt: 'name') ifPresent: [ :all |
			all remove: anInstruction ifAbsent: [ ].
			all ifEmpty: [ instructions removeKey: (anInstruction attributeAt: 'name') ] ]
]
