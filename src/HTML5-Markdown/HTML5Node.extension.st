Extension { #name : 'HTML5Node' }

{ #category : '*HTML5-Markdown' }
HTML5Node >> markdown [
	"Answer me as Markdown. HTML5MarkdownWriter has the choices."

	^ HTML5MarkdownWriter new textOf: self
]

{ #category : '*HTML5-Markdown' }
HTML5Node >> readableText [
	"Answer me as text for people, in lines that are not too long. HTML5TextWriter has the choices."

	^ HTML5TextWriter new textOf: self
]
