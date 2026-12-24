"
I am a token of CSS Syntax 3, as far as selectors need them.

My type is one of #identifier #function #hash #string #badString #url #badURL #number #percentage #dimension #whitespace #delimiter #end. Every sign is a #delimiter, also those that have a type of their own in the standard, such as the comma.

My value is the name or the text without escapes, the sign, or the number. A number that is no integer has no value, because no selector takes one. A dimension has an association from the number to its unit.

I am marked when a hash can be an id, and when a number has a sign.
"
Class {
	#name : 'HTML5SelectorToken',
	#superclass : 'Object',
	#instVars : [
		'type',
		'value',
		'start',
		'stop',
		'isMarked'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Selectors-Parsing',
	#package : 'HTML5-Selectors',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
HTML5SelectorToken >> closingCharacter [
	"Answer the sign that closes what I open, or nil when I open nothing."

	type == #function ifTrue: [ ^ $) ].
	type == #delimiter ifFalse: [ ^ nil ].
	value = $( ifTrue: [ ^ $) ].
	value = $[ ifTrue: [ ^ $] ].
	value = ${ ifTrue: [ ^ $} ].
	^ nil
]

{ #category : 'testing' }
HTML5SelectorToken >> isBad [
	"The standard allows me in no list, not even in one that forgives."

	^ type == #badString or: [ type == #badURL ]
]

{ #category : 'testing' }
HTML5SelectorToken >> isClosing [

	^ type == #delimiter and: [ value = $) or: [ value = $] or: [ value = $} ] ] ]
]

{ #category : 'testing' }
HTML5SelectorToken >> isDelimiter: aCharacter [

	^ type == #delimiter and: [ value = aCharacter ]
]

{ #category : 'testing' }
HTML5SelectorToken >> isIdentifier [

	^ type == #identifier
]

{ #category : 'testing' }
HTML5SelectorToken >> isInteger [

	^ type == #number and: [ value isNotNil ]
]

{ #category : 'testing' }
HTML5SelectorToken >> isMarked [

	^ isMarked
]

{ #category : 'printing' }
HTML5SelectorToken >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		nextPutAll: type;
		space;
		print: value
]

{ #category : 'accessing' }
HTML5SelectorToken >> start [

	^ start
]

{ #category : 'accessing' }
HTML5SelectorToken >> stop [

	^ stop
]

{ #category : 'accessing' }
HTML5SelectorToken >> type [

	^ type
]

{ #category : 'initialization' }
HTML5SelectorToken >> type: aSymbol value: anObject from: anInteger to: anotherInteger marked: aBoolean [

	type := aSymbol.
	value := anObject.
	start := anInteger.
	stop := anotherInteger.
	isMarked := aBoolean
]

{ #category : 'accessing' }
HTML5SelectorToken >> value [

	^ value
]
