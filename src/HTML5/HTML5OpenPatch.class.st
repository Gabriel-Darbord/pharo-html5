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
		'end',
		'isConnected',
		'selectOfOptions',
		'selectOfContent',
		'hasGroup',
		'isInSelect',
		'isInContent'
	],
	#category : 'HTML5-Tree Construction',
	#package : 'HTML5',
	#tag : 'Tree Construction'
}

{ #category : 'private' }
HTML5OpenPatch >> ancestorsDo: aBlock [
	"Evaluate the block with each element of HTML that my nodes will be in, from the nearest one."

	| node |
	node := container.
	[ node isNil ] whileFalse: [
			(node isElement and: [ node isHTML ]) ifTrue: [ aBlock value: node ].
			node := node parent ]
]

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

{ #category : 'private' }
HTML5OpenPatch >> findSelectOfContent [
	"Recalculate a selectedcontent element's disabledness, for one that goes directly into my container. It needs one select around it, and no option and no selectedcontent."

	isInSelect := false.
	self ancestorsDo: [ :each |
			(#( select option selectedcontent ) includes: each name) ifTrue: [
					(isInSelect or: [ (each isNamed: #select) not ]) ifTrue: [
							selectOfContent := nil.
							isInSelect := true.
							^ self ].
					selectOfContent := each.
					isInSelect := true ] ]
]

{ #category : 'private' }
HTML5OpenPatch >> findSelectOfOptions [
	"Get the nearest ancestor select, for an option that goes directly into my container."

	hasGroup := false.
	isInContent := false.
	self ancestorsDo: [ :each |
			(each isNamed: #select) ifTrue: [
					selectOfOptions := each.
					^ self ].
			(#( datalist hr option ) includes: each name) ifTrue: [ ^ self ].
			(each isNamed: #selectedcontent) ifTrue: [ isInContent := true ].
			(each isNamed: #optgroup) ifTrue: [
					hasGroup ifTrue: [ ^ self ].
					hasGroup := true ] ]
]

{ #category : 'patching' }
HTML5OpenPatch >> finish [
	"The end tag of a template: the instructions go."

	start remove.
	end ifNotNil: [ end remove ]
]

{ #category : 'testing' }
HTML5OpenPatch >> hasGroup [
	"Answer whether my place is in an optgroup of the select. An option in a second one does not belong to the select."

	^ hasGroup
]

{ #category : 'testing' }
HTML5OpenPatch >> isConnected [
	"Answer whether my place is in the document, and not in the content of a template."

	^ isConnected
]

{ #category : 'initialization' }
HTML5OpenPatch >> isConnected: aBoolean [

	isConnected := aBoolean
]

{ #category : 'testing' }
HTML5OpenPatch >> isInContent [
	"Answer whether an option of mine goes into a selectedcontent of its select. The next copy takes it out."

	^ isInContent
]

{ #category : 'testing' }
HTML5OpenPatch >> isInSelect [
	"Answer whether my place is in a select, an option or a selectedcontent. A selectedcontent in another select then stays as it is."

	^ isInSelect
]

{ #category : 'testing' }
HTML5OpenPatch >> isPatch [

	^ true
]

{ #category : 'patching' }
HTML5OpenPatch >> removeRange [
	"Prepare content patching: what is between the two instructions goes. Answer whether there was something."

	(start == end or: [ start nextSibling == end ]) ifTrue: [ ^ false ].
	[ start nextSibling == end ] whileFalse: [ start nextSibling remove ].
	^ true
]

{ #category : 'accessing' }
HTML5OpenPatch >> selectOfContent [
	"Answer the select whose option a selectedcontent of mine shows, or nil."

	^ selectOfContent
]

{ #category : 'accessing' }
HTML5OpenPatch >> selectOfOptions [
	"Answer the select that an option of mine belongs to, or nil."

	^ selectOfOptions
]

{ #category : 'accessing' }
HTML5OpenPatch >> start [
	"Answer the instruction marker or start of my place."

	^ start
]

{ #category : 'patching' }
HTML5OpenPatch >> startAt: anInstruction [
	"Prepare content patching"

	start := anInstruction.
	end := self findEnd.
	self container: start parent reference: end.
	self findSelectOfOptions.
	self findSelectOfContent
]
