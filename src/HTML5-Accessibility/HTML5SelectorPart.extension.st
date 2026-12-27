Extension { #name : 'HTML5SelectorPart' }

{ #category : '*HTML5-Accessibility' }
HTML5SelectorPart >> highestStyleWeightOf: aCollection [

	^ aCollection inject: 0 into: [ :highest :each | highest max: each styleWeight ]
]

{ #category : '*HTML5-Accessibility' }
HTML5SelectorPart >> styleKey [
	"Answer the id, class or name that an element must have, with its sign, or nil."

	^ nil
]

{ #category : '*HTML5-Accessibility' }
HTML5SelectorPart >> styleWeight [
	"Answer my weight. A part that has other parts asks each of them one time only. My message weight asks the first one two times, so it is slow for the deep selectors of rules in rules."

	^ self weight
]

{ #category : '*HTML5-Accessibility' }
HTML5SelectorPart >> styleWeightOf: aCollection [

	^ aCollection inject: 0 into: [ :sum :each | sum + each styleWeight ]
]
