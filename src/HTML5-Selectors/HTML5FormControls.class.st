"
I know the controls of the forms of a page, as they are before the user does anything: which form owns them, which of them are checked, selected or disabled, and what their value is.

I follow the chapter ""Forms"" of the HTML standard: https://html.spec.whatwg.org/multipage/forms.html
"
Class {
	#name : 'HTML5FormControls',
	#superclass : 'Object',
	#instVars : [
		'search'
	],
	#pools : [
		'HTML5Characters'
	],
	#category : 'HTML5-Selectors-Matching',
	#package : 'HTML5-Selectors',
	#tag : 'Matching'
}

{ #category : 'instance creation' }
HTML5FormControls class >> on: aSearch [

	^ self new
		  search: aSearch;
		  yourself
]

{ #category : 'testing - disabled' }
HTML5FormControls >> canBeDisabled: anElement [

	^ self is: anElement oneOf: #( 'button' 'input' 'select' 'textarea' 'optgroup' 'option' 'fieldset' )
]

{ #category : 'testing' }
HTML5FormControls >> canBeReadOnly: anElement [
	"Does the attribute readonly apply to it?"

	^ (anElement isHTMLNamed: 'textarea') or: [
			  self
				  isInput: anElement
				  ofTypes: #( 'text' 'search' 'url' 'tel' 'email' 'password' 'date' 'month' 'week' 'time' 'datetime-local' 'number' ) ]
]

{ #category : 'testing' }
HTML5FormControls >> canBeRequired: anElement [

	(self is: anElement oneOf: #( 'select' 'textarea' )) ifTrue: [ ^ true ].
	^ (anElement isHTMLNamed: 'input') and: [
		  (#( 'hidden' 'range' 'color' 'submit' 'image' 'reset' 'button' ) includes: (self typeOf: anElement)) not ]
]

{ #category : 'testing - checked' }
HTML5FormControls >> checkedRadioFor: anElement [
	"Answer the checked one in the group of a radio button, or nil. A button without a name is alone."

	| name |
	name := anElement attributeAt: 'name'.
	name isEmptyOrNil ifTrue: [ ^ (anElement includesAttribute: 'checked') ifTrue: [ anElement ] ].
	^ (self radiosIn: #checked owner: (self ownerOf: anElement)) at: name ifAbsent: [ nil ]
]

{ #category : 'private' }
HTML5FormControls >> defaultButtons [

	| buttons |
	buttons := IdentityDictionary new.
	search allElementsDo: [ :each |
		(self isSubmitButton: each) ifTrue: [ (self ownerOf: each) ifNotNil: [ :form | buttons at: form ifAbsentPut: [ each ] ] ] ].
	^ buttons
]

{ #category : 'accessing - selected' }
HTML5FormControls >> displaySizeOf: anElement [
	"How many options does a select element show?"

	^ (self wholeNumberIn: (anElement attributeAt: 'size')) ifNil: [
			  (anElement includesAttribute: 'multiple')
				  ifTrue: [ 4 ]
				  ifFalse: [ 1 ] ]
]

{ #category : 'accessing - forms' }
HTML5FormControls >> elementWithId: aString [

	^ (search memoAt: #ids ifAbsentPut: [ self elementsById ]) at: aString ifAbsent: [ nil ]
]

{ #category : 'private' }
HTML5FormControls >> elementsById [

	| elements |
	elements := Dictionary new.
	search allElementsDo: [ :each | (each attributeAt: 'id') ifNotNil: [ :id | elements at: id ifAbsentPut: [ each ] ] ].
	^ elements
]

{ #category : 'private' }
HTML5FormControls >> findOptionsOf: anElement [

	| options node |
	options := OrderedCollection new.
	node := anElement firstChild.
	[ node isNil ] whileFalse: [
			(node isElement and: [ node isHTMLNamed: 'option' ]) ifTrue: [ options addLast: node ].
			node := (node isElement and: [ self hidesOptions: node in: anElement ])
				        ifTrue: [ node nextNodeAfterMyTreeInside: anElement ]
				        ifFalse: [ node nextNodeInside: anElement ] ].
	^ options
]

{ #category : 'private' }
HTML5FormControls >> hidesOptions: anElement in: aSelect [

	(self is: anElement oneOf: #( 'select' 'hr' 'option' 'datalist' 'selectedcontent' )) ifTrue: [ ^ true ].
	^ (anElement isHTMLNamed: 'optgroup') and: [
		  (self nearest: 'optgroup' of: anElement) ifNil: [ false ] ifNotNil: [ :group | group isInside: aSelect ] ]
]

{ #category : 'testing' }
HTML5FormControls >> is: anElement oneOf: aCollection [
	"Is it an element of HTML with one of these names?"

	^ anElement isHTML and: [ aCollection anySatisfy: [ :each | anElement isNamed: each ] ]
]

{ #category : 'testing - checked' }
HTML5FormControls >> isChecked: anElement [
	"Of a group of radio buttons, only the last one that the page checks stays checked."

	(self isInput: anElement ofTypes: #( 'checkbox' 'radio' )) ifTrue: [
			(anElement includesAttribute: 'checked') ifFalse: [ ^ false ].
			(self typeOf: anElement) = 'checkbox' ifTrue: [ ^ true ].
			^ (self checkedRadioFor: anElement) == anElement ].
	^ (anElement isHTMLNamed: 'option') and: [ self isSelected: anElement ]
]

{ #category : 'testing - default' }
HTML5FormControls >> isDefault: anElement [

	(self isInput: anElement ofTypes: #( 'checkbox' 'radio' )) ifTrue: [ ^ anElement includesAttribute: 'checked' ].
	(anElement isHTMLNamed: 'option') ifTrue: [ ^ anElement includesAttribute: 'selected' ].
	^ (self isSubmitButton: anElement) and: [ self isDefaultButton: anElement ]
]

{ #category : 'testing - default' }
HTML5FormControls >> isDefaultButton: anElement [
	"The first submit button of a form is its default button."

	^ (self ownerOf: anElement) ifNil: [ false ] ifNotNil: [ :form |
			  (search memoAt: #defaultButtons ifAbsentPut: [ self defaultButtons ])
				  at: form
				  ifPresent: [ :button | button == anElement ]
				  ifAbsent: [ false ] ]
]

{ #category : 'testing - disabled' }
HTML5FormControls >> isDisabled: anElement [
	"This is what the standard calls actually disabled."

	(self is: anElement oneOf: #( 'button' 'input' 'select' 'textarea' 'fieldset' )) ifTrue: [
		^ (anElement includesAttribute: 'disabled') or: [ self isInDisabledFieldset: anElement ] ].
	(anElement isHTMLNamed: 'optgroup') ifTrue: [
		^ (anElement includesAttribute: 'disabled') or: [ self isInDisabledSelect: anElement ] ].
	^ (anElement isHTMLNamed: 'option') and: [ (self isOptionDisabled: anElement) or: [ self isInDisabledSelect: anElement ] ]
]

{ #category : 'testing - disabled' }
HTML5FormControls >> isFirstLegend: anElement [

	(anElement isHTMLNamed: 'legend') ifFalse: [ ^ false ].
	anElement parent childrenDo: [ :each | (each isElement and: [ each isHTMLNamed: 'legend' ]) ifTrue: [ ^ each == anElement ] ].
	^ false
]

{ #category : 'testing - disabled' }
HTML5FormControls >> isInDisabledFieldset: anElement [
	"The first legend of a fieldset stays enabled, with all that is in it."

	^ search
		  inheritedAt: #disabledFieldset
		  of: anElement
		  default: false
		  do: [ :each |
				  (search parentElementOf: each) ifNotNil: [ :parent |
						  ((parent isHTMLNamed: 'fieldset') and: [ (parent includesAttribute: 'disabled') and: [ (self isFirstLegend: each) not ] ])
							  ifTrue: [ true ] ] ]
]

{ #category : 'testing - disabled' }
HTML5FormControls >> isInDisabledSelect: anElement [

	^ (self nearest: 'select' of: anElement) ifNil: [ false ] ifNotNil: [ :select | self isDisabled: select ]
]

{ #category : 'testing' }
HTML5FormControls >> isInput: anElement ofType: aString [

	^ (anElement isHTMLNamed: 'input') and: [ (self typeOf: anElement) = aString ]
]

{ #category : 'testing' }
HTML5FormControls >> isInput: anElement ofTypes: aCollection [

	^ (anElement isHTMLNamed: 'input') and: [ aCollection includes: (self typeOf: anElement) ]
]

{ #category : 'testing' }
HTML5FormControls >> isMutable: anElement [

	^ (anElement includesAttribute: 'readonly') not and: [ (self isDisabled: anElement) not ]
]

{ #category : 'testing' }
HTML5FormControls >> isNumber: aString [
	"Is it a valid floating-point number of the standard?"

	^ aString matchesRegex: '-?([0-9]+|[0-9]*\.[0-9]+)([eE][-+]?[0-9]+)?'
]

{ #category : 'testing - disabled' }
HTML5FormControls >> isOptionDisabled: anElement [

	(anElement includesAttribute: 'disabled') ifTrue: [ ^ true ].
	^ search
		  inheritedAt: #disabledOptgroup
		  of: anElement
		  default: false
		  do: [ :each |
				  (search parentElementOf: each) ifNotNil: [ :parent |
						  (self is: parent oneOf: #( 'select' 'hr' 'datalist' 'option' ))
							  ifTrue: [ false ]
							  ifFalse: [ (parent isHTMLNamed: 'optgroup') ifTrue: [ parent includesAttribute: 'disabled' ] ] ] ]
]

{ #category : 'testing - checked' }
HTML5FormControls >> isRadioRequired: anElement [
	"One that is required makes its whole group required."

	| name |
	(anElement includesAttribute: 'required') ifTrue: [ ^ true ].
	name := anElement attributeAt: 'name'.
	^ name isEmptyOrNil not and: [ (self radiosIn: #required owner: (self ownerOf: anElement)) includesKey: name ]
]

{ #category : 'testing - selected' }
HTML5FormControls >> isSelected: anElement [
	"The argument is an option."

	| select |
	select := self nearest: 'select' of: anElement.
	(select isNil or: [ (select includesAttribute: 'multiple') or: [ (self optionsOf: select) isEmpty ] ]) ifTrue: [
		^ anElement includesAttribute: 'selected' ].
	^ (self selectedOptionOf: select) == anElement
]

{ #category : 'testing - default' }
HTML5FormControls >> isSubmitButton: anElement [

	(self isInput: anElement ofTypes: #( 'submit' 'image' )) ifTrue: [ ^ true ].
	^ (anElement isHTMLNamed: 'button') and: [
		  (#( 'button' 'reset' ) includes: (HTML5Characters lowercase: (anElement attributeAt: 'type' ifAbsent: [ '' ]))) not ]
]

{ #category : 'accessing - forms' }
HTML5FormControls >> nearest: aString of: anElement [
	"Answer the nearest ancestor that is an HTML element of this name, or nil."

	| found |
	found := search
		         inheritedAt: aString asSymbol
		         of: anElement
		         default: #none
		         do: [ :each | (search parentElementOf: each) ifNotNil: [ :parent | (parent isHTMLNamed: aString) ifTrue: [ parent ] ] ].
	^ found == #none ifFalse: [ found ]
]

{ #category : 'private' }
HTML5FormControls >> optionsOf: anElement [
	"The options of a select element are not only its children."

	^ (search memoAt: #options ifAbsentPut: [ IdentityDictionary new ]) at: anElement ifAbsentPut: [ self findOptionsOf: anElement ]
]

{ #category : 'accessing - forms' }
HTML5FormControls >> ownerOf: anElement [
	"Answer the form of a control, or nil. The parser knows a little more: it also gives a form to controls that a broken page has in a table outside of the form. The tree does not say so."

	(anElement attributeAt: 'form') ifNotNil: [ :id |
		^ (self elementWithId: id) ifNotNil: [ :form | (form isHTMLNamed: 'form') ifTrue: [ form ] ] ].
	^ self nearest: 'form' of: anElement
]

{ #category : 'private' }
HTML5FormControls >> radiosIn: aSymbol owner: aForm [
	"Answer the last radio button with the attribute for each name in the form, or outside of all forms for nil."

	| owners |
	owners := search memoAt: aSymbol ifAbsentPut: [ self radiosWith: aSymbol ].
	^ owners at: (aForm ifNil: [ #none ]) ifAbsent: [ Dictionary new ]
]

{ #category : 'private' }
HTML5FormControls >> radiosWith: aString [

	| owners |
	owners := IdentityDictionary new.
	search allElementsDo: [ :each |
			((each includesAttribute: aString) and: [ (self isInput: each ofType: 'radio') and: [ (each attributeAt: 'name') isNotNil ] ])
				ifTrue: [
				(owners at: ((self ownerOf: each) ifNil: [ #none ]) ifAbsentPut: [ Dictionary new ]) at: (each attributeAt: 'name') put: each ] ].
	^ owners
]

{ #category : 'accessing' }
HTML5FormControls >> search [

	^ search
]

{ #category : 'initialization' }
HTML5FormControls >> search: aSearch [

	search := aSearch
]

{ #category : 'accessing - selected' }
HTML5FormControls >> selectedOptionOf: anElement [
	"The argument is a select element for one choice. It shows its first option when the page selects none."

	^ (search memoAt: #selected ifAbsentPut: [ IdentityDictionary new ]) at: anElement ifAbsentPut: [
			  | options |
			  options := self optionsOf: anElement.
			  options reversed
				  detect: [ :each | each includesAttribute: 'selected' ]
				  ifNone: [
				  (self displaySizeOf: anElement) = 1 ifTrue: [ options detect: [ :each | (self isOptionDisabled: each) not ] ifNone: [ nil ] ] ] ]
]

{ #category : 'testing' }
HTML5FormControls >> showsPlaceholder: anElement [
	"It is there as long as the control has no value."

	^ (anElement includesAttribute: 'placeholder') and: [
			  ((anElement isHTMLNamed: 'textarea') or: [
				   self isInput: anElement ofTypes: #( 'text' 'search' 'url' 'tel' 'email' 'password' 'number' ) ]) and: [
				  (self valueOf: anElement) isEmpty ] ]
]

{ #category : 'accessing' }
HTML5FormControls >> typeOf: anElement [
	"Answer the state of the type attribute of an input element. A word that the standard does not know means a text."

	| type |
	type := HTML5Characters lowercase: (anElement attributeAt: 'type' ifAbsent: [ ^ 'text' ]).
	^ (#( 'hidden' 'text' 'search' 'tel' 'url' 'email' 'password' 'date' 'month' 'week' 'time' 'datetime-local' 'number' 'range'
	      'color' 'checkbox' 'radio' 'file' 'submit' 'image' 'reset' 'button' ) includes: type)
		  ifTrue: [ type ]
		  ifFalse: [ 'text' ]
]

{ #category : 'accessing' }
HTML5FormControls >> valueOf: anElement [
	"The argument is a textarea, or an input element whose value is a text or a number. A browser drops the line ends of the second, and a number that is none."

	| value type |
	(anElement isHTMLNamed: 'textarea') ifTrue: [ ^ anElement text ].
	value := (anElement attributeAt: 'value' ifAbsent: [ ^ '' ]) copyWithoutAll: {
			         CarriageReturn.
			         LineFeed }.
	type := self typeOf: anElement.
	(#( 'url' 'email' ) includes: type) ifTrue: [ ^ value trimBoth: [ :each | Whitespace includes: each ] ].
	(type = 'number' and: [ (self isNumber: value) not ]) ifTrue: [ ^ '' ].
	^ value
]

{ #category : 'accessing' }
HTML5FormControls >> wholeNumberIn: aString [
	"These are the rules for parsing non-negative integers of the standard. Answer nil for an error."

	| text end |
	aString ifNil: [ ^ nil ].
	text := aString trimLeft: [ :each | Whitespace includes: each ].
	(text beginsWith: '+') ifTrue: [ text := text allButFirst ].
	end := text findFirst: [ :each | (each between: $0 and: $9) not ].
	end = 0 ifFalse: [ text := text first: end - 1 ].
	^ text ifEmpty: [ nil ] ifNotEmpty: [ text asInteger ]
]
