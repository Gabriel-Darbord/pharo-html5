Extension { #name : 'HTML5DocumentFragment' }

{ #category : '*HTML5-Markdown' }
HTML5DocumentFragment >> innerText [
	"Answer my text as a browser shows it in a block."

	^ HTML5InnerText of: self
]
