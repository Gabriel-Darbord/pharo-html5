Extension { #name : 'HTML5DocumentFragment' }

{ #category : '*HTML5-Inspector' }
HTML5DocumentFragment >> inspectorErrors: aBuilder [

	<inspectorPresentationOrder: 2 title: 'Parse errors'>
	^ HTML5ParseError inspectorTableOf: self parseErrors with: aBuilder
]
