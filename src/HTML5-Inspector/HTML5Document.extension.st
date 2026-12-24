Extension { #name : 'HTML5Document' }

{ #category : '*HTML5-Inspector' }
HTML5Document >> inspectorErrors: aBuilder [

	<inspectorPresentationOrder: 2 title: 'Parse errors'>
	^ HTML5ParseError inspectorTableOf: self parseErrors with: aBuilder
]
