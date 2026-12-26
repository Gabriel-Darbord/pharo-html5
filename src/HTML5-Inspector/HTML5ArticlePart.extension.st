Extension { #name : 'HTML5ArticlePart' }

{ #category : '*HTML5-Inspector' }
HTML5ArticlePart >> inspectorColor [
	"The two colors can be read on a light and on a dark ground."

	self isKept ifTrue: [ ^ Color r: 0.2 g: 0.6 b: 0.3 ].
	self isLeft ifTrue: [ ^ Color r: 0.85 g: 0.3 b: 0.25 ].
	^ Smalltalk ui theme textColor
]
