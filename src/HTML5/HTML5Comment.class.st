"
I am a comment. What the tokenizer cannot read as markup, such as `</3>`, becomes a comment too.

```smalltalk
(HTML5Parser parseFragment: '<!-- to do -->') firstChild data. ""' to do '""
```
"
Class {
	#name : 'HTML5Comment',
	#superclass : 'HTML5Node',
	#instVars : [
		'data'
	],
	#category : 'HTML5-Nodes',
	#package : 'HTML5',
	#tag : 'Nodes'
}

{ #category : 'instance creation' }
HTML5Comment class >> with: aString [

	^ self new
		  data: aString;
		  yourself
]

{ #category : 'private - converting' }
HTML5Comment >> coerceWith: aCoercion [

	aCoercion coerceComment: self
]

{ #category : 'accessing' }
HTML5Comment >> data [

	^ data
]

{ #category : 'accessing' }
HTML5Comment >> data: aString [

	data := aString
]

{ #category : 'testing' }
HTML5Comment >> isComment [

	^ true
]

{ #category : 'printing' }
HTML5Comment >> printOn: aStream [

	aStream
		nextPutAll: '<!--';
		nextPutAll: data;
		nextPutAll: '-->'
]

{ #category : 'private - writing' }
HTML5Comment >> writeWith: aWriter [

	aWriter writeComment: self
]
