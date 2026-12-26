"
I test the panes of the inspector that show the accessibility faults of a page.
"
Class {
	#name : 'HTML5AccessibilityPresenterTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Accessibility-Tests-Checking',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Checking'
}

{ #category : 'tests' }
HTML5AccessibilityPresenterTest >> testColumns [

	| table |
	table := ((HTML5Parser parseFragment: '<button id=b></button>' in: 'body') inspectorAccessibility: SpPresenter new) resultTable.
	self assert: (table columns collect: [ :column | (column evaluation value: table items first) asString ] as: Array) equals: {
			'fault'.
			'#b'.
			table items first reason.
			HTML5ButtonNameRule title }
]

{ #category : 'tests' }
HTML5AccessibilityPresenterTest >> testElement [
	"The label of the field is outside of the form, and the rules see it. The fault outside of the form is not shown."

	| page |
	page := HTML5Parser parse:
		        '<html lang=en><title>a</title><label for=a>A</label><button></button><form><input id=a><input id=b></form>'.
	self
		assert: ((page firstElementNamed: 'form') inspectorAccessibilityResults collect: [ :each | each selector ])
		equals: #( '#b' ).
	self assertEmpty: (page querySelector: '#a') inspectorAccessibilityResults
]

{ #category : 'tests' }
HTML5AccessibilityPresenterTest >> testFaultShowsItsElement [
	"Select each row: the tree shows the element of it."

	| page pane |
	page := HTML5Parser parse: '<html lang=en><title>a</title><h1>a</h1><p><img src=a.png><button id=b></button>'.
	pane := page inspectorAccessibility: SpPresenter new.
	self assert: pane stateLabel label equals: '2 faults'.
	self assert: pane resultTable items size equals: 2.
	pane resultTable items doWithIndex: [ :each :index |
			pane resultTable selectIndex: index.
			self assert: pane pageTree selectedItem identicalTo: each element.
			self assert: (pane detailsText text includesSubstring: each reason).
			self assert: (pane detailsText text includesSubstring: each advice) ].
	self assert: pane pageTree roots asArray equals: { page }
]

{ #category : 'tests' }
HTML5AccessibilityPresenterTest >> testNoFaults [

	| pane |
	pane := (HTML5Parser parseFragment: '<p>a' in: 'body') inspectorAccessibility: SpPresenter new.
	self assertEmpty: pane resultTable items.
	self assertEmpty: pane detailsText text.
	self assert: (pane stateLabel label includesSubstring: 'does not prove')
]

{ #category : 'tests' }
HTML5AccessibilityPresenterTest >> testReport [

	| report pane |
	report := HTML5AccessibilityCheck new
		          accept: HTML5ButtonNameRule id at: '#b' because: 'It goes away.';
		          check: (HTML5Parser parseFragment: '<button id=b></button><button></button><button></button>' in: 'body').
	pane := report inspectorFaults: SpPresenter new.
	self assert: pane stateLabel label equals: '2 faults, 1 accepted'.
	self assert: (report inspectorText: SpPresenter new) text equals: report text
]

{ #category : 'tests' }
HTML5AccessibilityPresenterTest >> testResult [

	| result |
	result := (HTML5Parser parseFragment: '<p>a<p><button></button>' in: 'body') accessibilityFaults first.
	self assert: (result inspectorElement: SpPresenter new) pageTree selectedItem identicalTo: result element.
	"A result for the whole page has no element to show."
	result := (HTML5Parser parseFragment: '' in: 'body') accessibilityReport results first.
	self assertEmpty: (result inspectorElement: SpPresenter new) pageTree roots
]

{ #category : 'tests' }
HTML5AccessibilityPresenterTest >> testShadowTree [

	| page pane |
	page := HTML5Parser new
		        allowDeclarativeShadowRoots: true;
		        parse:
			        '<html lang=en><title>a</title><p>a</p><div><template shadowrootmode=open><p>b</p><button></button></template></div>'.
	pane := page inspectorAccessibility: SpPresenter new.
	self assert: pane pageTree selectedItem identicalTo: (page firstElementNamed: 'div') shadowRoot lastChild.
	self assert: (page firstElementNamed: 'div') shadowRoot inspectorAccessibilityResults size equals: 1
]
