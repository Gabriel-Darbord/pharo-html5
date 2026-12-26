"
I am a state or a property of WAI-ARIA 1.2, such as `aria-checked`. I know the type of my value, and the words that it can be.

```smalltalk
(HTML5AriaAttribute named: 'aria-checked') allows: 'mixed'. ""true""
(HTML5AriaAttribute named: 'aria-checked') allows: 'yes'. ""false""
(HTML5AriaAttribute named: 'aria-level') type. ""#integer""
(HTML5AriaAttribute named: 'aria-label') isGlobal. ""true""
HTML5AriaAttribute named: 'aria-labeledby'. ""nil""
```

The method `data` of my class side has the types and the words. HTML5AriaGenerator writes it from the specification.
"
Class {
	#name : 'HTML5AriaAttribute',
	#superclass : 'Object',
	#instVars : [
		'name',
		'type',
		'values'
	],
	#classInstVars : [
		'attributes'
	],
	#category : 'HTML5-Accessibility-Aria',
	#package : 'HTML5-Accessibility',
	#tag : 'Aria'
}

{ #category : 'accessing' }
HTML5AriaAttribute class >> attributes [

	^ attributes ifNil: [ attributes := self readData ]
]

{ #category : 'data' }
HTML5AriaAttribute class >> data [
	"Each attribute, its type, and the words that it can be. HTML5AriaGenerator writes me."

	^ 'aria-activedescendant|IDreference|
aria-atomic|true/false|false true
aria-autocomplete|token|inline list both none
aria-busy|true/false|false true
aria-checked|tristate|false mixed true undefined
aria-colcount|integer|
aria-colindex|integer|
aria-colspan|integer|
aria-controls|IDreferencelist|
aria-current|token|page step location date time true false
aria-describedby|IDreferencelist|
aria-details|IDreference|
aria-disabled|true/false|false true
aria-dropeffect|tokenlist|copy execute link move none popup
aria-errormessage|IDreference|
aria-expanded|true/false/undefined|false true undefined
aria-flowto|IDreferencelist|
aria-grabbed|true/false/undefined|false true undefined
aria-haspopup|token|false true menu listbox tree grid dialog
aria-hidden|true/false/undefined|false true undefined
aria-invalid|token|grammar false spelling true
aria-keyshortcuts|string|
aria-label|string|
aria-labelledby|IDreferencelist|
aria-level|integer|
aria-live|token|assertive off polite
aria-modal|true/false|false true
aria-multiline|true/false|false true
aria-multiselectable|true/false|false true
aria-orientation|token|horizontal undefined vertical
aria-owns|IDreferencelist|
aria-placeholder|string|
aria-posinset|integer|
aria-pressed|tristate|false mixed true undefined
aria-readonly|true/false|false true
aria-relevant|tokenlist|additions additions+text all removals text
aria-required|true/false|false true
aria-roledescription|string|
aria-rowcount|integer|
aria-rowindex|integer|
aria-rowspan|integer|
aria-selected|true/false/undefined|false true undefined
aria-setsize|integer|
aria-sort|token|ascending descending none other
aria-valuemax|number|
aria-valuemin|number|
aria-valuenow|number|
aria-valuetext|string|'
]

{ #category : 'accessing' }
HTML5AriaAttribute class >> draftNames [
	"Answer the attributes that only the draft of WAI-ARIA 1.3 has: https://www.w3.org/TR/wai-aria-1.3/"

	^ #( 'aria-braillelabel' 'aria-brailleroledescription' 'aria-colindextext' 'aria-description' 'aria-rowindextext' )
]

{ #category : 'accessing' }
HTML5AriaAttribute class >> named: aString [
	"Answer nil when WAI-ARIA 1.2 has no such attribute. The names are in lowercase."

	^ self attributes at: aString ifAbsent: [ nil ]
]

{ #category : 'private' }
HTML5AriaAttribute class >> readData [

	| all |
	all := Dictionary new.
	self data linesDo: [ :line |
			| fields |
			fields := $| split: line.
			all at: fields first put: (self new
					 name: fields first type: fields second asSymbol values: fields third substrings asArray;
					 yourself) ].
	^ all
]

{ #category : 'class initialization' }
HTML5AriaAttribute class >> reset [
	"After a change of the data."

	attributes := nil
]

{ #category : 'testing' }
HTML5AriaAttribute >> allows: aString [
	"The words have no difference between capital and small letters in HTML. A reference to an element that is not there is a right value."

	| value |
	value := aString trimBoth: [ :each | HTML5Characters whitespace includes: each ].
	(type = #integer or: [ type = #number ]) ifTrue: [ ^ self isNumber: value ].
	type = #IDreference ifTrue: [ ^ (value substrings: HTML5Characters whitespace) size = 1 ].
	type = #IDreferencelist ifTrue: [ ^ value isNotEmpty ].
	type = #string ifTrue: [ ^ true ].
	value := HTML5Characters lowercase: value.
	type = #tokenlist ifTrue: [
		^ value isNotEmpty and: [ (value substrings: HTML5Characters whitespace) allSatisfy: [ :each | values includes: each ] ] ].
	^ values includes: value
]

{ #category : 'testing' }
HTML5AriaAttribute >> isGlobal [
	"May an element of any role have me?"

	^ (HTML5AriaRole named: 'roletype') allowsAttribute: name
]

{ #category : 'testing' }
HTML5AriaAttribute >> isNumber: aString [
	"A whole number has no point."

	| digits |
	digits := (aString isNotEmpty and: [ '+-' includes: aString first ])
		          ifTrue: [ aString allButFirst ]
		          ifFalse: [ aString ].
	(digits anySatisfy: [ :each | each between: $0 and: $9 ]) ifFalse: [ ^ false ].
	^ (digits allSatisfy: [ :each | (each between: $0 and: $9) or: [ each = $. ] ]) and: [
			  (digits occurrencesOf: $.) <= (type = #number
				   ifTrue: [ 1 ]
				   ifFalse: [ 0 ]) ]
]

{ #category : 'accessing' }
HTML5AriaAttribute >> name [

	^ name
]

{ #category : 'initialization' }
HTML5AriaAttribute >> name: aString type: aSymbol values: anArray [

	name := aString.
	type := aSymbol.
	values := anArray
]

{ #category : 'printing' }
HTML5AriaAttribute >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		nextPutAll: name
]

{ #category : 'accessing' }
HTML5AriaAttribute >> type [
	"Answer #'true/false', #'true/false/undefined', #tristate, #token, #tokenlist, #IDreference, #IDreferencelist, #integer, #number or #string."

	^ type
]

{ #category : 'accessing' }
HTML5AriaAttribute >> valueText [
	"Say what I can be, as a part of a sentence."

	values ifNotEmpty: [
			^ (type = #tokenlist
				   ifTrue: [ 'some of ' ]
				   ifFalse: [ '' ]) , (', ' join: values) ].
	type = #integer ifTrue: [ ^ 'a whole number' ].
	type = #number ifTrue: [ ^ 'a number' ].
	type = #IDreference ifTrue: [ ^ 'the id of one element' ].
	^ type = #IDreferencelist
		  ifTrue: [ 'the ids of elements' ]
		  ifFalse: [ 'a text' ]
]

{ #category : 'accessing' }
HTML5AriaAttribute >> values [
	"Answer the words that the specification lists, or an empty array."

	^ values
]
