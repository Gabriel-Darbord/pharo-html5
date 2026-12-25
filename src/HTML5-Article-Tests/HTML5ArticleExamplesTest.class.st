"
I run the examples in the class comments of the packages for articles. My superclass runs those of the README and of the pages in `docs`.
"
Class {
	#name : 'HTML5ArticleExamplesTest',
	#superclass : 'HTML5ExamplesTest',
	#category : 'HTML5-Article-Tests-Units',
	#package : 'HTML5-Article-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5ArticleExamplesTest >> packages [

	^ #( 'HTML5-Article' 'HTML5-Article-Tests' )
]

{ #category : 'tests' }
HTML5ArticleExamplesTest >> testClassComments [

	| count |
	count := (self packages flatCollect: [ :each | each asPackage definedClasses ])
		         inject: 0
		         into: [ :sum :class | sum + (self runExamplesIn: class comment from: class name) ].
	self assert: count > 50
]

{ #category : 'tests' }
HTML5ArticleExamplesTest >> testEveryClassHasAComment [

	self packages do: [ :each |
		each asPackage definedClasses do: [ :class | self assert: class -> class hasComment equals: class -> true ] ]
]
