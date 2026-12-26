"
I am a place where signs of emphasis stand, or could stand, with the kinds of the characters next to them. I know by the rules of CommonMark whether such signs can start an emphasis there, and whether they can end one.

```smalltalk
(HTML5DelimiterPlace sign: $* before: #space after: #letter) surelyOpens. ""true""
(HTML5DelimiterPlace sign: $_ before: #letter after: #letter) mayOpen. ""false""
```

Readers do not agree on every character: some take the signs of money for punctuation, others for letters. So I have two answers: `surely` is for all readers, and `may` is for one of them.
"
Class {
	#name : 'HTML5DelimiterPlace',
	#superclass : 'Object',
	#instVars : [
		'sign',
		'before',
		'after'
	],
	#category : 'HTML5-Markdown-Spelling',
	#package : 'HTML5-Markdown',
	#tag : 'Spelling'
}

{ #category : 'instance creation' }
HTML5DelimiterPlace class >> sign: aCharacter before: aSymbol after: anotherSymbol [
	"The symbols are kinds of HTML5CharacterKind. The edge of a text is a space."

	^ self new
		  sign: aCharacter before: aSymbol after: anotherSymbol;
		  yourself
]

{ #category : 'private' }
HTML5DelimiterPlace >> is: aSymbol leftOf: anotherSymbol [
	"Signs lean on a word at their right. This is `left-flanking` in CommonMark, and the same for the other side with the arguments exchanged."

	^ anotherSymbol ~~ #space and: [ anotherSymbol ~~ #punctuation or: [ aSymbol ~~ #letter ] ]
]

{ #category : 'private' }
HTML5DelimiterPlace >> kindsOf: aSymbol [

	^ aSymbol == #doubtful
		  ifTrue: [ #( #letter #punctuation ) ]
		  ifFalse: [ { aSymbol } ]
]

{ #category : 'testing' }
HTML5DelimiterPlace >> mayClose [

	^ (self kindsOf: before) anySatisfy: [ :left | (self kindsOf: after) anySatisfy: [ :right | self starts: right before: left ] ]
]

{ #category : 'testing' }
HTML5DelimiterPlace >> mayOpen [

	^ (self kindsOf: before) anySatisfy: [ :left | (self kindsOf: after) anySatisfy: [ :right | self starts: left before: right ] ]
]

{ #category : 'initialization' }
HTML5DelimiterPlace >> sign: aCharacter before: aSymbol after: anotherSymbol [

	sign := aCharacter.
	before := aSymbol.
	after := anotherSymbol
]

{ #category : 'private' }
HTML5DelimiterPlace >> starts: outer before: inner [
	"Answer whether signs between these kinds start an emphasis whose text is on the inner side. The rule for an end is the same one in a mirror. A line under a letter does not work inside a word."

	^ (self is: outer leftOf: inner) and: [ sign ~~ $_ or: [ outer == #punctuation or: [ (self is: inner leftOf: outer) not ] ] ]
]

{ #category : 'testing' }
HTML5DelimiterPlace >> surelyCloses [

	^ (self kindsOf: before) allSatisfy: [ :left | (self kindsOf: after) allSatisfy: [ :right | self starts: right before: left ] ]
]

{ #category : 'testing' }
HTML5DelimiterPlace >> surelyOpens [

	^ (self kindsOf: before) allSatisfy: [ :left | (self kindsOf: after) allSatisfy: [ :right | self starts: left before: right ] ]
]
