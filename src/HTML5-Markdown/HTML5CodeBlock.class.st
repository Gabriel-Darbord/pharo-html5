"
I am text whose spaces and lines stay as they are, from a `pre` element. My language is what the class `language-` or `lang-` of the code says, or an empty string.
"
Class {
	#name : 'HTML5CodeBlock',
	#superclass : 'HTML5Block',
	#instVars : [
		'contents',
		'language'
	],
	#category : 'HTML5-Markdown-Blocks',
	#package : 'HTML5-Markdown',
	#tag : 'Blocks'
}

{ #category : 'accessing' }
HTML5CodeBlock >> contents [

	^ contents
]

{ #category : 'initialization' }
HTML5CodeBlock >> contents: aString language: anotherString [

	contents := aString.
	language := anotherString
]

{ #category : 'accessing' }
HTML5CodeBlock >> language [

	^ language
]

{ #category : 'accessing' }
HTML5CodeBlock >> lines [
	"A line feed at the end starts one more line. Without contents there is not even an empty line."

	^ contents ifNil: [ #(  ) ] ifNotNil: [ contents splitOn: Character lf ]
]

{ #category : 'testing' }
HTML5CodeBlock >> takesIndentedLines [

	^ true
]

{ #category : 'writing' }
HTML5CodeBlock >> writeWith: aWriter [

	aWriter writeCode: self
]
