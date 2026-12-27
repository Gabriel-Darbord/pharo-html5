Extension { #name : 'HTML5Selector' }

{ #category : '*HTML5-Accessibility' }
HTML5Selector >> styleWeight [

	^ self highestStyleWeightOf: alternatives
]
