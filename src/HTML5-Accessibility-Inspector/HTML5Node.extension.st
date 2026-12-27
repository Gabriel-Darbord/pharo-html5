Extension { #name : 'HTML5Node' }

{ #category : '*HTML5-Accessibility-Inspector' }
HTML5Node >> inspectorOwner [
	"Answer the node that has me among its inspectorChildren, or nil at the top."

	^ self parent
]
