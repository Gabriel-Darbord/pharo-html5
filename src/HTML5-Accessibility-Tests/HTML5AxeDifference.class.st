"
I am one difference between this library and axe-core: on one element of one page, both say something else.

- kind is #fault, #role, #name or #hidden.
- ours is what this library says, and theirs is what axe-core says. For #fault these are the rules that failed, for #hidden whether the element is hidden from a screen reader.
- isDoubt is true when one of the two finds a fault, and the other one says that it cannot tell.

An HTML5AxeExplanation says why there is a difference. See HTML5AxeComparison.
"
Class {
	#name : 'HTML5AxeDifference',
	#superclass : 'Object',
	#instVars : [
		'page',
		'kind',
		'element',
		'ours',
		'theirs',
		'isDoubt'
	],
	#category : 'HTML5-Accessibility-Tests-Suites',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Suites'
}

{ #category : 'accessing' }
HTML5AxeDifference >> element [
	"Answer the element as this library gives it to a screen reader."

	^ element
]

{ #category : 'initialization' }
HTML5AxeDifference >> initialize [

	super initialize.
	isDoubt := false
]

{ #category : 'accessing' }
HTML5AxeDifference >> isDoubt [
	"Answer whether one of the two says that it cannot tell."

	^ isDoubt
]

{ #category : 'accessing' }
HTML5AxeDifference >> isDoubt: aBoolean [

	isDoubt := aBoolean
]

{ #category : 'accessing' }
HTML5AxeDifference >> kind [

	^ kind
]

{ #category : 'accessing' }
HTML5AxeDifference >> ours [
	"Answer the role or the name. For a fault, answer the ids of the rules of the W3C that failed here."

	^ ours
]

{ #category : 'accessing' }
HTML5AxeDifference >> page [
	"Answer the rule and the id of a case, or the file of a real page."

	^ page
]

{ #category : 'initialization' }
HTML5AxeDifference >> page: aKey element: anAccessibleElement kind: aSymbol ours: anObject theirs: anotherObject [

	page := aKey.
	element := anAccessibleElement.
	kind := aSymbol.
	ours := anObject.
	theirs := anotherObject
]

{ #category : 'printing' }
HTML5AxeDifference >> printOn: aStream [

	aStream << ('{1} in {2}, {3} at {4}: {5}, and axe-core {6}' format: {
			 kind.
			 page.
			 (element element printString contractTo: 120).
			 (element tree selectorOf: element element).
			 ours printString.
			 theirs printString })
]

{ #category : 'accessing' }
HTML5AxeDifference >> theirs [
	"Answer the role or the name. For a fault, answer the ids of the rules of axe-core that failed."

	^ theirs
]
