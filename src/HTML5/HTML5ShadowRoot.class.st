"
I am the shadow tree of an element, its host. A page declares one with a `template` that has the attribute `shadowrootmode`. The parser makes me only when it is asked to, as a browser does for a page that it opens but not for a string that a script parses:

```smalltalk
| parser host |
parser := HTML5Parser new allowDeclarativeShadowRoots: true; yourself.
host := (parser parse: '<div><template shadowrootmode=open><slot></slot></template>Hi</div>') firstElementNamed: 'div'.
host text. ""'Hi'""
host shadowRoot mode. ""#open""
host shadowRoot firstChild name. ""#slot""
```

I am not among the children of my host.
"
Class {
	#name : 'HTML5ShadowRoot',
	#superclass : 'HTML5DocumentFragment',
	#instVars : [
		'host',
		'attributes'
	],
	#category : 'HTML5-Nodes',
	#package : 'HTML5',
	#tag : 'Nodes'
}

{ #category : 'private - copying' }
HTML5ShadowRoot >> copyFor: anElement [

	^ self class new
		  host: anElement attributes: attributes copy;
		  yourself
]

{ #category : 'testing' }
HTML5ShadowRoot >> delegatesFocus [

	^ attributes includesName: 'shadowrootdelegatesfocus'
]

{ #category : 'testing' }
HTML5ShadowRoot >> hasManualSlots [

	^ (self valueOf: 'shadowrootslotassignment') = 'manual'
]

{ #category : 'testing' }
HTML5ShadowRoot >> hasOwnElementRegistry [

	^ attributes includesName: 'shadowrootcustomelementregistry'
]

{ #category : 'accessing' }
HTML5ShadowRoot >> host [

	^ host
]

{ #category : 'initialization' }
HTML5ShadowRoot >> host: anElement attributes: anHTML5Attributes [
	"The attributes are those of the template that declares me."

	host := anElement.
	attributes := anHTML5Attributes
]

{ #category : 'testing' }
HTML5ShadowRoot >> isClonable [

	^ attributes includesName: 'shadowrootclonable'
]

{ #category : 'testing' }
HTML5ShadowRoot >> isSerializable [
	"Answer whether the page asks for me to be written with my host."

	^ attributes includesName: 'shadowrootserializable'
]

{ #category : 'accessing' }
HTML5ShadowRoot >> mode [
	"Answer #open or #closed."

	^ (self valueOf: 'shadowrootmode') asSymbol
]

{ #category : 'private' }
HTML5ShadowRoot >> valueOf: aString [
	"Answer the value of an attribute of the template, in lowercase, or an empty string without the attribute."

	^ (attributes named: aString) ifNil: [ '' ] ifNotNil: [ :attribute | HTML5Characters lowercase: attribute value ]
]
