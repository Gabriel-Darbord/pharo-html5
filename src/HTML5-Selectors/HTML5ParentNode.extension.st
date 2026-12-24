Extension { #name : 'HTML5ParentNode' }

{ #category : '*HTML5-Selectors' }
HTML5ParentNode >> querySelector: aSelector [
	"Answer the first element in me that the selector matches, or nil."

	^ aSelector asHTML5Selector firstIn: self
]

{ #category : '*HTML5-Selectors' }
HTML5ParentNode >> querySelectorAll: aSelector [
	"Answer the elements in me that the selector matches, in the order of the document. The argument is a text such as 'ul > li.new', or an HTML5Selector to use the same one again."

	^ aSelector asHTML5Selector allIn: self
]
