"
I am the parent of the rules. Each class of mine is one rule of the W3C, with its id, its title and its criteria: https://www.w3.org/WAI/standards-guidelines/act/rules/

An instance checks one page. It looks for the elements that the rule is about, and says of each whether it passes, fails, or whether the page alone cannot decide.

To write a rule of your own, make a subclass with the messages `id`, `title` and `criteria` on the class side, and `appliesTo:` and `checkElement:` on the instance side. An HTML5AccessibilityCheck uses all rules that have no subclass.

```smalltalk
| page |
page := HTML5Parser parse: '<button></button>'.
((HTML5ButtonNameRule checkTree: (HTML5AccessibilityTree on: page)) collect: [ :each | each outcome ]) ""#(#failed)""
```
"
Class {
	#name : 'HTML5AccessibilityRule',
	#superclass : 'Object',
	#instVars : [
		'tree',
		'results'
	],
	#category : 'HTML5-Accessibility-Rules',
	#package : 'HTML5-Accessibility',
	#tag : 'Rules'
}

{ #category : 'accessing' }
HTML5AccessibilityRule class >> address [
	"Answer the page of the W3C about me."

	^ 'https://www.w3.org/WAI/standards-guidelines/act/rules/' , self id , '/'
]

{ #category : 'accessing' }
HTML5AccessibilityRule class >> allRules [
	"Answer the classes of all rules, in the order of their titles."

	^ (self allSubclasses reject: [ :each | each hasSubclasses ]) sort: [ :a :b | a title <= b title ]
]

{ #category : 'instance creation' }
HTML5AccessibilityRule class >> checkTree: aTree [
	"Answer the results for a page. There is always one."

	^ self new checkTree: aTree
]

{ #category : 'accessing' }
HTML5AccessibilityRule class >> criteria [
	"Answer the numbers of the success criteria of WCAG that an element breaks when it fails. Some rules have none: they ask for something that a standard says, but that WCAG does not ask for itself."

	^ #(  )
]

{ #category : 'accessing' }
HTML5AccessibilityRule class >> id [

	^ self subclassResponsibility
]

{ #category : 'testing' }
HTML5AccessibilityRule class >> readsStyles [
	"Can a style sheet change what I say of an element, for example because it hides the element? A rule that looks only at what is in the page answers false."

	^ true
]

{ #category : 'accessing' }
HTML5AccessibilityRule class >> ruleWithId: aString [
	"Answer nil when there is none."

	^ self allRules detect: [ :each | each id = aString ] ifNone: [ nil ]
]

{ #category : 'accessing' }
HTML5AccessibilityRule class >> standard [
	"Answer the standard that asks for what I check."

	^ self criteria isEmpty
		  ifTrue: [ 'WAI-ARIA' ]
		  ifFalse: [ 'WCAG ' , (', ' join: self criteria) ]
]

{ #category : 'accessing' }
HTML5AccessibilityRule class >> title [

	^ self subclassResponsibility
]

{ #category : 'answering' }
HTML5AccessibilityRule >> add: anOutcome of: anAccessibleElement because: aReason advice: anAdvice [

	results add: (HTML5AccessibilityResult
			 rule: self class
			 element: anAccessibleElement
			 outcome: anOutcome
			 reason: aReason
			 advice: anAdvice)
]

{ #category : 'checking' }
HTML5AccessibilityRule >> appliesTo: anAccessibleElement [

	^ self subclassResponsibility
]

{ #category : 'checking' }
HTML5AccessibilityRule >> check [
	"I look at each element. A rule about the whole page has another way."

	tree elements do: [ :each | (self appliesTo: each) ifTrue: [ self checkElement: each ] ]
]

{ #category : 'checking' }
HTML5AccessibilityRule >> checkElement: anAccessibleElement [

	^ self subclassResponsibility
]

{ #category : 'private' }
HTML5AccessibilityRule >> checkLanguageOf: anAccessibleElement [
	"Two rules ask for it: one for the page, one for its parts."

	| language |
	language := anAccessibleElement attributeAt: 'lang'.
	(HTML5LanguageTag on: language) hasKnownLanguage
		ifTrue: [ self pass: anAccessibleElement because: ('The language {1} is known.' format: { language }) ]
		ifFalse: [
				self
					fail: anAccessibleElement
					because: ('There is no language {1}.' format: { language })
					advice: 'Write the short name of the language, such as en, fr or de.' ]
]

{ #category : 'checking' }
HTML5AccessibilityRule >> checkTree: aTree [
	"When the styles have something that they cannot compute, I check the page again with their guesses. A fault that is not there each time is a doubt. The words of its reason can differ, because they can have a name or a role that the styles change."

	| found |
	found := self resultsIn: aTree.
	(self class readsStyles and: [ self isUnsure and: [ found anySatisfy: [ :each | each isFailed ] ] ]) ifFalse: [ ^ found ].
	aTree otherReadings do: [ :each |
			| faults |
			faults := self class new faultsIn: each.
			found do: [ :result |
					(result isFailed and: [ ((faults at: result element ifAbsent: [ #(  ) ]) includes: result attribute) not ]) ifTrue: [
						result becomeDoubtBecause: 'A part of the styles that I cannot compute can change this.' ] ] ].
	^ found
]

{ #category : 'private' }
HTML5AccessibilityRule >> doesPart: anElement satisfy: aBlock [
	"Look at the element and at all nodes in it, in the order of the page. A page can be very deep, so I use no recursion."

	| waiting node |
	waiting := OrderedCollection with: anElement.
	[ waiting isEmpty ] whileFalse: [
			node := waiting removeFirst.
			(aBlock value: node) ifTrue: [ ^ true ].
			node isElement ifTrue: [ waiting addAllFirst: (tree flat childrenOf: node) ] ].
	^ false
]

{ #category : 'answering' }
HTML5AccessibilityRule >> doubt: anAccessibleElement because: aReason advice: anAdvice [
	"The page alone cannot decide. The advice says what a person must look at."

	self
		add: #cannotTell
		of: anAccessibleElement
		because: aReason
		advice: anAdvice
]

{ #category : 'answering' }
HTML5AccessibilityRule >> fail: anAccessibleElement because: aReason advice: anAdvice [
	"A style sheet that nobody gave me can hide the element or give it a text. Then the page alone cannot decide."

	(self class readsStyles and: [ self hasStyles not ]) ifTrue: [
			self doubt: anAccessibleElement because: aReason , ' A style sheet that I did not read can change this.' advice: anAdvice.
			^ results last waitForSheet ].
	self
		add: #failed
		of: anAccessibleElement
		because: aReason
		advice: anAdvice
]

{ #category : 'private' }
HTML5AccessibilityRule >> faultsIn: aTree [
	"Answer for each element with a fault the attributes that the faults are about, or nil for the element itself."

	| faults |
	faults := IdentityDictionary new.
	(self resultsIn: aTree)
		select: [ :each | each isFailed ]
		thenDo: [ :each | (faults at: each element ifAbsentPut: [ OrderedCollection new ]) add: each attribute ].
	^ faults
]

{ #category : 'testing' }
HTML5AccessibilityRule >> hasStyles [
	"Do I have all style sheets that can change what I say?"

	^ self styles isComplete
]

{ #category : 'private' }
HTML5AccessibilityRule >> hasVisibleText: anElement [

	^ self
		  doesPart: anElement
		  satisfy: [ :node | node isText and: [ (self isWhite: node text) not and: [ self styles isVisible: node ] ] ]
]

{ #category : 'private' }
HTML5AccessibilityRule >> isBlank: aString [

	^ aString allSatisfy: [ :each | HTML5Characters whitespace includes: each ]
]

{ #category : 'private' }
HTML5AccessibilityRule >> isHTMLorSVG: anAccessibleElement [

	^ anAccessibleElement element isHTML or: [ anAccessibleElement element isSVG ]
]

{ #category : 'private' }
HTML5AccessibilityRule >> isPicture: anElement [
	"Does a browser draw something for the element itself?"

	anElement isSVG ifTrue: [ ^ anElement isNamed: 'svg' ].
	^ anElement isHTML and: [
			  #( 'audio' 'button' 'canvas' 'embed' 'hr' 'iframe' 'img' 'input' 'meter' 'object' 'progress' 'select' 'textarea' 'video' )
				  includes: anElement name ]
]

{ #category : 'testing' }
HTML5AccessibilityRule >> isUnsure [
	"Did the styles come to something that they cannot compute?"

	^ self styles isUnsure
]

{ #category : 'private' }
HTML5AccessibilityRule >> isWhite: aString [
	"All white space of Unicode counts, not only that of HTML."

	^ aString allSatisfy: [ :each | each isSeparator or: [ Unicode isSpaceSeparator: each ] ]
]

{ #category : 'private' }
HTML5AccessibilityRule >> pageElement [
	"Answer the element html of a whole page, or nil. A part of a page has none."

	| root |
	root := tree flat root.
	^ (root isDocument and: [ root rootElement isNotNil and: [ root rootElement isHTMLNamed: 'html' ] ]) ifTrue: [
		  tree at: root rootElement ]
]

{ #category : 'answering' }
HTML5AccessibilityRule >> pass: anAccessibleElement because: aString [

	self
		add: #passed
		of: anAccessibleElement
		because: aString
		advice: ''
]

{ #category : 'private' }
HTML5AccessibilityRule >> resultsIn: aTree [
	"There is always one."

	tree := aTree.
	results := OrderedCollection new.
	self check.
	results ifEmpty: [
			self
				add: #inapplicable
				of: nil
				because: 'The page has nothing that this rule is about.'
				advice: '' ].
	^ results asArray
]

{ #category : 'private' }
HTML5AccessibilityRule >> roleTextOf: anAccessibleElement [
	"Answer the end of a sentence."

	^ (anAccessibleElement role isNil or: [ anAccessibleElement role = 'generic' ])
		  ifTrue: [ 'an element without a role' ]
		  ifFalse: [ 'the role ' , anAccessibleElement role ]
]

{ #category : 'private' }
HTML5AccessibilityRule >> showsSomething: anElement [
	"Is there anything in the element that a person can see? I do not count lines and colours."

	^ self doesPart: anElement satisfy: [ :node |
			  node isText
				  ifTrue: [ (self isWhite: node text) not and: [ self styles isVisible: node ] ]
				  ifFalse: [ node isElement and: [ (self isPicture: node) and: [ self styles isVisible: node ] ] ] ]
]

{ #category : 'private' }
HTML5AccessibilityRule >> styles [

	^ tree styles
]

{ #category : 'private' }
HTML5AccessibilityRule >> wordsIn: aString [

	^ aString substrings: HTML5Characters whitespace
]
