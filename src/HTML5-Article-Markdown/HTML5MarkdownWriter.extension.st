Extension { #name : 'HTML5MarkdownWriter' }

{ #category : '*HTML5-Article-Markdown' }
HTML5MarkdownWriter >> textOfArticle: anArticle [
	"Answer the title as a heading of the first level, with the content under it. The content has no other heading of this level, because the reader makes it one of the second. A page without a title gives no heading."

	| heading title content |
	heading := HTML5Element named: 'h1'.
	heading addChild: (HTML5Text with: anArticle title).
	title := self textOf: heading.
	content := self textOf: anArticle content.
	(title isEmpty or: [ content isEmpty ]) ifTrue: [ ^ title , content ].
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: title;
				  lf;
				  lf;
				  nextPutAll: content ]
]
