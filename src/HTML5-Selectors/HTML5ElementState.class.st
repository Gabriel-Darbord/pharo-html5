"
I answer the questions of the pseudo-classes without an argument about an element, such as `:root`, `:link` or `:disabled`. The method `tests` on my class side names the message for each of them.

I read the page as it is in its source: nobody has clicked, typed or run a script. What I need for forms is in `HTML5FormControls` and `HTML5ConstraintValidation`.

The HTML standard says what each pseudo-class means for its elements: https://html.spec.whatwg.org/multipage/semantics-other.html#pseudo-classes
"
Class {
	#name : 'HTML5ElementState',
	#superclass : 'Object',
	#instVars : [
		'search'
	],
	#pools : [
		'HTML5Characters'
	],
	#classInstVars : [
		'tests'
	],
	#category : 'HTML5-Selectors-Matching',
	#package : 'HTML5-Selectors',
	#tag : 'Matching'
}

{ #category : 'instance creation' }
HTML5ElementState class >> on: aSearch [

	^ self new
		  search: aSearch;
		  yourself
]

{ #category : 'class initialization' }
HTML5ElementState class >> reset [
	"After a change of the names."

	tests := nil
]

{ #category : 'private' }
HTML5ElementState class >> tests [
	"Answer for each pseudo-class without an argument the message that tests an element."

	^ tests ifNil: [
			  tests := Dictionary newFromPairs:
				           #( 'root' isRoot: 'scope' isScope: 'empty' isEmpty: 'first-child' isFirstChild: 'last-child' isLastChild:
				              'only-child' isOnlyChild: 'first-of-type' isFirstOfType: 'last-of-type' isLastOfType: 'only-of-type'
				              isOnlyOfType: 'link' isLink: 'any-link' isLink: 'enabled' isEnabled: 'disabled' isDisabled: 'checked' isChecked:
				              'unchecked' isUnchecked: 'default' isDefault: 'indeterminate' isIndeterminate: 'required' isRequired:
				              'optional' isOptional: 'read-only' isReadOnly: 'read-write' isReadWrite: 'placeholder-shown' isPlaceholderShown:
				              'valid' isValid: 'invalid' isInvalid: 'in-range' isInRange: 'out-of-range' isOutOfRange: 'open' isOpen: 'heading'
				              isHeading: 'defined' isDefined: ) ]
]

{ #category : 'accessing' }
HTML5ElementState >> headingLevelOf: anElement [
	"Answer a number from 1 to 9. The argument is a heading."

	^ anElement name last digitValue + (self headingOffsetOf: anElement) min: 9
]

{ #category : 'private' }
HTML5ElementState >> headingOffsetOf: anElement [
	"Add up what the element and its ancestors ask for."

	| memo element path offset |
	memo := search memoAt: #headingOffset ifAbsentPut: [ IdentityDictionary new ].
	path := OrderedCollection new.
	element := anElement.
	[ element isNil or: [ (memo includesKey: element) or: [ element isHTML and: [ element includesAttribute: 'headingreset' ] ] ] ]
		whileFalse: [
				path addLast: element.
				element := search parentElementOrHostOf: element ].
	offset := element ifNil: [ 0 ] ifNotNil: [ memo at: element ifAbsentPut: [ self ownHeadingOffsetOf: element ] ].
	path reverseDo: [ :each |
			offset := offset + (self ownHeadingOffsetOf: each).
			memo at: each put: offset ].
	^ offset
]

{ #category : 'testing - controls' }
HTML5ElementState >> isChecked: anElement [

	^ search controls isChecked: anElement
]

{ #category : 'private' }
HTML5ElementState >> isCustomName: aString [

	^ (aString includes: $-) and: [
			  (aString first between: $a and: $z) and: [
					  (#( 'annotation-xml' 'color-profile' 'font-face' 'font-face-src' 'font-face-uri' 'font-face-format' 'font-face-name'
					      'missing-glyph' ) includes: aString) not ] ]
]

{ #category : 'testing - controls' }
HTML5ElementState >> isDefault: anElement [

	^ search controls isDefault: anElement
]

{ #category : 'testing' }
HTML5ElementState >> isDefined: anElement [
	"Only a script can define an element that is not in the standard."

	anElement isHTML ifFalse: [ ^ true ].
	^ (anElement includesAttribute: 'is') not and: [ (self isCustomName: anElement name) not ]
]

{ #category : 'testing - controls' }
HTML5ElementState >> isDisabled: anElement [

	^ search controls isDisabled: anElement
]

{ #category : 'private' }
HTML5ElementState >> isEditable: anElement [

	^ search
		  inheritedAt: #editable
		  of: anElement
		  default: false
		  do: [ :each |
				  each isHTML ifTrue: [
						  (each attributeAt: 'contenteditable') ifNotNil: [ :value |
								  (#( '' 'true' 'plaintext-only' ) includes: (HTML5Characters lowercase: value))
									  ifTrue: [ true ]
									  ifFalse: [ (HTML5Characters lowercase: value) = 'false' ifTrue: [ false ] ] ] ] ]
]

{ #category : 'testing - tree' }
HTML5ElementState >> isEmpty: anElement [
	"White space is content here. The draft of Selectors 4 wants to change that, but browsers have not."

	anElement childrenDo: [ :each | (each isElement or: [ each isText and: [ each data isNotEmpty ] ]) ifTrue: [ ^ false ] ].
	^ true
]

{ #category : 'testing - controls' }
HTML5ElementState >> isEnabled: anElement [

	^ (search controls canBeDisabled: anElement) and: [ (search controls isDisabled: anElement) not ]
]

{ #category : 'testing - tree' }
HTML5ElementState >> isFirstChild: anElement [

	^ (search elementBefore: anElement) isNil
]

{ #category : 'testing - tree' }
HTML5ElementState >> isFirstOfType: anElement [

	^ ((search positionsAt: #'nth-of-type') positionOf: anElement) = 1
]

{ #category : 'testing' }
HTML5ElementState >> isHeading: anElement [

	^ search controls is: anElement oneOf: #( 'h1' 'h2' 'h3' 'h4' 'h5' 'h6' )
]

{ #category : 'testing - controls' }
HTML5ElementState >> isInRange: anElement [

	^ (search validation rangeResultFor: anElement) == #inRange
]

{ #category : 'testing - controls' }
HTML5ElementState >> isIndeterminate: anElement [

	(anElement isHTMLNamed: 'progress') ifTrue: [ ^ (anElement includesAttribute: 'value') not ].
	^ (search controls isInput: anElement ofType: 'radio') and: [ (search controls checkedRadioFor: anElement) isNil ]
]

{ #category : 'testing - controls' }
HTML5ElementState >> isInvalid: anElement [

	^ (search validation resultFor: anElement) == #invalid
]

{ #category : 'testing - tree' }
HTML5ElementState >> isLastChild: anElement [

	^ (search elementAfter: anElement) isNil
]

{ #category : 'testing - tree' }
HTML5ElementState >> isLastOfType: anElement [

	^ ((search positionsAt: #'nth-last-of-type') positionOf: anElement) = 1
]

{ #category : 'testing' }
HTML5ElementState >> isLink: anElement [
	"SVG has its own links. Which links were visited is a secret of the browser, so :link stands for all of them."

	anElement isHTML ifTrue: [
		^ ((anElement isNamed: 'a') or: [ anElement isNamed: 'area' ]) and: [ anElement includesAttribute: 'href' ] ].
	^ anElement isSVG and: [
		  (anElement isNamed: 'a') and: [ (anElement includesAttribute: 'href') or: [ anElement includesAttribute: 'xlink:href' ] ] ]
]

{ #category : 'testing - tree' }
HTML5ElementState >> isOnlyChild: anElement [

	^ (self isFirstChild: anElement) and: [ self isLastChild: anElement ]
]

{ #category : 'testing - tree' }
HTML5ElementState >> isOnlyOfType: anElement [

	^ (self isFirstOfType: anElement) and: [ self isLastOfType: anElement ]
]

{ #category : 'testing' }
HTML5ElementState >> isOpen: anElement [

	^ (search controls is: anElement oneOf: #( 'details' 'dialog' )) and: [ anElement includesAttribute: 'open' ]
]

{ #category : 'testing - controls' }
HTML5ElementState >> isOptional: anElement [

	^ (search controls canBeRequired: anElement) and: [ (anElement includesAttribute: 'required') not ]
]

{ #category : 'testing - controls' }
HTML5ElementState >> isOutOfRange: anElement [

	^ (search validation rangeResultFor: anElement) == #outOfRange
]

{ #category : 'testing - controls' }
HTML5ElementState >> isPlaceholderShown: anElement [

	^ search controls showsPlaceholder: anElement
]

{ #category : 'testing - controls' }
HTML5ElementState >> isReadOnly: anElement [

	^ anElement isHTML and: [ (self isReadWrite: anElement) not ]
]

{ #category : 'testing - controls' }
HTML5ElementState >> isReadWrite: anElement [

	(search controls is: anElement oneOf: #( 'input' 'textarea' )) ifTrue: [
		^ (search controls canBeReadOnly: anElement) and: [ search controls isMutable: anElement ] ].
	^ self isEditable: anElement
]

{ #category : 'testing - controls' }
HTML5ElementState >> isRequired: anElement [

	^ (search controls canBeRequired: anElement) and: [ anElement includesAttribute: 'required' ]
]

{ #category : 'testing - tree' }
HTML5ElementState >> isRoot: anElement [
	"It is the first element of a document. The top of another tree is no root."

	^ anElement parent isNotNil and: [ anElement parent isDocument ]
]

{ #category : 'testing - tree' }
HTML5ElementState >> isScope: anElement [

	^ anElement == search scope
]

{ #category : 'testing - controls' }
HTML5ElementState >> isUnchecked: anElement [
	"A radio button in a group where none is checked is neither checked nor unchecked."

	| controls |
	controls := search controls.
	(controls isInput: anElement ofType: 'radio') ifTrue: [
			| checked |
			checked := controls checkedRadioFor: anElement.
			^ checked isNotNil and: [ checked ~~ anElement ] ].
	^ ((controls isInput: anElement ofType: 'checkbox') or: [ anElement isHTMLNamed: 'option' ]) and: [
		  (controls isChecked: anElement) not ]
]

{ #category : 'testing - controls' }
HTML5ElementState >> isValid: anElement [

	^ (search validation resultFor: anElement) == #valid
]

{ #category : 'private' }
HTML5ElementState >> languageInContent: aString [

	| words |
	(aString includes: $,) ifTrue: [ ^ '' ].
	words := aString substrings: HTML5Characters whitespace.
	^ words ifEmpty: [ '' ] ifNotEmpty: [ words first ]
]

{ #category : 'accessing' }
HTML5ElementState >> languageOf: anElement [
	"Answer an empty text when the page does not say it."

	^ search
		  inheritedAt: #language
		  of: anElement
		  default: self pageLanguage
		  do: [ :each | self ownLanguageOf: each ]
]

{ #category : 'private' }
HTML5ElementState >> ownHeadingOffsetOf: anElement [

	anElement isHTML ifFalse: [ ^ 0 ].
	^ (search controls wholeNumberIn: (anElement attributeAt: 'headingoffset')) ifNil: [ 0 ]
]

{ #category : 'private' }
HTML5ElementState >> ownLanguageOf: anElement [
	"The attribute with the namespace of XML comes first. A shadow tree has the language of its host."

	| language |
	anElement attributesDo: [ :each |
			(each namespace == #xml and: [ each localName = 'lang' ]) ifTrue: [ ^ each value ].
			(each namespace isNil and: [ each name = 'lang' ]) ifTrue: [ language := each value ] ].
	(language isNotNil and: [ anElement isHTML or: [ anElement isSVG ] ]) ifTrue: [ ^ language ].
	^ (search hostOf: anElement) ifNotNil: [ :host | (HTML5SelectorSearch on: host) states languageOf: host ]
]

{ #category : 'private' }
HTML5ElementState >> pageLanguage [
	"Answer what the last meta element for it says."

	^ search memoAt: #pageLanguage ifAbsentPut: [
			  | language |
			  language := ''.
			  search root isDocument ifTrue: [
					  search root elementsDo: [ :each |
							  ((each isHTMLNamed: 'meta') and: [
								   (HTML5Characters lowercase: (each attributeAt: 'http-equiv' ifAbsent: [ '' ])) = 'content-language' ]) ifTrue: [
								  (self languageInContent: (each attributeAt: 'content' ifAbsent: [ '' ])) ifNotEmpty: [ :found | language := found ] ] ] ].
			  language ]
]

{ #category : 'initialization' }
HTML5ElementState >> search: aSearch [

	search := aSearch
]
