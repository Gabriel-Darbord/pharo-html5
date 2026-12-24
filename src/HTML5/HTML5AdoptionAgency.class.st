"
I run the adoption agency algorithm (in 13.2.6.4.7 of the HTML Standard), which closes a formatting element that is closed in the wrong order. The end tag `</b>` in `<b>1<p>2</b>3</p>` comes while the `p` is open, so I end the `b` before the `p` and put a new `b` into it:

```smalltalk
(HTML5Parser parseFragment: '<b>1<p>2</b>3</p>') html. ""'<b>1</b><p><b>2</b>3</p>'""
```

The formatting entry is the element to close. The furthest block is the topmost special element inside it, here the `p`: its children move to a new formatting element. The bookmark is the entry after which the new one goes in the list of active formatting elements.
"
Class {
	#name : 'HTML5AdoptionAgency',
	#superclass : 'Object',
	#instVars : [
		'builder',
		'formattingEntry',
		'furthestBlock',
		'bookmark'
	],
	#category : 'HTML5-Tree Construction',
	#package : 'HTML5',
	#tag : 'Tree Construction'
}

{ #category : 'initialization' }
HTML5AdoptionAgency >> builder: aTreeBuilder [

	builder := aTreeBuilder
]

{ #category : 'private' }
HTML5AdoptionAgency >> closeFormattingElement [
	"One round of the outer loop. Answer whether another one is to follow."

	formattingEntry isOpen ifFalse: [
			builder error: #'unexpected-end-tag'.
			builder formatting remove: formattingEntry.
			^ false ].
	(builder stack isInScope: formattingEntry) ifFalse: [
			builder error: #'unexpected-end-tag'.
			^ false ].
	formattingEntry == builder current ifFalse: [ builder error: #'end-tag-with-unclosed-elements' ].
	furthestBlock := builder stack firstSpecialBelow: formattingEntry.
	furthestBlock ifNil: [
			builder stack popTo: formattingEntry.
			builder formatting remove: formattingEntry.
			^ false ].
	self moveFurthestBlock.
	self replaceFormattingElement.
	^ true
]

{ #category : 'private' }
HTML5AdoptionAgency >> moveFurthestBlock [
	"The inner loop: wrap the furthest block in new copies of the elements between it and the formatting element, and put all of it into the common ancestor, the element above the formatting element."

	| entry above lastNode count |
	bookmark := formattingEntry.
	lastNode := furthestBlock element.
	above := furthestBlock above.
	count := 0.
	[ above == formattingEntry ] whileFalse: [
			entry := above.
			above := entry above.
			count := count + 1.
			(count > 3 and: [ entry isActive ]) ifTrue: [ builder formatting remove: entry ].
			entry isActive
				ifFalse: [ builder stack remove: entry ]
				ifTrue: [
						entry element: (builder newElementFor: entry).
						bookmark == formattingEntry ifTrue: [ bookmark := entry ].
						entry element moveNode: lastNode before: nil.
						lastNode := entry element ] ].
	builder insertNode: lastNode in: formattingEntry above
]

{ #category : 'private' }
HTML5AdoptionAgency >> replaceFormattingElement [
	"A new formatting element takes the children of the furthest block and becomes its only child. It is below that block in the stack, and at the bookmark in the list."

	| new |
	new := HTML5OpenFormattingElement new
		       element: (builder newElementFor: formattingEntry) kind: formattingEntry kind tag: formattingEntry tag;
		       yourself.
	furthestBlock element moveChildrenTo: new element.
	furthestBlock element link: new element before: nil.
	builder formatting
		insert: new after: bookmark;
		remove: formattingEntry.
	builder stack replace: formattingEntry with: new below: furthestBlock
]

{ #category : 'running' }
HTML5AdoptionAgency >> runFor: aTag [
	"Answer false when there is no element to close, and the tag is like any other end tag."

	| current |
	current := builder current.
	((current isNamed: aTag name) and: [ current isActive not ]) ifTrue: [
			builder stack pop.
			^ true ].
	8 timesRepeat: [
			formattingEntry := builder formatting lastNamed: aTag name.
			formattingEntry ifNil: [ ^ false ].
			self closeFormattingElement ifFalse: [ ^ true ] ].
	^ true
]
