"
I write the tokens of a run as HTML, in one line. That is for a text in the middle of HTML, and for a paragraph whose start a reader of Markdown would take for a block of HTML.

```smalltalk
(HTML5Parser parse: '<p><iframe src=""a""></iframe> and <b>more</b>') markdown.
	""'<p><iframe src=""""a""""></iframe> and <b>more</b></p>'""
```
"
Class {
	#name : 'HTML5MarkupSpeller',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'markup'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Markdown-Spelling',
	#package : 'HTML5-Markdown',
	#tag : 'Spelling'
}

{ #category : 'instance creation' }
HTML5MarkupSpeller class >> for: aWriter [

	^ self new
		  writer: aWriter;
		  yourself
]

{ #category : 'accessing' }
HTML5MarkupSpeller >> markupOf: aRun [

	^ String streamContents: [ :output |
			  stream := output.
			  aRun tokens do: [ :each | each spellWith: self ] ]
]

{ #category : 'private' }
HTML5MarkupSpeller >> put: aString [

	stream nextPutAll: (markup escaped: aString)
]

{ #category : 'private' }
HTML5MarkupSpeller >> put: aString as: aName [

	aString ifNil: [ ^ self ].
	stream
		space;
		nextPutAll: aName;
		nextPutAll: '="';
		nextPutAll: (markup escapedValue: aString);
		nextPut: $"
]

{ #category : 'spelling' }
HTML5MarkupSpeller >> spellBreak [

	stream nextPutAll: '<br>'
]

{ #category : 'spelling' }
HTML5MarkupSpeller >> spellCode: aCode [

	stream nextPutAll: '<code>'.
	self put: aCode text.
	stream nextPutAll: '</code>'
]

{ #category : 'spelling' }
HTML5MarkupSpeller >> spellEnd: aSpanStart [

	stream
		nextPutAll: '</';
		nextPutAll: aSpanStart span element name;
		nextPut: $>
]

{ #category : 'spelling' }
HTML5MarkupSpeller >> spellImage: anImage [

	stream nextPutAll: '<img'.
	self
		put: anImage address as: 'src';
		put: anImage alternative as: 'alt';
		put: anImage title as: 'title'.
	stream nextPut: $>
]

{ #category : 'spelling' }
HTML5MarkupSpeller >> spellRaw: aString [

	stream nextPutAll: aString
]

{ #category : 'spelling' }
HTML5MarkupSpeller >> spellStart: aSpanStart [

	stream nextPutAll: (markup startTagOf: aSpanStart span element)
]

{ #category : 'spelling' }
HTML5MarkupSpeller >> spellText: aText [

	self put: aText text
]

{ #category : 'initialization' }
HTML5MarkupSpeller >> writer: aWriter [

	markup := HTML5MarkupWriter for: aWriter
]
