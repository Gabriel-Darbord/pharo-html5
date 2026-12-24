"
I am the pane of the inspector where you write a CSS selector and see the elements that it finds in a node. I search again at each change of the text. While the text is not a selector, I say where the error is.

```smalltalk
| page pane |
page := HTML5Parser parse: '<ul><li>1<li>2</ul>'.
pane := HTML5SelectorPresenter on: page.
pane selectorField text: 'li + li'.
pane stateLabel label. ""'1 element'""
pane elementList items collect: [ :each | each text ]. ""#('2')""
```

A double click on an element opens it.
"
Class {
	#name : 'HTML5SelectorPresenter',
	#superclass : 'SpPresenterWithModel',
	#instVars : [
		'selectorField',
		'stateLabel',
		'elementList'
	],
	#category : 'HTML5-Inspector',
	#package : 'HTML5-Inspector'
}

{ #category : 'layout' }
HTML5SelectorPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 5;
		  add: selectorField expand: false;
		  add: stateLabel expand: false;
		  add: elementList;
		  yourself
]

{ #category : 'accessing' }
HTML5SelectorPresenter >> elementList [

	^ elementList
]

{ #category : 'initialization' }
HTML5SelectorPresenter >> initializePresenters [

	selectorField := self newTextInput
		                 placeholder: 'CSS selector, such as table > tbody tr:first-child';
		                 whenTextChangedDo: [ :text | self search: text ];
		                 yourself.
	stateLabel := self newLabel.
	elementList := self newList
		               display: [ :each | each inspectorLabel ];
		               whenActivatedDo: [ :selection | selection selectedItem inspect ];
		               yourself
]

{ #category : 'initialization' }
HTML5SelectorPresenter >> modelChanged [

	selectorField ifNotNil: [ self search: selectorField text ]
]

{ #category : 'private' }
HTML5SelectorPresenter >> search: aString [

	| found |
	aString trimBoth ifEmpty: [ ^ self show: #(  ) state: '' ].
	found := [ self model querySelectorAll: aString ]
		         on: HTML5SelectorError
		         do: [ :error | ^ self show: #(  ) state: error messageText ].
	self show: found state: (found size = 1
			 ifTrue: [ '1 element' ]
			 ifFalse: [ found size asString , ' elements' ])
]

{ #category : 'accessing' }
HTML5SelectorPresenter >> selectorField [

	^ selectorField
]

{ #category : 'private' }
HTML5SelectorPresenter >> show: aCollection state: aString [

	elementList items: aCollection.
	stateLabel label: aString
]

{ #category : 'accessing' }
HTML5SelectorPresenter >> stateLabel [
	"It says how many elements there are, or what is wrong in the text."

	^ stateLabel
]
