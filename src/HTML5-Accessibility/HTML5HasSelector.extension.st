Extension { #name : 'HTML5HasSelector' }

{ #category : '*HTML5-Accessibility' }
HTML5HasSelector >> styleWeight [

	^ self highestStyleWeightOf: relatives
]
