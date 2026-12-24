Extension { #name : 'HTML5Element' }

{ #category : '*HTML5-Selectors' }
HTML5Element >> closest: aSelector [
	"Answer the first element that the selector matches among me, my parent, its parent and so on, or nil."

	^ aSelector asHTML5Selector closestTo: self
]

{ #category : '*HTML5-Selectors' }
HTML5Element >> matches: aSelector [
	"Does the selector match me?"

	^ aSelector asHTML5Selector matches: self
]
