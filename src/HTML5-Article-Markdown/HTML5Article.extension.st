Extension { #name : 'HTML5Article' }

{ #category : '*HTML5-Article-Markdown' }
HTML5Article >> markdown [
	"Answer the title as a heading, and the content under it, as Markdown. HTML5MarkdownWriter has the choices, and textOfArticle: for them."

	^ HTML5MarkdownWriter new textOfArticle: self
]
