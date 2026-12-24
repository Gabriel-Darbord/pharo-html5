"
I stand for the tree construction in the tests of the tokenizer. I write each token down in the shape that html5lib-tests has, and join the characters that follow each other into one token, as those tests ask.

```smalltalk
| recorder |
recorder := HTML5TokenRecorder new.
(HTML5Tokenizer on: '<b>x</b>' sink: recorder) run.
recorder tokens size. ""3""
```
"
Class {
	#name : 'HTML5TokenRecorder',
	#superclass : 'Object',
	#instVars : [
		'tokens',
		'characters'
	],
	#category : 'HTML5-Tests-Support',
	#package : 'HTML5-Tests',
	#tag : 'Support'
}

{ #category : 'private' }
HTML5TokenRecorder >> add: anArray [

	characters isNotEmpty ifTrue: [
			tokens add: {
					'Character'.
					characters takeContents } ].
	anArray ifNotNil: [ tokens add: anArray ]
]

{ #category : 'tokens' }
HTML5TokenRecorder >> charactersIn: aString from: start to: stop [

	characters append: aString from: start to: stop
]

{ #category : 'tokens' }
HTML5TokenRecorder >> comment: aString [

	self add: {
			'Comment'.
			aString }
]

{ #category : 'tokens' }
HTML5TokenRecorder >> doctype: aToken [

	self add: {
			'DOCTYPE'.
			aToken name.
			aToken publicIdentifier.
			aToken systemIdentifier.
			aToken forceQuirks not }
]

{ #category : 'tokens' }
HTML5TokenRecorder >> endOfFile [

	self add: nil
]

{ #category : 'tokens' }
HTML5TokenRecorder >> endTag: aTag [

	self add: {
			'EndTag'.
			aTag name asString }
]

{ #category : 'initialization' }
HTML5TokenRecorder >> initialize [

	super initialize.
	tokens := OrderedCollection new.
	characters := HTML5TextBuffer new
]

{ #category : 'tokens' }
HTML5TokenRecorder >> isInForeignContent [
	"The tests that have a CDATA section start in its state."

	^ false
]

{ #category : 'tokens' }
HTML5TokenRecorder >> nullCharacter [

	characters appendCharacter: Character null
]

{ #category : 'tokens' }
HTML5TokenRecorder >> processingInstruction: aTarget data: aString [

	self add: {
			'ProcessingInstruction'.
			aTarget.
			aString }
]

{ #category : 'tokens' }
HTML5TokenRecorder >> startTag: aTag [

	| token attributes |
	attributes := Dictionary new.
	aTag attributes ifNotNil: [ :all | all do: [ :each | attributes at: each name put: each value ] ].
	token := {
		         'StartTag'.
		         aTag name asString.
		         attributes }.
	self add: (aTag isSelfClosing
			 ifTrue: [ token copyWith: true ]
			 ifFalse: [ token ])
]

{ #category : 'accessing' }
HTML5TokenRecorder >> tokens [

	^ tokens
]
