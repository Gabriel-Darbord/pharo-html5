"
I run the examples in the class comments of the selector packages. My superclass runs those of the README and of the pages in `docs`.
"
Class {
	#name : 'HTML5SelectorExamplesTest',
	#superclass : 'HTML5ExamplesTest',
	#category : 'HTML5-Selectors-Tests-Units',
	#package : 'HTML5-Selectors-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5SelectorExamplesTest >> packages [

	^ #( 'HTML5-Selectors' 'HTML5-Selectors-Tests' )
]

{ #category : 'tests' }
HTML5SelectorExamplesTest >> testClassComments [

	| count |
	count := (self packages flatCollect: [ :each | each asPackage definedClasses ])
		         inject: 0
		         into: [ :sum :class | sum + (self runExamplesIn: class comment from: class name) ].
	self assert: count > 40
]

{ #category : 'tests' }
HTML5SelectorExamplesTest >> testEveryClassHasAComment [

	self packages do: [ :each |
		each asPackage definedClasses do: [ :class | self assert: class -> class hasComment equals: class -> true ] ]
]
