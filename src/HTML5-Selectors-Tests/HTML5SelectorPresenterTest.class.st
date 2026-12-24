"
I test the pane of the inspector for a selector.
"
Class {
	#name : 'HTML5SelectorPresenterTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Selectors-Tests-Units',
	#package : 'HTML5-Selectors-Tests',
	#tag : 'Units'
}

{ #category : 'tests' }
HTML5SelectorPresenterTest >> testError [

	| pane |
	pane := (HTML5Parser parse: '<p>1') inspectorSelector: SpPresenter new.
	pane selectorField text: 'p'.
	pane selectorField text: 'p > .'.
	self assertEmpty: pane elementList items.
	self assert: pane stateLabel label equals: 'Expected a name at 6 in ''p > .'''
]

{ #category : 'tests' }
HTML5SelectorPresenterTest >> testNodes [
	"A fragment and an element have the pane too."

	#( #body #firstChild ) do: [ :each |
			| node pane |
			node := each = #body
				        ifTrue: [ (HTML5Parser parse: '<i></i>') body ]
				        ifFalse: [ HTML5Parser parseFragment: '<i></i>' ].
			pane := node inspectorSelector: SpPresenter new.
			pane selectorField text: 'i'.
			self assert: pane elementList items size equals: 1 ]
]

{ #category : 'tests' }
HTML5SelectorPresenterTest >> testSearch [

	| pane |
	pane := (HTML5Parser parse: '<p>1<p>2') inspectorSelector: SpPresenter new.
	self assertEmpty: pane elementList items.
	pane selectorField text: 'p'.
	self assert: pane stateLabel label equals: '2 elements'.
	self assert: (pane elementList items collect: [ :each | each text ] as: Array) equals: #( '1' '2' ).
	self assert: (pane elementList display value: pane elementList items first) equals: '<p>'.
	pane selectorField text: 'p + p'.
	self assert: pane stateLabel label equals: '1 element'.
	pane selectorField text: ''.
	self assertEmpty: pane stateLabel label.
	self assertEmpty: pane elementList items
]
