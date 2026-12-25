Extension { #name : 'HTML5Element' }

{ #category : '*HTML5-Markdown' }
HTML5Element >> innerText [
	"Answer my text as a browser shows it: with line breaks between blocks, tabs between cells, and without what is not shown. Of an element of SVG or MathML it is nil, as in a browser."

	^ self isHTML ifTrue: [ HTML5InnerText of: self ]
]
