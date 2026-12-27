"
I test the roles, the attributes and the languages, and the generator that writes them from the specifications.

The specifications are not in this repository. When the environment variable HTML5_ARIA_SPECIFICATIONS names the folder in which scripts/accessibility/fetch-specifications.sh put them, I also test that the generated methods are what the generator writes.
"
Class {
	#name : 'HTML5AriaTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Accessibility-Tests-Aria',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Aria'
}

{ #category : 'private' }
HTML5AriaTest >> generator [

	^ HTML5AriaGenerator on:
		  (OSEnvironment current at: 'HTML5_ARIA_SPECIFICATIONS' ifAbsent: [ self skip: 'HTML5_ARIA_SPECIFICATIONS names no folder' ])
			  asFileReference
]

{ #category : 'tests - roles' }
HTML5AriaTest >> testEveryNameHasARole [

	| names |
	names := HTML5AriaRole roles values flatCollect: [ :each |
		         (each parents collect: [ :one | one name ]) , each ownedRoles , each contextRoles ].
	self assertEmpty: (names asSet reject: [ :each | HTML5AriaRole roles includesKey: each ]).
	self assertEmpty: ((HTML5AriaRole roles values flatCollect: [ :each | each attributes ]) asSet reject: [ :each |
			 HTML5AriaAttribute attributes includesKey: each ])
]

{ #category : 'tests - generator' }
HTML5AriaTest >> testGeneratedLanguages [
	"IANA changes the registry some times in a year, and has no address for an old one. So I compare only the version that the method names."

	| generator source |
	generator := self generator.
	source := (HTML5LanguageTag class >> #data) sourceCode.
	(source includesSubstring: generator registryDate) ifFalse: [ self skip: 'The registry is of ' , generator registryDate ].
	self assert: source equals: generator languagesSource
]

{ #category : 'tests - generator' }
HTML5AriaTest >> testGeneratedMethods [

	self assert: (HTML5AriaRole class >> #data) sourceCode equals: self generator rolesSource.
	self assert: (HTML5AriaAttribute class >> #data) sourceCode equals: self generator attributesSource
]

{ #category : 'tests - attributes' }
HTML5AriaTest >> testGlobalAttributes [

	self assert: (HTML5AriaAttribute named: 'aria-label') isGlobal.
	self deny: (HTML5AriaAttribute named: 'aria-checked') isGlobal
]

{ #category : 'tests - languages' }
HTML5AriaTest >> testLanguages [

	#( 'en' true 'en-GB' true 'FR' true 'qaa' true 'xx' false '' false 'em-US' false ' en' false ) pairsDo: [ :tag :expected |
		self assert: tag -> (HTML5LanguageTag on: tag) hasKnownLanguage equals: tag -> expected ]
]

{ #category : 'tests - roles' }
HTML5AriaTest >> testRequiredAttributes [

	#( 'checkbox' #( 'aria-checked' ) 'slider' #( 'aria-valuenow' ) 'heading' #( 'aria-level' ) 'option' #(  ) 'button' #(  ) )
		pairsDo: [ :role :expected | self assert: role -> (HTML5AriaRole named: role) requiredAttributes equals: role -> expected ]
]

{ #category : 'tests - roles' }
HTML5AriaTest >> testRoles [

	| button |
	button := HTML5AriaRole named: 'button'.
	self assert: button takesNameFromContent.
	self assert: button hidesChildren.
	self assert: button isWidget.
	self assert: (button allowsAttribute: 'aria-pressed').
	self assert: (button allowsAttribute: 'aria-label').
	self deny: (button allowsAttribute: 'aria-checked').
	self assert: (HTML5AriaRole named: 'nothing') isNil.
	self assert: (HTML5AriaRole isForPages: 'button').
	self deny: (HTML5AriaRole isForPages: 'widget').
	self assert: (HTML5AriaRole named: 'generic') isNameProhibited.
	self assert: (HTML5AriaRole named: 'none') isPresentational
]

{ #category : 'tests - attributes' }
HTML5AriaTest >> testValues [

	#( #( 'aria-hidden' 'true' true ) #( 'aria-hidden' 'yes' false ) #( 'aria-checked' 'mixed' true )
	   #( 'aria-pressed' 'undefined' true ) #( 'aria-current' 'page' true ) #( 'aria-level' '2' true ) #( 'aria-level' '2.5' false )
	   #( 'aria-valuenow' '-2.5' true ) #( 'aria-valuenow' '1.2.3' false ) #( 'aria-valuenow' '' false )
	   #( 'aria-relevant' 'additions text' true ) #( 'aria-relevant' 'additions x' false ) #( 'aria-relevant' 'additions+text'
	      false ) #( 'aria-label' '' true ) #( 'aria-activedescendant' 'a b' false ) #( 'aria-controls' 'a b' true ) ) do: [ :each |
		self assert: each -> ((HTML5AriaAttribute named: each first) allows: each second) equals: each -> each third ]
]
