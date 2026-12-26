"
When a part of the page says its language, this must be one that the registry of IANA has. A part without any text does not count.
"
Class {
	#name : 'HTML5PartLanguageTagRule',
	#superclass : 'HTML5AccessibilityRule',
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5PartLanguageTagRule class >> criteria [

	^ #( '3.1.2' )
]

{ #category : 'accessing' }
HTML5PartLanguageTagRule class >> id [

	^ 'de46e4'
]

{ #category : 'accessing' }
HTML5PartLanguageTagRule class >> title [

	^ 'Element with lang attribute has valid language tag'
]

{ #category : 'checking' }
HTML5PartLanguageTagRule >> appliesTo: anAccessibleElement [

	| element |
	element := anAccessibleElement element.
	^ element isHTML and: [
		  (anAccessibleElement attributeAt: 'lang') isNotEmpty and: [
			  (self isInBody: element) and: [ self hasText: anAccessibleElement ] ] ]
]

{ #category : 'checking' }
HTML5PartLanguageTagRule >> checkElement: anAccessibleElement [

	self checkLanguageOf: anAccessibleElement
]

{ #category : 'private' }
HTML5PartLanguageTagRule >> hasOwnText: anAccessibleElement [

	((tree flat childrenOf: anAccessibleElement element) anySatisfy: [ :each |
		 each isText and: [ (self isWhite: each text) not and: [ (self styles isVisible: each) or: [ (tree isHidden: each) not ] ] ] ])
		ifTrue: [ ^ true ].
	^ anAccessibleElement isIncluded and: [
		  (self isWhite: anAccessibleElement name) not or: [ (self isWhite: anAccessibleElement description) not ] ]
]

{ #category : 'private' }
HTML5PartLanguageTagRule >> hasText: anAccessibleElement [
	"Is there a text whose language the element says? A part that says its own language is another matter."

	| waiting next |
	waiting := OrderedCollection with: anAccessibleElement element.
	[ waiting isEmpty ] whileFalse: [
			next := waiting removeLast.
			(self hasOwnText: (tree at: next)) ifTrue: [ ^ true ].
			(tree flat childrenOf: next) do: [ :each |
				(each isElement and: [ (each attributeAt: 'lang' ifAbsent: [ '' ]) isEmpty ]) ifTrue: [ waiting add: each ] ] ].
	^ false
]

{ #category : 'private' }
HTML5PartLanguageTagRule >> isInBody: anElement [
	"All of a part of a page is in its body."

	^ self pageElement isNil or: [
			  tree flat
				  inherited: #isInBody
				  of: anElement
				  default: false
				  do: [ :each | (each isHTMLNamed: 'body') ifTrue: [ true ] ] ]
]
