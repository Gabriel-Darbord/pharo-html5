"
I am an element that Markdown has no form for, with blocks of Markdown in it. Its tags stay as HTML, each on a line of its own, with an empty line next to it: then the text between them is read as Markdown.

```smalltalk
(HTML5Parser parse: '<details><summary>More</summary><p>A <b>word</b></details>') markdown lines. ""#('<details>' '' '<summary>More</summary>' '' 'A **word**' '' '</details>')""
```
"
Class {
	#name : 'HTML5ElementBlock',
	#superclass : 'HTML5ContainerBlock',
	#instVars : [
		'startTag',
		'line'
	],
	#category : 'HTML5-Markdown-Blocks',
	#package : 'HTML5-Markdown',
	#tag : 'Blocks'
}

{ #category : 'testing' }
HTML5ElementBlock >> canFollow: aBlock [

	^ self isMarkup and: [ aBlock isMarkup ]
]

{ #category : 'accessing' }
HTML5ElementBlock >> endState [

	^ #raw
]

{ #category : 'testing' }
HTML5ElementBlock >> isElementBlock [

	^ true
]

{ #category : 'testing' }
HTML5ElementBlock >> isMarkup [

	^ line isNotNil
]

{ #category : 'testing' }
HTML5ElementBlock >> isPart [
	"Answer whether I am one of the parts that my parent is made of. They often have one line."

	^ #( summary dt dd ) includes: element name
]

{ #category : 'accessing' }
HTML5ElementBlock >> line [
	"Answer the HTML between my tags, or nil when there are blocks between them."

	^ line
]

{ #category : 'accessing' }
HTML5ElementBlock >> line: aString [

	line := aString
]

{ #category : 'accessing' }
HTML5ElementBlock >> startTag [

	^ startTag
]

{ #category : 'accessing' }
HTML5ElementBlock >> startTag: aString [

	startTag := aString
]

{ #category : 'writing' }
HTML5ElementBlock >> writeWith: aWriter [

	aWriter writeElementBlock: self
]
