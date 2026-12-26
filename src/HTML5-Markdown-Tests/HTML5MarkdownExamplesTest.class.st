"
I run the examples in the class comments of the packages for text and Markdown. My superclass runs those of the pages in `docs`.
"
Class {
	#name : 'HTML5MarkdownExamplesTest',
	#superclass : 'HTML5ExamplesTest',
	#category : 'HTML5-Markdown-Tests-Units',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5MarkdownExamplesTest >> packages [

	^ #( 'HTML5-Markdown' 'HTML5-Markdown-Tests' )
]

{ #category : 'tests' }
HTML5MarkdownExamplesTest >> testClassComments [

	| count |
	count := (self packages flatCollect: [ :each | each asPackage definedClasses ])
		         inject: 0
		         into: [ :sum :class | sum + (self runExamplesIn: class comment from: class name) ].
	self assert: count > 25
]

{ #category : 'tests' }
HTML5MarkdownExamplesTest >> testEveryClassHasAComment [

	self packages do: [ :each |
		each asPackage definedClasses do: [ :class | self assert: class -> class hasComment equals: class -> true ] ]
]
