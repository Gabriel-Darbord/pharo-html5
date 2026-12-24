"
I say whether the controls of a form keep to the rules that the page has for them, such as `required`, `min` or `pattern`. The pseudo-classes `:valid`, `:invalid`, `:in-range` and `:out-of-range` ask me.

I follow the section ""Constraints"" of the HTML standard, with two limits: https://html.spec.whatwg.org/multipage/form-control-infrastructure.html#constraints

- When an HTML5InputPattern cannot read a `pattern`, it is as if the page had no pattern.
- Of a `url` I look at the scheme, and at the host when the scheme needs one, but not at the rest.
"
Class {
	#name : 'HTML5ConstraintValidation',
	#superclass : 'Object',
	#instVars : [
		'controls'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Selectors-Matching',
	#package : 'HTML5-Selectors',
	#tag : 'Matching'
}

{ #category : 'instance creation' }
HTML5ConstraintValidation class >> on: anHTML5FormControls [

	^ self new
		  controls: anHTML5FormControls;
		  yourself
]

{ #category : 'private' }
HTML5ConstraintValidation >> addFieldsetsOf: anElement to: aSet [

	| fieldset |
	fieldset := controls nearest: 'fieldset' of: anElement.
	[ fieldset isNil or: [ aSet includes: fieldset ] ] whileFalse: [
			aSet add: fieldset.
			fieldset := controls nearest: 'fieldset' of: fieldset ]
]

{ #category : 'private - form' }
HTML5ConstraintValidation >> breaksPattern: anElement [

	| pattern value |
	pattern := anElement attributeAt: 'pattern'.
	(pattern isNil or: [ (controls isInput: anElement ofTypes: #( 'text' 'search' 'url' 'tel' 'email' 'password' )) not ]) ifTrue: [
		^ false ].
	value := controls valueOf: anElement.
	value ifEmpty: [ ^ false ].
	pattern := HTML5InputPattern on: pattern.
	pattern ifNil: [ ^ false ].
	^ ((anElement includesAttribute: 'multiple') and: [ (controls typeOf: anElement) = 'email' ])
		  ifTrue: [ (self partsOf: value) anySatisfy: [ :each | (pattern matches: each) not ] ]
		  ifFalse: [ (pattern matches: value) not ]
]

{ #category : 'initialization' }
HTML5ConstraintValidation >> controls: anHTML5FormControls [

	controls := anHTML5FormControls
]

{ #category : 'private - dates' }
HTML5ConstraintValidation >> daysIn: aString [

	| parts |
	(aString matchesRegex: '[0-9][0-9][0-9][0-9]+-[0-9][0-9]-[0-9][0-9]') ifFalse: [ ^ nil ].
	parts := ($- split: aString) collect: [ :each | each asInteger ].
	(parts first > 0 and: [
		 (parts second between: 1 and: 12) and: [ parts third between: 1 and: (Date daysInMonth: parts second forYear: parts first) ] ])
		ifFalse: [ ^ nil ].
	^ (Date year: parts first month: parts second day: parts third) julianDayNumber
]

{ #category : 'private - dates' }
HTML5ConstraintValidation >> daysInWeek: aString [
	"Answer the day of the Monday. The first week of a year is the one with 4 January."

	| parts weeks |
	(aString matchesRegex: '[0-9][0-9][0-9][0-9]+-W[0-9][0-9]') ifFalse: [ ^ nil ].
	parts := ('-W' split: aString) collect: [ :each | each asInteger ].
	parts first > 0 ifFalse: [ ^ nil ].
	weeks := (self firstMondayOf: parts first + 1) - (self firstMondayOf: parts first) // 7.
	^ (parts second between: 1 and: weeks) ifTrue: [ (self firstMondayOf: parts first) + (parts second - 1 * 7) ]
]

{ #category : 'private - numbers' }
HTML5ConstraintValidation >> decimalAtStartOf: aString [
	"These are the rules for parsing floating-point number values of the standard. They allow more than a valid number: '+5', ' 5', '5.' and '5px' are all 5. Answer nil for an error."

	| stream sign whole fraction |
	stream := (aString trimLeft: [ :each | Whitespace includes: each ]) readStream.
	sign := (stream peekFor: $-)
		        ifTrue: [ '-' ]
		        ifFalse: [
				        stream peekFor: $+.
				        '' ].
	whole := self digitsOn: stream.
	fraction := (stream peekFor: $.)
		            ifTrue: [ self digitsOn: stream ]
		            ifFalse: [ '' ].
	(whole isEmpty and: [ fraction isEmpty ]) ifTrue: [ ^ nil ].
	^ self decimalIn: (String streamContents: [ :text |
				   text << sign << whole.
				   fraction ifNotEmpty: [ text << '.' << fraction ].
				   text << (self exponentOn: stream) ])
]

{ #category : 'private - numbers' }
HTML5ConstraintValidation >> decimalIn: aString [
	"Answer the exact number, so that a step of 0.1 is right. Answer nil when the text is not a valid floating-point number of the standard."

	| exponent digits number |
	(controls isNumber: aString) ifFalse: [ ^ nil ].
	digits := aString copyUpTo: $e.
	digits := digits copyUpTo: $E.
	exponent := digits size = aString size
		            ifTrue: [ 0 ]
		            ifFalse: [ ((aString allButFirst: digits size + 1) copyWithout: $+) asInteger ].
	exponent abs > 400 ifTrue: [ ^ nil ].
	number := (digits copyWithoutAll: '-.') asInteger.
	(digits includes: $.) ifTrue: [ exponent := exponent - (digits copyAfter: $.) size ].
	(digits beginsWith: '-') ifTrue: [ number := number negated ].
	^ number * (10 raisedTo: exponent)
]

{ #category : 'private - numbers' }
HTML5ConstraintValidation >> digitsOn: aStream [

	^ String streamContents: [ :text |
		  [ aStream atEnd not and: [ aStream peek between: $0 and: $9 ] ] whileTrue: [ text nextPut: aStream next ] ]
]

{ #category : 'private - numbers' }
HTML5ConstraintValidation >> exponentOn: aStream [
	"Answer an empty text when there is none."

	| sign digits |
	((aStream peekFor: $e) or: [ aStream peekFor: $E ]) ifFalse: [ ^ '' ].
	sign := (aStream peekFor: $-)
		        ifTrue: [ 'e-' ]
		        ifFalse: [
				        aStream peekFor: $+.
				        'e' ].
	digits := self digitsOn: aStream.
	^ digits ifNotEmpty: [ sign , digits ]
]

{ #category : 'private - dates' }
HTML5ConstraintValidation >> firstMondayOf: aYear [

	| day |
	day := (Date year: aYear month: 1 day: 4) julianDayNumber.
	^ day - (day \\ 7)
]

{ #category : 'private - missing' }
HTML5ConstraintValidation >> hasNoChoice: anElement [
	"The first option of a select element is no choice when its value is empty."

	| options option |
	options := controls optionsOf: anElement.
	(anElement includesAttribute: 'multiple') ifTrue: [ ^ options noneSatisfy: [ :each | each includesAttribute: 'selected' ] ].
	option := controls selectedOptionOf: anElement.
	option ifNil: [ ^ true ].
	^ (controls displaySizeOf: anElement) = 1 and: [
			  option == options first and: [
				  option parent == anElement and: [ (option attributeAt: 'value' ifAbsent: [ option text trimBoth ]) isEmpty ] ] ]
]

{ #category : 'private - numbers' }
HTML5ConstraintValidation >> hasNumber: anElement [

	^ controls isInput: anElement ofTypes: #( 'number' 'range' 'date' 'month' 'week' 'time' 'datetime-local' )
]

{ #category : 'private - form' }
HTML5ConstraintValidation >> hasWrongForm: anElement [

	| value isMany |
	(controls isInput: anElement ofTypes: #( 'email' 'url' )) ifFalse: [ ^ false ].
	value := controls valueOf: anElement.
	value ifEmpty: [ ^ false ].
	(controls typeOf: anElement) = 'url' ifTrue: [ ^ (self isAddress: value) not ].
	isMany := anElement includesAttribute: 'multiple'.
	^ isMany
		  ifTrue: [ (self partsOf: value) anySatisfy: [ :each | (self isEmail: each) not ] ]
		  ifFalse: [ (self isEmail: value) not ]
]

{ #category : 'private' }
HTML5ConstraintValidation >> holdersOfInvalid [
	"Answer the forms and the fieldsets with a control that is not right."

	^ controls search memoAt: #invalidHolders ifAbsentPut: [
			  | holders |
			  holders := IdentitySet new.
			  controls search allElementsDo: [ :each |
					  ((self isCandidate: each) and: [ (self isRight: each) not ]) ifTrue: [
							  (controls ownerOf: each) ifNotNil: [ :form | holders add: form ].
							  self addFieldsetsOf: each to: holders ] ].
			  holders ]
]

{ #category : 'private' }
HTML5ConstraintValidation >> is: aNumber from: low to: high in: anElement [
	"Only the time of a day can go over midnight, so that its minimum is after its maximum."

	((controls typeOf: anElement) = 'time' and: [ low isNotNil and: [ high isNotNil and: [ high < low ] ] ]) ifTrue: [
		^ aNumber >= low or: [ aNumber <= high ] ].
	^ (low isNil or: [ aNumber >= low ]) and: [ high isNil or: [ aNumber <= high ] ]
]

{ #category : 'private - form' }
HTML5ConstraintValidation >> isAddress: aString [
	"Has the text a scheme, and a host when the scheme needs one?"

	| scheme rest |
	(aString includes: $:) ifFalse: [ ^ false ].
	scheme := HTML5Characters lowercase: (aString copyUpTo: $:).
	(scheme isNotEmpty and: [
			 (scheme first between: $a and: $z) and: [
				 scheme allSatisfy: [ :each | (self isLetterOrDigit: each) or: [ '+-.' includes: each ] ] ] ]) ifFalse: [ ^ false ].
	(#( 'http' 'https' 'ws' 'wss' 'ftp' ) includes: scheme) ifFalse: [ ^ true ].
	rest := (aString copyAfter: $:) trimLeft: [ :each | '/\' includes: each ].
	^ rest isNotEmpty and: [ ('?#:' includes: rest first) not and: [ ((rest copyUpTo: $/) includesAny: ' <>^|%') not ] ]
]

{ #category : 'testing' }
HTML5ConstraintValidation >> isCandidate: anElement [
	"Does a browser check it before it sends the form?"

	(controls is: anElement oneOf: #( 'input' 'select' 'textarea' 'button' )) ifFalse: [ ^ false ].
	(controls isDisabled: anElement) ifTrue: [ ^ false ].
	(controls nearest: 'datalist' of: anElement) ifNotNil: [ ^ false ].
	(anElement isNamed: 'button') ifTrue: [ ^ controls isSubmitButton: anElement ].
	(anElement isNamed: 'select') ifTrue: [ ^ true ].
	^ (anElement includesAttribute: 'readonly') not and: [ (controls isInput: anElement ofTypes: #( 'hidden' 'reset' 'button' )) not ]
]

{ #category : 'private - form' }
HTML5ConstraintValidation >> isEmail: aString [
	"The rule is that of the standard: https://html.spec.whatwg.org/multipage/input.html#valid-e-mail-address"

	| at |
	at := aString lastIndexOf: $@.
	at <= 1 ifTrue: [ ^ false ].
	((aString first: at - 1) allSatisfy: [ :each | (self isLetterOrDigit: each) or: [ '.!#$%&''*+/=?^_`{|}~-' includes: each ] ])
		ifFalse: [ ^ false ].
	^ ($. split: (aString allButFirst: at)) allSatisfy: [ :each | self isHostLabel: each ]
]

{ #category : 'private - form' }
HTML5ConstraintValidation >> isHostLabel: aString [

	^ (aString size between: 1 and: 63) and: [
			  aString first ~= $- and: [
				  aString last ~= $- and: [ aString allSatisfy: [ :each | each = $- or: [ self isLetterOrDigit: each ] ] ] ] ]
]

{ #category : 'private - form' }
HTML5ConstraintValidation >> isLetterOrDigit: aCharacter [

	^ aCharacter asInteger < 128 and: [ aCharacter isAlphaNumeric ]
]

{ #category : 'private - missing' }
HTML5ConstraintValidation >> isMissing: anElement [

	(controls isInput: anElement ofType: 'radio') ifTrue: [
		^ (controls isRadioRequired: anElement) and: [ (controls checkedRadioFor: anElement) isNil ] ].
	((controls canBeRequired: anElement) and: [ anElement includesAttribute: 'required' ]) ifFalse: [ ^ false ].
	(anElement isNamed: 'select') ifTrue: [ ^ self hasNoChoice: anElement ].
	(controls isInput: anElement ofType: 'checkbox') ifTrue: [ ^ (anElement includesAttribute: 'checked') not ].
	(controls isInput: anElement ofType: 'file') ifTrue: [ ^ true ].
	^ (self valueOf: anElement) isEmpty
]

{ #category : 'private - step' }
HTML5ConstraintValidation >> isOnStep: anElement [

	| value step type |
	((self hasNumber: anElement) and: [ (controls typeOf: anElement) ~= 'range' ]) ifFalse: [ ^ true ].
	value := self numberOf: anElement.
	step := self stepOf: anElement.
	(value isNil or: [ step isNil ]) ifTrue: [ ^ true ].
	type := controls typeOf: anElement.
	^ value - (self stepBaseOf: anElement type: type) \\ step = 0
]

{ #category : 'testing' }
HTML5ConstraintValidation >> isRight: anElement [

	^ (self isMissing: anElement) not and: [
			  (self hasWrongForm: anElement) not and: [
				  (self breaksPattern: anElement) not and: [
					  (self rangeResultFor: anElement) ~~ #outOfRange and: [ self isOnStep: anElement ] ] ] ]
]

{ #category : 'private - numbers' }
HTML5ConstraintValidation >> limit: aString of: anElement [
	"Answer the number of the attribute min or max, or nil."

	| number |
	number := (anElement attributeAt: aString) ifNotNil: [ :text | self numberIn: text type: (controls typeOf: anElement) ].
	number ifNotNil: [ ^ number ].
	(controls typeOf: anElement) = 'range' ifFalse: [ ^ nil ].
	^ aString = 'min'
		  ifTrue: [ 0 ]
		  ifFalse: [ 100 ]
]

{ #category : 'private - dates' }
HTML5ConstraintValidation >> monthsIn: aString [

	| parts |
	(aString matchesRegex: '[0-9][0-9][0-9][0-9]+-[0-9][0-9]') ifFalse: [ ^ nil ].
	parts := ($- split: aString) collect: [ :each | each asInteger ].
	(parts first > 0 and: [ parts second between: 1 and: 12 ]) ifFalse: [ ^ nil ].
	^ parts first * 12 + parts second - 1
]

{ #category : 'private - numbers' }
HTML5ConstraintValidation >> numberIn: aString type: aType [
	"Answer days for a date, months for a month, days for a week, seconds for a time, and nil for an error."

	aType = 'date' ifTrue: [ ^ self daysIn: aString ].
	aType = 'month' ifTrue: [ ^ self monthsIn: aString ].
	aType = 'week' ifTrue: [ ^ self daysInWeek: aString ].
	aType = 'time' ifTrue: [ ^ self secondsIn: aString ].
	aType = 'datetime-local' ifTrue: [ ^ self secondsInDateAndTime: aString ].
	^ self decimalAtStartOf: aString
]

{ #category : 'private - numbers' }
HTML5ConstraintValidation >> numberOf: anElement [
	"Answer nil when the value is empty or wrong. A range always has a right value, because a browser moves it."

	(controls typeOf: anElement) = 'range' ifTrue: [ ^ self limit: 'min' of: anElement ].
	^ self numberIn: (controls valueOf: anElement) type: (controls typeOf: anElement)
]

{ #category : 'private - form' }
HTML5ConstraintValidation >> partsOf: aString [

	^ ($, split: aString) collect: [ :each | each trimBoth: [ :char | Whitespace includes: char ] ]
]

{ #category : 'accessing' }
HTML5ConstraintValidation >> rangeResultFor: anElement [
	"Answer #inRange, #outOfRange, or nil for an element without a minimum or a maximum."

	| low high value |
	((self hasNumber: anElement) and: [ self isCandidate: anElement ]) ifFalse: [ ^ nil ].
	low := self limit: 'min' of: anElement.
	high := self limit: 'max' of: anElement.
	(low isNil and: [ high isNil ]) ifTrue: [ ^ nil ].
	value := self numberOf: anElement.
	^ (value isNil or: [
			   self
				   is: value
				   from: low
				   to: high
				   in: anElement ])
		  ifTrue: [ #inRange ]
		  ifFalse: [ #outOfRange ]
]

{ #category : 'accessing' }
HTML5ConstraintValidation >> resultFor: anElement [
	"Answer #valid, #invalid, or nil for an element that has nothing to check. A form or a fieldset is as valid as the controls in it."

	(controls is: anElement oneOf: #( 'form' 'fieldset' )) ifTrue: [
			^ (self holdersOfInvalid includes: anElement)
				  ifTrue: [ #invalid ]
				  ifFalse: [ #valid ] ].
	(self isCandidate: anElement) ifFalse: [ ^ nil ].
	^ (self isRight: anElement)
		  ifTrue: [ #valid ]
		  ifFalse: [ #invalid ]
]

{ #category : 'private - dates' }
HTML5ConstraintValidation >> secondsIn: aString [
	"In the regular expressions of Pharo, a colon without a backslash has a meaning."

	| parts hours minutes seconds |
	(aString matchesRegex: '[0-9][0-9]\:[0-9][0-9](\:[0-9][0-9](\.[0-9][0-9]?[0-9]?)?)?') ifFalse: [ ^ nil ].
	parts := $: split: aString.
	hours := parts first asInteger.
	minutes := parts second asInteger.
	seconds := parts size = 3
		           ifTrue: [ self decimalIn: parts third ]
		           ifFalse: [ 0 ].
	^ (hours < 24 and: [ minutes < 60 and: [ seconds < 60 ] ]) ifTrue: [ hours * 60 + minutes * 60 + seconds ]
]

{ #category : 'private - dates' }
HTML5ConstraintValidation >> secondsInDateAndTime: aString [

	| parts days seconds |
	parts := (aString copyReplaceAll: ' ' with: 'T') splitOn: $T.
	parts size = 2 ifFalse: [ ^ nil ].
	days := self daysIn: parts first.
	seconds := self secondsIn: parts second.
	^ (days isNil or: [ seconds isNil ]) ifFalse: [ days * 86400 + seconds ]
]

{ #category : 'private - step' }
HTML5ConstraintValidation >> stepBaseOf: anElement type: aType [
	"Steps count from the minimum, else from the value that the page gives, else from the start of 1970."

	(self limit: 'min' of: anElement) ifNotNil: [ :low | ^ low ].
	(anElement attributeAt: 'value') ifNotNil: [ :text | (self numberIn: text type: aType) ifNotNil: [ :value | ^ value ] ].
	#( 'date' '1970-01-01' 'month' '1970-01' 'week' '1970-W01' 'datetime-local' '1970-01-01T00:00' ) pairsDo: [ :type :start |
		type = aType ifTrue: [ ^ self numberIn: start type: type ] ].
	^ 0
]

{ #category : 'private - step' }
HTML5ConstraintValidation >> stepOf: anElement [
	"Answer nil when all values are right."

	| type unit text number |
	type := controls typeOf: anElement.
	unit := type = 'week'
		        ifTrue: [ 7 ]
		        ifFalse: [ 1 ].
	text := anElement attributeAt: 'step' ifAbsent: [ '' ].
	(HTML5Characters lowercase: text) = 'any' ifTrue: [ ^ nil ].
	number := self decimalAtStartOf: text.
	(number isNil or: [ number <= 0 ]) ifTrue: [
			number := (#( 'time' 'datetime-local' ) includes: type)
				          ifTrue: [ 60 ]
				          ifFalse: [ 1 ] ].
	(#( 'date' 'month' 'week' ) includes: type) ifTrue: [ number := number rounded max: 1 ].
	^ number * unit
]

{ #category : 'private' }
HTML5ConstraintValidation >> valueOf: anElement [
	"A browser drops a value that is no number or no date."

	((self hasNumber: anElement) and: [ (self numberOf: anElement) isNil ]) ifTrue: [ ^ '' ].
	^ controls valueOf: anElement
]
