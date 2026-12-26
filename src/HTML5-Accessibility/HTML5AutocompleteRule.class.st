"
The attribute autocomplete must have words that the HTML standard knows, in the right order. Then the browser can fill in the field, and other programs can show what it is for.
"
Class {
	#name : 'HTML5AutocompleteRule',
	#superclass : 'HTML5AccessibilityRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5AutocompleteRule class >> criteria [

	^ #( '1.3.5' )
]

{ #category : 'accessing' }
HTML5AutocompleteRule class >> id [

	^ '73f2c2'
]

{ #category : 'accessing' }
HTML5AutocompleteRule class >> title [

	^ 'Autocomplete attribute has valid value'
]

{ #category : 'checking' }
HTML5AutocompleteRule >> appliesTo: anAccessibleElement [

	^ (self hasWords: anAccessibleElement) and: [
			  (self isTurnedOff: anAccessibleElement) not and: [
					  ((self styles isVisible: anAccessibleElement element) or: [ anAccessibleElement isIncluded ]) and: [
						  anAccessibleElement isReachable or: [ self isWidget: anAccessibleElement ] ] ] ]
]

{ #category : 'checking' }
HTML5AutocompleteRule >> checkElement: anAccessibleElement [

	| words |
	words := self wordsIn: (anAccessibleElement wordAt: 'autocomplete').
	(self isRight: words) ifTrue: [
		^ self pass: anAccessibleElement because: ('The words are right: {1}.' format: { (' ' join: words) }) ].
	self
		fail: anAccessibleElement
		because: ('The HTML standard does not know "{1}".' format: { (' ' join: words) })
		advice:
		'Use one of its words, such as name, email or street-address: https://html.spec.whatwg.org/multipage/form-control-infrastructure.html#autofill'
]

{ #category : 'data' }
HTML5AutocompleteRule >> contactFields [

	^ #( 'email' 'impp' 'tel' 'tel-area-code' 'tel-country-code' 'tel-extension' 'tel-local' 'tel-local-prefix' 'tel-local-suffix'
	     'tel-national' )
]

{ #category : 'data' }
HTML5AutocompleteRule >> fields [

	^ #( 'additional-name' 'address-level1' 'address-level2' 'address-level3' 'address-level4' 'address-line1' 'address-line2'
	     'address-line3' 'bday' 'bday-day' 'bday-month' 'bday-year' 'cc-additional-name' 'cc-csc' 'cc-exp' 'cc-exp-month'
	     'cc-exp-year' 'cc-family-name' 'cc-given-name' 'cc-name' 'cc-number' 'cc-type' 'country' 'country-name' 'current-password'
	     'family-name' 'given-name' 'honorific-prefix' 'honorific-suffix' 'language' 'name' 'new-password' 'nickname' 'one-time-code'
	     'organization' 'organization-title' 'photo' 'postal-code' 'sex' 'street-address' 'transaction-amount' 'transaction-currency'
	     'url' 'username' )
]

{ #category : 'private' }
HTML5AutocompleteRule >> hasWords: anAccessibleElement [
	"Is there a field that a person fills in, with more than on or off?"

	| element |
	element := anAccessibleElement element.
	^ element isHTML and: [
			  (#( 'input' 'select' 'textarea' ) includes: element name) and: [
					  (#( '' 'on' 'off' ) includes: (anAccessibleElement wordAt: 'autocomplete')) not and: [
							  (#( 'button' 'checkbox' 'file' 'hidden' 'image' 'radio' 'reset' 'submit' ) includes:
								   (anAccessibleElement controls typeOf: element)) not ] ] ]
]

{ #category : 'private' }
HTML5AutocompleteRule >> isRight: someWords [
	"First a section, then what is sent there, then the kind of telephone or address, and then the field itself."

	| words |
	words := OrderedCollection withAll: someWords.
	(words first beginsWith: 'section-') ifTrue: [ words removeFirst ].
	(words isNotEmpty and: [ #( 'shipping' 'billing' ) includes: words first ]) ifTrue: [ words removeFirst ].
	(words size > 1 and: [ words last = 'webauthn' ]) ifTrue: [ words removeLast ].
	(words size = 2 and: [ #( 'home' 'work' 'mobile' 'fax' 'pager' ) includes: words first ]) ifTrue: [
		^ self contactFields includes: words last ].
	^ words size = 1 and: [ (self fields includes: words first) or: [ self contactFields includes: words first ] ]
]

{ #category : 'private' }
HTML5AutocompleteRule >> isTurnedOff: anAccessibleElement [

	^ anAccessibleElement isDisabled or: [
			  (anAccessibleElement wordAt: 'aria-disabled') = 'true' or: [
				  (anAccessibleElement nearest: #disabled detect: [ :each | (each wordAt: 'aria-disabled') = 'true' ]) isNotNil ] ]
]

{ #category : 'private' }
HTML5AutocompleteRule >> isWidget: anAccessibleElement [

	^ anAccessibleElement roleObject ifNil: [ true ] ifNotNil: [ :role | role isWidget ]
]
