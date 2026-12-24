"
I am one case of the tokenizer tests of html5lib-tests. The file `tests/html5lib-tests/tokenizer/README.md` says what my parts mean.
"
Class {
	#name : 'HTML5TokenizerCase',
	#superclass : 'Object',
	#instVars : [
		'source',
		'description',
		'input',
		'initialStates',
		'lastStartTagName',
		'expectedTokens',
		'expectedErrors'
	],
	#category : 'HTML5-Tests-Support',
	#package : 'HTML5-Tests',
	#tag : 'Support'
}

{ #category : 'instance creation' }
HTML5TokenizerCase class >> allInFile: aFileName [
	"The one member of the file is named tests, or xmlViolationTests."

	| members |
	members := STONJSON fromString: (HTML5Repository contentsAt: 'tests/html5lib-tests/tokenizer/' , aFileName).
	^ members values first withIndexCollect: [ :each :index | self new source: aFileName -> index fields: each ]
]

{ #category : 'private' }
HTML5TokenizerCase >> describe: anError [
	"The files count a column in code units of UTF-16, where a character above U+FFFF is two. The parser counts characters."

	| line pairs |
	line := input lines at: anError line ifAbsent: [ '' ].
	pairs := (line first: (anError column - 1 min: line size)) count: [ :each | each asInteger > 16rFFFF ].
	^ '{1} ({2}:{3})' format: {
			  anError code.
			  anError line.
			  (anError column + pairs) }
]

{ #category : 'accessing' }
HTML5TokenizerCase >> expectedErrors [

	^ expectedErrors asArray
]

{ #category : 'accessing' }
HTML5TokenizerCase >> expectedTokens [

	^ expectedTokens asArray
]

{ #category : 'accessing' }
HTML5TokenizerCase >> initialStates [

	^ initialStates
]

{ #category : 'printing' }
HTML5TokenizerCase >> printOn: aStream [

	aStream
		print: source;
		space;
		nextPutAll: description;
		space;
		print: input
]

{ #category : 'running' }
HTML5TokenizerCase >> runIn: aStateName do: aBlock [
	"Evaluate the block with the tokens and the errors, as they are expected."

	| recorder tokenizer |
	recorder := HTML5TokenRecorder new.
	tokenizer := HTML5Tokenizer on: input sink: recorder.
	tokenizer switchTo: (self selectorOfState: aStateName).
	lastStartTagName ifNotNil: [ tokenizer lastStartTagName: lastStartTagName ].
	tokenizer run.
	aBlock value: recorder tokens asArray value: (tokenizer errors errors collect: [ :each | self describe: each ] as: Array)
]

{ #category : 'private' }
HTML5TokenizerCase >> selectorOfState: aStateName [

	^ Dictionary new
		  at: 'Data state' put: #dataState;
		  at: 'PLAINTEXT state' put: #plaintextState;
		  at: 'RCDATA state' put: #rcdataState;
		  at: 'RAWTEXT state' put: #rawtextState;
		  at: 'Script data state' put: #scriptDataState;
		  at: 'CDATA section state' put: #cdataSectionState;
		  at: aStateName
]

{ #category : 'accessing' }
HTML5TokenizerCase >> source [

	^ source
]

{ #category : 'initialization' }
HTML5TokenizerCase >> source: anAssociation fields: aDictionary [

	| isDoubleEscaped |
	source := anAssociation.
	description := aDictionary at: 'description'.
	isDoubleEscaped := aDictionary at: 'doubleEscaped' ifAbsent: [ false ].
	input := aDictionary at: 'input'.
	expectedTokens := aDictionary at: 'output'.
	isDoubleEscaped ifTrue: [
			input := self unescape: input.
			expectedTokens := self unescape: expectedTokens ].
	initialStates := aDictionary at: 'initialStates' ifAbsent: [ #( 'Data state' ) ].
	lastStartTagName := aDictionary at: 'lastStartTag' ifAbsent: [ nil ].
	expectedErrors := (aDictionary at: 'errors' ifAbsent: [ #(  ) ]) collect: [ :each |
			                  '{1} ({2}:{3})' format: {
					                  (each at: 'code').
					                  (each at: 'line').
					                  (each at: 'col') } ]
]

{ #category : 'private' }
HTML5TokenizerCase >> unescape: anObject [
	"Each \uHHHH in a string is one character, half of a surrogate pair too."

	anObject isString ifTrue: [ ^ self unescapeString: anObject ].
	anObject isDictionary ifTrue: [
		^ anObject associations collect: [ :each | (self unescape: each key) -> (self unescape: each value) ] as: Dictionary ].
	^ anObject isArray
		  ifTrue: [ anObject collect: [ :each | self unescape: each ] ]
		  ifFalse: [ anObject ]
]

{ #category : 'private' }
HTML5TokenizerCase >> unescapeString: aString [

	| stream |
	stream := aString readStream.
	^ String streamContents: [ :result |
			  [ stream atEnd ] whileFalse: [
					  | character |
					  character := stream next.
					  (character = $\ and: [ stream peek = $u ])
						  ifTrue: [
								  stream next.
								  result nextPut: (Integer readFrom: (stream next: 4) base: 16) asCharacter ]
						  ifFalse: [ result nextPut: character ] ] ]
]
