"
I make the tree that the other steps work on: a copy of the body without scripts and styles. I also repair two habits of old pages: two or more `br` in place of a paragraph, and `font` elements.

```smalltalk
| page |
page := HTML5Parser parse: 'One<br><br>Two<script>go()</script>'.
(HTML5ArticlePreparation new copyOfBodyOf: page) html. ""'<body>One<p>Two</p></body>'""
```
"
Class {
	#name : 'HTML5ArticlePreparation',
	#superclass : 'HTML5ArticleStep',
	#category : 'HTML5-Article-Steps',
	#package : 'HTML5-Article',
	#tag : 'Steps'
}

{ #category : 'private' }
HTML5ArticlePreparation >> breakFrom: aNode [
	"Answer the break that is the next thing from the node on, or nil when the next thing is something else."

	| node |
	node := aNode.
	[ node isNotNil and: [ node isText and: [ node isBlank ] ] ] whileTrue: [ node := node nextSibling ].
	^ (node isNotNil and: [ node isElement and: [ node isHTMLNamed: #br ] ]) ifTrue: [ node ]
]

{ #category : 'running' }
HTML5ArticlePreparation >> copyOfBodyOf: aDocument [

	| body |
	body := HTML5ArticleElement copyOf: aDocument body.
	HTML5ArticleImages new takeFromNoscriptsIn: body.
	self removeScriptsIn: body.
	(body elementsNamedAnyOf: #( br )) do: [ :each | self makeParagraphFrom: each ].
	(body elementsNamedAnyOf: #( font )) do: [ :each | each rename: 'span' ].
	^ body
]

{ #category : 'private' }
HTML5ArticlePreparation >> makeParagraphFrom: aBreak [
	"Where two or more breaks follow each other, the line after them becomes a paragraph."

	| paragraph |
	(self removeBreaksAfter: aBreak) ifFalse: [ ^ self ].
	paragraph := HTML5ArticleElement named: 'p'.
	aBreak replaceWith: paragraph.
	self moveLineAfter: paragraph.
	[ paragraph lastChild isNotNil and: [ paragraph lastChild isSpace ] ] whileTrue: [ paragraph lastChild remove ].
	(paragraph parent isHTMLNamed: #p) ifTrue: [ paragraph parent rename: 'div' ]
]

{ #category : 'private' }
HTML5ArticlePreparation >> moveLineAfter: aParagraph [
	"The line goes to the next two breaks, or to the next thing that cannot be in a line of text."

	| node next |
	node := aParagraph nextSibling.
	[ node isNil or: [ (self startsBreaks: node) or: [ node isPhrasing not ] ] ] whileFalse: [
			next := node nextSibling.
			aParagraph moveNode: node before: nil.
			node := next ]
]

{ #category : 'running' }
HTML5ArticlePreparation >> readableCopyOf: anElement [
	"Answer a copy with the same elements, but without those that are not for a reader."

	| copy |
	copy := HTML5ArticleElement copyOf: anElement.
	self removeScriptsIn: copy.
	^ copy
]

{ #category : 'private' }
HTML5ArticlePreparation >> removeBreaksAfter: aBreak [
	"Answer whether there was one."

	| next after wasFound |
	wasFound := false.
	next := self breakFrom: aBreak nextSibling.
	[ next isNil ] whileFalse: [
			wasFound := true.
			after := next nextSibling.
			next remove.
			next := self breakFrom: after ].
	^ wasFound
]

{ #category : 'private' }
HTML5ArticlePreparation >> removeScriptsIn: anElement [

	(anElement elementsNamedAnyOf: #( script noscript style )) do: [ :each | each remove ]
]

{ #category : 'private' }
HTML5ArticlePreparation >> startsBreaks: aNode [

	^ aNode isElement and: [ (aNode isHTMLNamed: #br) and: [ (self breakFrom: aNode nextSibling) isNotNil ] ]
]
