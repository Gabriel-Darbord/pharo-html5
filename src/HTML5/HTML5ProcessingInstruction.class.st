"
I am a processing instruction: a target, and data that means something to a program that knows the target. The HTML Standard has me since 2026; before that a parser made a comment of `<?...>`.

```smalltalk
| instruction |
instruction := (HTML5Parser parseFragment: '<?marker name=""menu""?>') firstChild.
instruction target. ""'marker'""
instruction data. ""'name=""""menu""""'""
instruction attributeAt: 'name'. ""'menu'""
```
"
Class {
	#name : 'HTML5ProcessingInstruction',
	#superclass : 'HTML5Node',
	#instVars : [
		'target',
		'data'
	],
	#category : 'HTML5-Nodes',
	#package : 'HTML5',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
HTML5ProcessingInstruction >> attributeAt: aString [
	"Answer the value of the attribute in my data, or nil. Data that is not all attributes has none."

	^ self attributes at: aString ifAbsent: [ nil ]
]

{ #category : 'accessing' }
HTML5ProcessingInstruction >> attributes [
	"Answer a dictionary with the attributes in my data. Data that is not all attributes has none."

	^ (HTML5PseudoAttributeReader on: data) attributes
]

{ #category : 'private - converting' }
HTML5ProcessingInstruction >> coerceWith: aCoercion [

	data := aCoercion coerceText: data
]

{ #category : 'accessing' }
HTML5ProcessingInstruction >> data [

	^ data
]

{ #category : 'testing' }
HTML5ProcessingInstruction >> isProcessingInstruction [

	^ true
]

{ #category : 'printing' }
HTML5ProcessingInstruction >> printOn: aStream [

	aStream
		nextPutAll: '<?';
		nextPutAll: target;
		space;
		nextPutAll: data;
		nextPutAll: '?>'
]

{ #category : 'accessing' }
HTML5ProcessingInstruction >> target [

	^ target
]

{ #category : 'initialization' }
HTML5ProcessingInstruction >> target: aString data: anotherString [

	target := aString.
	data := anotherString
]

{ #category : 'private - writing' }
HTML5ProcessingInstruction >> writeWith: aWriter [

	aWriter writeProcessingInstruction: self
]
