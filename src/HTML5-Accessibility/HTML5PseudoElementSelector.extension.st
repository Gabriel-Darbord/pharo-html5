Extension { #name : 'HTML5PseudoElementSelector' }

{ #category : '*HTML5-Accessibility' }
HTML5PseudoElementSelector >> name [

	^ name
]

{ #category : '*HTML5-Accessibility' }
HTML5PseudoElementSelector >> styleWeight [

	^ 1 + ((argument isNil or: [ argument isString ])
		   ifTrue: [ 0 ]
		   ifFalse: [ argument styleWeight ])
]
