Extension { #name : 'HTML5BrowserStateSelector' }

{ #category : '*HTML5-Accessibility' }
HTML5BrowserStateSelector >> styleWeight [

	^ self classWeight + ((argument isNil or: [ argument isArray ])
		   ifTrue: [ 0 ]
		   ifFalse: [ argument styleWeight ])
]
