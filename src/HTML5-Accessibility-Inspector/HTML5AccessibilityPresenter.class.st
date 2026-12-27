"
I am the pane of the inspector that shows what is wrong in a page. My model is a collection of HTML5AccessibilityResult. A table has them all. For the one that is selected, I show the reason and what to change, and I select its element in the tree of the page.

```smalltalk
| page pane |
page := HTML5Parser parse: '<html lang=en><title>Shop</title><h1>Shop</h1><img src=cart.png>'.
pane := HTML5AccessibilityPresenter on: page accessibilityFaults.
pane stateLabel label. ""'1 fault'""
pane pageTree selectedItem. ""<img src=""""cart.png"""">""
```

A double click on a row or on a node opens the element.
"
Class {
	#name : 'HTML5AccessibilityPresenter',
	#superclass : 'SpPresenterWithModel',
	#instVars : [
		'resultTable',
		'detailsText',
		'pageTree',
		'stateLabel'
	],
	#category : 'HTML5-Accessibility-Inspector',
	#package : 'HTML5-Accessibility-Inspector'
}

{ #category : 'private' }
HTML5AccessibilityPresenter >> count: anInteger of: aKind [
	"The other kinds are no names of things."

	| isPlural |
	isPlural := anInteger > 1 and: [ #( 'fault' 'doubt' ) includes: aKind ].
	^ '{1} {2}{3}' format: {
			  anInteger.
			  aKind.
			  (isPlural
				   ifTrue: [ 's' ]
				   ifFalse: [ '' ]) }
]

{ #category : 'layout' }
HTML5AccessibilityPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 5;
		  add: stateLabel expand: false;
		  add: (SpPanedLayout newTopToBottom
				   add: resultTable;
				   add: (SpPanedLayout newLeftToRight
						    add: pageTree;
						    add: detailsText;
						    yourself);
				   yourself);
		  yourself
]

{ #category : 'private' }
HTML5AccessibilityPresenter >> detailsOf: aResult [

	^ String streamContents: [ :stream |
			  aResult writeTextOn: stream.
			  aResult accessibleElement ifNotNil: [ :found |
					  stream
						  cr;
						  tab.
					  stream << ('Role: {1}. Name: {2}.' format: {
							   (found role ifNil: [ 'none' ]).
							   found name printString }) ].
			  stream
				  cr;
				  tab;
				  << aResult rule address ]
]

{ #category : 'accessing' }
HTML5AccessibilityPresenter >> detailsText [

	^ detailsText
]

{ #category : 'initialization' }
HTML5AccessibilityPresenter >> initializePresenters [

	stateLabel := self newLabel.
	resultTable := self newTable
		               addColumn: (SpStringTableColumn title: 'Result' evaluated: [ :each | self kindOf: each ]) beNotExpandable;
		               addColumn: (SpStringTableColumn title: 'Element' evaluated: [ :each | each selector ]);
		               addColumn: (SpStringTableColumn title: 'Reason' evaluated: [ :each | each reason ]);
		               addColumn: (SpStringTableColumn title: 'Rule' evaluated: [ :each | each rule title ]);
		               whenSelectionChangedDo: [ :selection | self show: selection selectedItem ];
		               whenActivatedDo: [ :selection | selection selectedItem element inspect ];
		               yourself.
	detailsText := self newText
		               beNotEditable;
		               yourself.
	pageTree := self newTree
		            display: [ :each | each inspectorLabel ];
		            children: [ :each | each inspectorChildren ];
		            whenActivatedDo: [ :selection | selection selectedItem inspect ];
		            yourself
]

{ #category : 'private' }
HTML5AccessibilityPresenter >> kindOf: aResult [

	aResult isAccepted ifTrue: [ ^ 'accepted' ].
	aResult isFailed ifTrue: [ ^ 'fault' ].
	^ aResult isCannotTell
		  ifTrue: [ 'doubt' ]
		  ifFalse: [ aResult outcome asString ]
]

{ #category : 'initialization' }
HTML5AccessibilityPresenter >> modelChanged [

	resultTable ifNil: [ ^ self ].
	stateLabel label: self stateText.
	resultTable items: self model asArray.
	self model ifEmpty: [ ^ self show: nil ].
	resultTable selectIndex: 1
]

{ #category : 'accessing' }
HTML5AccessibilityPresenter >> pageTree [

	^ pageTree
]

{ #category : 'accessing' }
HTML5AccessibilityPresenter >> resultTable [

	^ resultTable
]

{ #category : 'private' }
HTML5AccessibilityPresenter >> show: aResult [
	"Without a result, or without an element, there is nothing to show in the tree."

	detailsText text: (aResult ifNil: [ '' ] ifNotNil: [ self detailsOf: aResult ]).
	(aResult ifNotNil: [ aResult element ]) ifNil: [ ^ pageTree roots: #(  ) ] ifNotNil: [ :element | self showElement: element ]
]

{ #category : 'private' }
HTML5AccessibilityPresenter >> showElement: anElement [
	"The path goes through the shadow trees, as the tree shows them. Spec scrolls only when the pane is open, and then selects at that time too: I select before it, for those who ask earlier."

	| path node |
	path := OrderedCollection new.
	node := anElement.
	[ node inspectorOwner isNil ] whileFalse: [
			path addFirst: (node inspectorOwner inspectorChildren identityIndexOf: node).
			node := node inspectorOwner ].
	path addFirst: 1.
	(pageTree roots size = 1 and: [ pageTree roots first == node ]) ifFalse: [ pageTree roots: { node } ].
	pageTree
		expandPath: path asArray;
		selectPath: path asArray;
		selectPath: path asArray scrollToSelection: true
]

{ #category : 'accessing' }
HTML5AccessibilityPresenter >> stateLabel [

	^ stateLabel
]

{ #category : 'private' }
HTML5AccessibilityPresenter >> stateText [
	"Say how many of each kind there are, in the order of the table."

	| kinds |
	self model ifEmpty: [ ^ 'No rule found a fault. This does not prove that the page is accessible.' ].
	kinds := self model collect: [ :each | self kindOf: each ] as: OrderedCollection.
	^ ', ' join: (kinds copy removeDuplicates collect: [ :each | self count: (kinds occurrencesOf: each) of: each ])
]
