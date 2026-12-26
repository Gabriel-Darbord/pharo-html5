"
I run the examples in the class comments of the accessibility packages. My superclass runs those of the README and of the pages in `docs`.
"
Class {
	#name : 'HTML5AccessibilityExamplesTest',
	#superclass : 'HTML5ExamplesTest',
	#category : 'HTML5-Accessibility-Tests-Checking',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Checking'
}

{ #category : 'private' }
HTML5AccessibilityExamplesTest >> packages [

	^ #( 'HTML5-Accessibility' 'HTML5-Accessibility-Generator' 'HTML5-Accessibility-Inspector' 'HTML5-Accessibility-Tests' )
]

{ #category : 'tests' }
HTML5AccessibilityExamplesTest >> testClassComments [

	| count |
	count := (self packages flatCollect: [ :each | each asPackage definedClasses ])
		         inject: 0
		         into: [ :sum :class | sum + (self runExamplesIn: class comment from: class name) ].
	self assert: count > 40
]

{ #category : 'tests' }
HTML5AccessibilityExamplesTest >> testEveryClassHasAComment [

	self packages do: [ :each |
		each asPackage definedClasses do: [ :class | self assert: class -> class hasComment equals: class -> true ] ]
]
