"
I am the root of a part of a page: what parsing a fragment answers, and what a `template` element contains.

```smalltalk
| fragment |
fragment := HTML5Parser parseFragment: '<td>1<td>2' in: 'tr'.
fragment children size. ""2""
fragment children last text. ""'2'""
```

When I am added to another node, my children go there and I stay empty.
"
Class {
	#name : 'HTML5DocumentFragment',
	#superclass : 'HTML5ParentNode',
	#instVars : [
		'errorLog',
		'isScripting'
	],
	#category : 'HTML5-Nodes',
	#package : 'HTML5',
	#tag : 'Nodes'
}

{ #category : 'private' }
HTML5DocumentFragment >> errorLog: aLog [

	errorLog := aLog
]

{ #category : 'testing' }
HTML5DocumentFragment >> isFragment [

	^ true
]

{ #category : 'testing' }
HTML5DocumentFragment >> isScripting [

	^ isScripting ifNil: [ true ]
]

{ #category : 'private' }
HTML5DocumentFragment >> isScripting: aBoolean [

	isScripting := aBoolean
]

{ #category : 'accessing' }
HTML5DocumentFragment >> parseErrors [
	"Answer what was wrong in the text of a fragment that was parsed, in its order: instances of HTML5ParseError."

	^ errorLog ifNil: [ #(  ) ] ifNotNil: [ errorLog errors ]
]
