Extension { #name : 'HTML5Node' }

{ #category : '*HTML5-Markdown' }
HTML5Node >> markdown [
	"Answer me as Markdown. HTML5MarkdownWriter has the choices."

	^ HTML5MarkdownWriter new textOf: self
]
