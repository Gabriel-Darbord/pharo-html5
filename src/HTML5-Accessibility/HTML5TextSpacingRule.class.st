"
I am the parent of the rules about the space in a text. Some people need more of it, and give the browser their own style for it. A style attribute that is marked as important is stronger, so it must give enough space itself.

When I do not know the size of the font, I cannot tell. A style sheet that is missing can change this size, unless a style attribute fixes it too.
"
Class {
	#name : 'HTML5TextSpacingRule',
	#superclass : 'HTML5AccessibilityRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'checking' }
HTML5TextSpacingRule >> appliesTo: anAccessibleElement [
	"The declaration must be in an attribute style, it must be important, and it must win against the style sheets. An element without a declaration has the space of the element around it."

	| element source |
	element := anAccessibleElement element.
	(element isHTML and: [ self hasOwnVisibleText: element ]) ifFalse: [ ^ false ].
	source := self sourceFor: element.
	^ source isNotNil and: [ self styles isFixed: (self styles declarationOf: self property for: source) for: source ]
]

{ #category : 'checking' }
HTML5TextSpacingRule >> checkElement: anAccessibleElement [
	"The size of a font is rarely exact in a computer. Without all sheets, a space that is too small is a fault that waits for them. But a space that is wide enough can be too small with a sheet."

	| element share text source smallest isEnough |
	element := anAccessibleElement element.
	source := self sourceFor: element.
	text := (self styles declarationOf: self property for: source) keyword.
	smallest := self smallest.
	share := self shareOf: text from: source for: element.
	isEnough := share isNotNil and: [ share + 0.0001 >= smallest ].
	(share isNil or: [ (isEnough or: [ self styles isComplete ]) and: [ (self isFixed: text from: source for: element) not ] ])
		ifTrue: [
				^ self
					  doubt: anAccessibleElement
					  because: ('I do not know the size of the font, or cannot read the value {1}.' format: { text })
					  advice: ('Look at whether {1} is at least {2} times the size of the font.' format: {
								   self property.
								   smallest }) ].
	isEnough ifTrue: [ ^ self pass: anAccessibleElement because: 'The space is wide enough.' ].
	self
		fail: anAccessibleElement
		because: ('{1} is only {2} times the size of the font, and no reader can change it.' format: {
					 self property.
					 (share printShowingDecimalPlaces: 2) })
		advice: ('Remove !important, or make the space at least {1}em.' format: { smallest })
]

{ #category : 'private' }
HTML5TextSpacingRule >> hasOwnVisibleText: anElement [

	^ (tree flat childrenOf: anElement) anySatisfy: [ :each |
		  each isText and: [ (self isWhite: each text) not and: [ self styles isVisible: each ] ] ]
]

{ #category : 'private' }
HTML5TextSpacingRule >> isFixed: aString from: aSource for: anElement [
	"Is the space the same part of the size of the font with every style sheet?"

	| length |
	self styles hasAllSheets ifTrue: [ ^ true ].
	length := HTML5StyleLength on: aString.
	(length isNil or: [ length number = 0 ]) ifTrue: [ ^ true ].
	aSource == anElement ifFalse: [ ^ false ].
	length unit = 'em' ifTrue: [ ^ true ].
	^ (self styles hasFixedFontSize: anElement) and: [
		  length unit ~= 'rem' or: [ self styles hasFixedFontSize: (self styles topOf: anElement) ] ]
]

{ #category : 'private' }
HTML5TextSpacingRule >> property [

	^ self subclassResponsibility
]

{ #category : 'private' }
HTML5TextSpacingRule >> shareOf: aString from: aSource for: anElement [
	"Answer how many times the size of the font of the element the space is, or nil. The source has the declaration, and its font can have another size."

	| length size pixels |
	(#( 'normal' 'initial' ) includes: aString) ifTrue: [ ^ 0 ].
	length := (HTML5StyleLength on: aString) ifNil: [ ^ nil ].
	length number = 0 ifTrue: [ ^ 0 ].
	(length unit = 'em' and: [ aSource == anElement ]) ifTrue: [ ^ length number ].
	size := (self styles fontSizeOf: anElement) ifNil: [ ^ nil ].
	pixels := (self styles pixelsIn: length for: aSource) ifNil: [ ^ nil ].
	^ size > 0 ifTrue: [ pixels / size ]
]

{ #category : 'private' }
HTML5TextSpacingRule >> smallest [
	"Answer how many times the size of the font the space must be."

	^ self subclassResponsibility
]

{ #category : 'private' }
HTML5TextSpacingRule >> sourceFor: anElement [
	"Answer the element that says how wide the space is: this one, or the nearest around it. Answer nil when there is none."

	| found |
	found := tree flat
		         inherited: self property
		         of: anElement
		         default: #none
		         do: [ :each |
				         each isElement ifTrue: [
						         (self styles declarationOf: self property for: each) ifNotNil: [ :declaration |
							         (#( 'inherit' 'unset' 'revert' 'revert-layer' ) includes: declaration keyword) ifFalse: [ each ] ] ] ].
	^ found == #none ifFalse: [ found ]
]
