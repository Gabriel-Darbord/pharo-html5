"
I test that an explanation of a difference with axe-core takes only the differences that its statement speaks of. A new difference of the same rule must stay without an explanation, so that somebody looks at it.

I need no answers of axe-core: each test writes the difference itself.
"
Class {
	#name : 'HTML5AxeExplanationTest',
	#superclass : 'HTML5AccessibilityTestCase',
	#category : 'HTML5-Accessibility-Tests-Suites',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Suites'
}

{ #category : 'private' }
HTML5AxeExplanationTest >> assert: aPage ours: someIds theirs: someNames selector: aSelector [
	"The selector names the explanation. It is nil when there must be none."

	| found |
	found := HTML5AxeExplanation for: (self faultIn: aPage ours: someIds theirs: someNames).
	self
		assert: aPage -> (found ifNotNil: [ found statement ])
		equals: aPage -> (aSelector ifNotNil: [ (HTML5AxeExplanation perform: aSelector) statement ])
]

{ #category : 'private' }
HTML5AxeExplanationTest >> faultIn: aPage ours: someIds theirs: someNames [
	"Answer the difference about the marked element."

	^ HTML5AxeDifference new
		  page: 'a page'
		  element: (self nodeIn: aPage)
		  kind: #fault
		  ours: someIds
		  theirs: someNames;
		  yourself
]

{ #category : 'tests' }
HTML5AxeExplanationTest >> testDoubts [

	| difference |
	difference := self faultIn: '<a href=/ aria-label=b data-test>a</a>' ours: #( '2ee8b8' ) theirs: #(  ).
	self assert: (HTML5AxeExplanation for: difference) isNil.
	difference isDoubt: true.
	self deny: (HTML5AxeExplanation for: difference) isNil.
	difference := self faultIn: '<a href=/ data-test></a>' ours: #( 'c487ae' ) theirs: #(  ).
	difference isDoubt: true.
	self assert: (HTML5AxeExplanation for: difference) isNil
]

{ #category : 'tests' }
HTML5AxeExplanationTest >> testFields [

	self
		assert: '<div role=menuitemcheckbox><input type=checkbox data-test></div>'
		ours: #(  )
		theirs: #( 'label' )
		selector: #faultOfFieldInWidget.
	self
		assert: '<label for=a hidden>A</label><input id=a data-test>'
		ours: #(  )
		theirs: #( 'label' )
		selector: #faultOfHiddenLabel.
	self
		assert: '<input data-test>'
		ours: #(  )
		theirs: #( 'label' )
		selector: nil.
	self
		assert: '<input id=a><input id=a data-test>'
		ours: #( 'e086e5' )
		theirs: #(  )
		selector: #faultOfFieldName.
	self
		assert: '<input id=a data-test>'
		ours: #( 'e086e5' )
		theirs: #(  )
		selector: nil
]

{ #category : 'tests' }
HTML5AxeExplanationTest >> testInvalidValues [

	self
		assert: '<div role=combobox aria-expanded=undefined data-test>'
		ours: #(  )
		theirs: #( 'aria-valid-attr-value' )
		selector: #faultOfUndefinedValue.
	self
		assert: '<div role=list aria-owns="a b" data-test></div><p id=a>'
		ours: #(  )
		theirs: #( 'aria-valid-attr-value' )
		selector: #faultOfReference.
	#( '<div role=list aria-owns=a data-test></div><p id=a>' '<div role=checkbox aria-checked=maybe data-test>'
	   '<div role=combobox aria-expanded=yes data-test>' ) do: [ :each |
			self
				assert: each
				ours: #(  )
				theirs: #( 'aria-valid-attr-value' )
				selector: nil ]
]

{ #category : 'tests' }
HTML5AxeExplanationTest >> testOtherAttributes [

	self
		assert: '<label aria-label=a data-test>'
		ours: #(  )
		theirs: #( 'aria-prohibited-attr' )
		selector: #faultOfProhibitedName.
	self
		assert: '<p aria-label=a data-test>'
		ours: #(  )
		theirs: #( 'aria-prohibited-attr' )
		selector: nil.
	self
		assert: '<nav aria-expanded=true data-test>'
		ours: #( '5c01ea' )
		theirs: #(  )
		selector: #faultOfAttributeForRole.
	self
		assert: '<nav aria-checked=true data-test>'
		ours: #( '5c01ea' )
		theirs: #(  )
		selector: nil
]

{ #category : 'tests' }
HTML5AxeExplanationTest >> testParents [

	self
		assert: '<div role=list><div aria-live=polite><div role=listitem data-test>'
		ours: #( 'ff89c9' )
		theirs: #(  )
		selector: #faultOfParentInLiveElement.
	self
		assert: '<p><b role=listitem data-test>'
		ours: #( 'ff89c9' )
		theirs: #(  )
		selector: nil.
	self
		assert: '<li role=listitem data-test>'
		ours: #(  )
		theirs: #( 'aria-required-parent' )
		selector: #faultOfParentRole.
	self
		assert: '<div role=listitem data-test>'
		ours: #(  )
		theirs: #( 'aria-required-parent' )
		selector: nil.
	self
		assert: '<ul data-test><p>'
		ours: #( 'bc4a75' )
		theirs: #(  )
		selector: #faultOfListWithoutItems.
	self
		assert: '<div role=list data-test><p>'
		ours: #( 'bc4a75' )
		theirs: #(  )
		selector: nil
]
