Extension { #name : 'String' }

{ #category : '*HTML5-Selectors' }
String >> asHTML5Selector [
	"Signal an HTML5SelectorError when I am no selector."

	^ HTML5Selector on: self
]
