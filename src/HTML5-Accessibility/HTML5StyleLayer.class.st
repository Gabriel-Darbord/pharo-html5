"
I am a layer of style sheets, as `@layer` makes it. A rule in a later layer is stronger. I am also what is outside of all layers, and then every other layer is in me.

A layer can have layers in it: `base.widgets` is the layer `widgets` in the layer `base`. My own rules are stronger than those of the layers in me. My place says how strong my rules are, and somebody asks for it only after `numberFrom:on:`.

```smalltalk
| top base widgets theme |
top := HTML5StyleLayer new.
base := top layerNamed: 'base' conditions: #(  ).
theme := top layerNamed: 'theme' conditions: #(  ).
widgets := top layerNamed: 'base.widgets' conditions: #(  ).
top numberFrom: 1 on: HTML5StyleScreen new.
widgets place. ""1""
base place. ""2""
theme place. ""3""
top place. ""4""
```

The place where a page first names a layer decides. It does not count when it is in a media query that does not hold. So I remember each place, with its media queries.
"
Class {
	#name : 'HTML5StyleLayer',
	#superclass : 'Object',
	#instVars : [
		'parts',
		'namings',
		'place'
	],
	#category : 'HTML5-Accessibility-Styles',
	#package : 'HTML5-Accessibility',
	#tag : 'Styles'
}

{ #category : 'initialization' }
HTML5StyleLayer >> initialize [

	super initialize.
	parts := Dictionary new.
	namings := OrderedCollection new.
	place := 0
]

{ #category : 'accessing' }
HTML5StyleLayer >> layerNamed: aString conditions: someQueries [
	"The name is like base.widgets. A layer without a name is new each time."

	| found |
	found := self.
	(aString splitOn: $.) do: [ :each | found := found partNamed: each trimBoth conditions: someQueries ].
	^ found
]

{ #category : 'accessing' }
HTML5StyleLayer >> numberFrom: anInteger on: aScreen [
	"Give the layers in me their places, and then me. Answer the first place that is free after mine."

	| next seen |
	next := anInteger.
	seen := IdentitySet new.
	namings do: [ :each |
			((seen includes: each key) not and: [ aScreen holdsAll: each value ]) ifTrue: [
					seen add: each key.
					next := each key numberFrom: next on: aScreen ] ].
	place := next.
	^ next + 1
]

{ #category : 'private' }
HTML5StyleLayer >> partNamed: aString conditions: someQueries [

	| part |
	part := aString isEmpty
		        ifTrue: [ self class new ]
		        ifFalse: [ parts at: aString ifAbsentPut: [ self class new ] ].
	namings add: part -> someQueries.
	^ part
]

{ #category : 'accessing' }
HTML5StyleLayer >> place [

	^ place
]
