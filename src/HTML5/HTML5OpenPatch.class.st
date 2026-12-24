"
I am an open `template` with the attribute `for`: a patch for a place that the page has marked before with a processing instruction. What is in the template goes there, and the template itself is not in the tree. This is new in the HTML Standard of 2026 (prepare content patching, in 4.12.3).

```smalltalk
| page |
page := '<p><?start name=""x""?>Loading<?end?></p><template for=x>Here it is</template>'.
(HTML5Parser parse: page) body html. ""'<body><p>Here it is</p></body>'""
```

The place is that of one instruction `marker`, or lies between `start` and `end`. My reference is the instruction before which the new nodes go, and both instructions leave the tree with the end tag of the template.
"
Class {
	#name : 'HTML5OpenPatch',
	#superclass : 'HTML5OpenElement',
	#instVars : [
		'start',
		'end'
	],
	#category : 'HTML5-Tree Construction',
	#package : 'HTML5',
	#tag : 'Tree Construction'
}

{ #category : 'private' }
HTML5OpenPatch >> findEnd [
	"Find markers: answer the instruction end that belongs to the start, or nil when the place goes to the end of its parent. A marker is its own end."

	| level node |
	start target = 'marker' ifTrue: [ ^ start ].
	level := 0.
	node := start nextSibling.
	[ node isNil ] whileFalse: [
			node isProcessingInstruction ifTrue: [
					node target = 'start' ifTrue: [ level := level + 1 ].
					node target = 'end' ifTrue: [
							level = 0 ifTrue: [ ^ node ].
							level := level - 1 ] ].
			node := node nextSibling ].
	^ nil
]

{ #category : 'patching' }
HTML5OpenPatch >> finish [
	"The end tag of a template: the instructions go."

	start remove.
	end ifNotNil: [ end remove ]
]

{ #category : 'testing' }
HTML5OpenPatch >> isPatch [

	^ true
]

{ #category : 'patching' }
HTML5OpenPatch >> startAt: anInstruction [
	"Prepare content patching: what is between the two instructions goes."

	start := anInstruction.
	end := self findEnd.
	self container: start parent reference: end.
	start == end ifFalse: [ [ start nextSibling == end ] whileFalse: [ start nextSibling remove ] ]
]
