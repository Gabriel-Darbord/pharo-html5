"
When a person sees a text on a button or a link, its name must have the same words in the same order. Who speaks to the computer says what is to see.

I follow the algorithm of the rule: https://www.w3.org/WAI/standards-guidelines/act/rules/2ee8b8/ I leave out the last step of it that puts the text in another form of Unicode. When this could make a difference, I cannot tell. I cannot tell either when there is an abbreviation, and when the language writes no spaces. The font of a style sheet can show a picture for a word. So without the sheet I cannot tell, also when somebody says that it hides nothing.
"
Class {
	#name : 'HTML5VisibleLabelRule',
	#superclass : 'HTML5AccessibilityRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5VisibleLabelRule class >> criteria [

	^ #( '2.5.3' )
]

{ #category : 'accessing' }
HTML5VisibleLabelRule class >> id [

	^ '2ee8b8'
]

{ #category : 'accessing' }
HTML5VisibleLabelRule class >> title [

	^ 'Visible label is part of accessible name'
]

{ #category : 'private' }
HTML5VisibleLabelRule >> advice [

	^ 'Start the name with the words that a person sees, or remove aria-label and aria-labelledby.'
]

{ #category : 'checking' }
HTML5VisibleLabelRule >> appliesTo: anAccessibleElement [

	| element |
	element := anAccessibleElement element.
	^ (#( 'aria-label' 'aria-labelledby' ) anySatisfy: [ :each | element includesAttribute: each ]) and: [
			  anAccessibleElement isIncluded and: [
					  (anAccessibleElement roleObject ifNil: [ false ] ifNotNil: [ :role | role isWidget and: [ role takesNameFromContent ] ])
						  and: [ self hasVisibleText: element ] ] ]
]

{ #category : 'private' }
HTML5VisibleLabelRule >> canHold: aLabel in: aName [
	"Is there a text in the name that the styles cannot compute, and that can have the words that are missing? A number can have only words with a digit. So the words between those must be in the name."

	| name |
	(aName includes: HTML5Styles signForText) ifTrue: [ ^ true ].
	(aName includes: HTML5Styles signForNumber) ifFalse: [ ^ false ].
	name := self spokenWordsIn: (aName copyReplaceAll: (String with: HTML5Styles signForNumber) with: ' 0 ').
	^ ((self spokenWordsIn: aLabel) splitOn: [ :word | word anySatisfy: [ :each | each isDigit ] ]) allSatisfy: [ :words |
		  self words: words areIn: name ]
]

{ #category : 'checking' }
HTML5VisibleLabelRule >> checkElement: anAccessibleElement [

	| label name |
	label := self visibleTextOf: anAccessibleElement element.
	name := anAccessibleElement name.
	(self words: (self spokenWordsIn: label) areIn: (self spokenWordsIn: name)) ifTrue: [
		^ self pass: anAccessibleElement because: 'The name has the words that a person sees.' ].
	(self isUncertain: label in: name) ifTrue: [
			^ self
				  doubt: anAccessibleElement
				  because: ('A person sees "{1}", and the name is "{2}". I cannot tell whether these are the same words.' format: {
							   label trimBoth.
							   name })
				  advice: self advice ].
	self
		fail: anAccessibleElement
		because: ('A person sees "{1}", but the name is "{2}".' format: {
					 label trimBoth.
					 name })
		advice: self advice
]

{ #category : 'private' }
HTML5VisibleLabelRule >> hasAbbreviation: aString [
	"Is there a short word with a point, such as No. for number?"

	^ aString substrings anySatisfy: [ :each | (each size between: 2 and: 4) and: [ each last = $. ] ]
]

{ #category : 'private' }
HTML5VisibleLabelRule >> isPictureFont: aString [
	"Such a font shows a picture for a word or a letter."

	^ #( 'icon' 'awesome' 'symbol' 'glyph' ) anySatisfy: [ :each | aString asLowercase includesSubstring: each ]
]

{ #category : 'private' }
HTML5VisibleLabelRule >> isUncertain: aLabel in: aName [
	"When somebody says that the sheets that I did not read hide nothing, their fonts can still show a picture for a word."

	(self canHold: aLabel in: aName) ifTrue: [ ^ true ].
	^ (self styles isComplete and: [ self styles hasAllSheets not ]) or: [
			  (self hasAbbreviation: aLabel) or: [
					  {
						  aLabel.
						  aName } anySatisfy: [ :text | text anySatisfy: [ :each | self isUnclear: each ] ] ] ]
]

{ #category : 'private' }
HTML5VisibleLabelRule >> isUnclear: aCharacter [
	"Is this a letter of a writing without spaces, or a sign that Unicode can write in more than one way?"

	| code |
	code := aCharacter asInteger.
	^ #( #( 16r0300 16r036F ) #( 16r0E00 16r0EFF ) #( 16r1000 16r109F ) #( 16r1780 16r17FF ) #( 16r2E80 16r9FFF )
	     #( 16rF900 16rFFEF ) #( 16r20000 16r3FFFF ) ) anySatisfy: [ :each | code between: each first and: each last ]
]

{ #category : 'private' }
HTML5VisibleLabelRule >> partsOf: anElement [
	"Answer the nodes in the element, and between them the spaces that it brings itself."

	| children border |
	(anElement isHTMLNamed: 'br') ifTrue: [ ^ { String cr } ].
	(self styles isRendered: anElement) ifFalse: [ ^ #(  ) ].
	children := tree flat childrenOf: anElement.
	(self styles isInline: anElement) ifTrue: [ ^ children ].
	border := { (((self styles displayOf: anElement) beginsWith: 'inline')
		           ifTrue: [ '' ]
		           ifFalse: [ ' ' ]) }.
	^ border , children , border
]

{ #category : 'private' }
HTML5VisibleLabelRule >> spokenWordsIn: aString [
	"Answer the words in lowercase, without what stands in brackets and without the signs between the words. A single x is the sign to close something."

	| words |
	words := ((self withoutBrackets: aString) asLowercase collect: [ :each |
			          each isAlphaNumeric
				          ifTrue: [ each ]
				          ifFalse: [ Character space ] ]) substrings.
	^ words = #( 'x' )
		  ifTrue: [ #(  ) ]
		  ifFalse: [ words ]
]

{ #category : 'private' }
HTML5VisibleLabelRule >> visibleText: aText [
	"A text that has a place but that nobody can see is a space."

	(self styles isRendered: aText) ifFalse: [ ^ '' ].
	^ ((self styles isVisible: aText) and: [ (self isPictureFont: (self styles fontFamilyOf: aText)) not ])
		  ifTrue: [ aText text ]
		  ifFalse: [ ' ' ]
]

{ #category : 'private' }
HTML5VisibleLabelRule >> visibleTextOf: anElement [
	"Answer the text that a person sees, with spaces or line ends where the page has a new line or a new cell. A text waits in the list together with the nodes that come after it."

	^ String streamContents: [ :text |
			  | waiting |
			  waiting := OrderedCollection withAll: (tree flat childrenOf: anElement).
			  [ waiting isEmpty ] whileFalse: [
					  | next |
					  next := waiting removeFirst.
					  next isString
						  ifTrue: [ text nextPutAll: next ]
						  ifFalse: [
								  next isText ifTrue: [ text nextPutAll: (self visibleText: next) ].
								  next isElement ifTrue: [ waiting addAllFirst: (self partsOf: next) ] ] ] ]
]

{ #category : 'private' }
HTML5VisibleLabelRule >> withoutBrackets: aString [
	"A bracket that nobody closes is an ordinary sign."

	| opened kept |
	opened := OrderedCollection new.
	kept := aString copy.
	aString withIndexDo: [ :each :index |
			each = $( ifTrue: [ opened addLast: index ].
			(each = $) and: [ opened isNotEmpty ]) ifTrue: [
					| start |
					start := opened removeLast.
					opened ifEmpty: [ start to: index do: [ :place | kept at: place put: Character space ] ] ] ].
	^ kept
]

{ #category : 'private' }
HTML5VisibleLabelRule >> words: someWords areIn: otherWords [
	"Are they there without another word between them?"

	^ (0 to: otherWords size - someWords size) anySatisfy: [ :start |
		  (1 to: someWords size) allSatisfy: [ :index | (someWords at: index) = (otherWords at: start + index) ] ]
]
