"
I am one case of the tests of Turndown: a piece of HTML, the options of Turndown for it, and the Markdown that Turndown writes. I read the cases from the page in `tests/turndown`, which is the one of Turndown itself.

My `writer` has the settings that are the same as those options.
"
Class {
	#name : 'HTML5TurndownCase',
	#superclass : 'Object',
	#instVars : [
		'name',
		'input',
		'expected',
		'options'
	],
	#category : 'HTML5-Markdown-Tests-Suites',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Suites'
}

{ #category : 'instance creation' }
HTML5TurndownCase class >> all [

	| page |
	page := HTML5Parser parse: (HTML5Repository fileAt: 'tests/turndown/index.html') contents.
	^ (page querySelectorAll: '.case') collect: [ :each | self from: each ]
]

{ #category : 'accessing' }
HTML5TurndownCase class >> differences [
	"Answer our text for each case where it is not that of Turndown, by the name of the case."

	| list |
	list := STONJSON fromString: (HTML5Repository fileAt: 'tests/turndown/differences.json') contents.
	^ (list collect: [ :each | (each at: 'name') -> (each at: 'text') ]) asDictionary
]

{ #category : 'instance creation' }
HTML5TurndownCase class >> from: anElement [

	^ self new
		  from: anElement;
		  yourself
]

{ #category : 'accessing' }
HTML5TurndownCase >> expected [

	^ expected
]

{ #category : 'initialization' }
HTML5TurndownCase >> from: anElement [

	name := anElement attributeAt: 'data-name'.
	options := STONJSON fromString: (anElement attributeAt: 'data-options' ifAbsent: [ '{}' ]).
	input := anElement querySelector: '.input'.
	expected := (anElement querySelector: '.expected') text
]

{ #category : 'private' }
HTML5TurndownCase >> linkStyle [

	| style |
	(options includesKey: 'linkStyle') ifFalse: [ ^ #inline ].
	style := options at: 'linkReferenceStyle' ifAbsent: [ 'full' ].
	^ style = 'full'
		  ifTrue: [ #numbered ]
		  ifFalse: [ style asSymbol ]
]

{ #category : 'accessing' }
HTML5TurndownCase >> name [

	^ name
]

{ #category : 'printing' }
HTML5TurndownCase >> printOn: aStream [

	aStream
		nextPutAll: 'Turndown: ';
		nextPutAll: name
]

{ #category : 'accessing' }
HTML5TurndownCase >> text [

	^ self writer textOf: input
]

{ #category : 'accessing' }
HTML5TurndownCase >> writer [
	"Answer a writer that is set as Turndown is."

	| writer |
	writer := HTML5MarkdownWriter new.
	writer
		keepNoHTML;
		isGitHub: false;
		headingStyle: (options at: 'headingStyle' ifAbsent: [ 'setext' ]) asSymbol;
		bullet: (options at: 'bulletListMarker' ifAbsent: [ '*' ]) , '   ';
		numberMark: '.  ';
		ruleMark: (options at: 'hr' ifAbsent: [ '* * *' ]);
		emphasisMark: '_';
		codeStyle: (options at: 'codeBlockStyle' ifAbsent: [ 'indented' ]) asSymbol;
		fence: (options at: 'fence' ifAbsent: [ '```' ]);
		lineBreakStyle: ((options includesKey: 'br')
				 ifTrue: [ #backslash ]
				 ifFalse: [ #spaces ]);
		linkStyle: self linkStyle;
		preservesSpacesInCode: (options at: 'preformattedCode' ifAbsent: [ false ]).
	^ writer
]
