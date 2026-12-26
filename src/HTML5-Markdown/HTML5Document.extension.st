Extension { #name : 'HTML5Document' }

{ #category : '*HTML5-Markdown' }
HTML5Document >> innerText [
	"Answer the text of my body as a browser shows it."

	^ self body ifNil: [ '' ] ifNotNil: [ :body | body innerText ]
]
