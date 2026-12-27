Extension { #name : 'HTML5MatchesSelector' }

{ #category : '*HTML5-Accessibility' }
HTML5MatchesSelector >> styleWeight [

	^ name = 'where'
		  ifTrue: [ 0 ]
		  ifFalse: [ selector styleWeight ]
]
