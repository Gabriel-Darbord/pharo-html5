"
I am some lines of text. I am a paragraph when I come from a `p` element. Otherwise I am text directly in another block, such as in `<li>text</li>`: a list of such items has no empty lines.
"
Class {
	#name : 'HTML5TextBlock',
	#superclass : 'HTML5Block',
	#instVars : [
		'contents',
		'isParagraph'
	],
	#category : 'HTML5-Markdown-Blocks',
	#package : 'HTML5-Markdown',
	#tag : 'Blocks'
}

{ #category : 'testing' }
HTML5TextBlock >> canFollow: aBlock [

	^ aBlock endState == #closed
]

{ #category : 'accessing' }
HTML5TextBlock >> contents [

	^ contents
]

{ #category : 'accessing' }
HTML5TextBlock >> contents: aString [

	contents := aString
]

{ #category : 'accessing' }
HTML5TextBlock >> endState [

	^ #text
]

{ #category : 'initialization' }
HTML5TextBlock >> initialize [

	super initialize.
	isParagraph := false
]

{ #category : 'testing' }
HTML5TextBlock >> isParagraph [

	^ isParagraph
]

{ #category : 'testing' }
HTML5TextBlock >> isParagraph: aBoolean [

	isParagraph := aBoolean
]

{ #category : 'testing' }
HTML5TextBlock >> isPlainText [

	^ isParagraph not
]

{ #category : 'testing' }
HTML5TextBlock >> isTextBlock [

	^ true
]

{ #category : 'writing' }
HTML5TextBlock >> writeWith: aWriter [

	aWriter writeText: self
]
