Extension { #name : 'HTML5NthSelector' }

{ #category : '*HTML5-Accessibility' }
HTML5NthSelector >> styleWeight [

	^ self classWeight + (selector ifNil: [ 0 ] ifNotNil: [ selector styleWeight ])
]
