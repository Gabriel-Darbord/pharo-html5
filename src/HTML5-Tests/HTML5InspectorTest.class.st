"
I test the panes of the inspector.
"
Class {
	#name : 'HTML5InspectorTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Tests-Tools',
	#package : 'HTML5-Tests',
	#tag : 'Tools'
}

{ #category : 'tests' }
HTML5InspectorTest >> testHTML [

	self assert: ((HTML5Parser parseFragment: '<p>a') inspectorHTML: SpPresenter new) text equals: '<p>a</p>'
]

{ #category : 'tests' }
HTML5InspectorTest >> testLongText [

	self assert: (HTML5Text with: (String new: 100000 withAll: $a)) inspectorLabel size equals: 200
]

{ #category : 'tests' }
HTML5InspectorTest >> testParseErrors [

	| table |
	table := (HTML5Parser parse: 'a</b>') inspectorErrors: SpPresenter new.
	self
		assert:
		(table items collect: [ :each | table columns collect: [ :column | (column evaluation value: each) asString ] ] as: Array)
		equals: #( #( '1' '1' 'missing-doctype' ) #( '1' '2' 'unexpected-end-tag' ) ).
	table := (HTML5Parser parseFragment: 'a</b>') inspectorErrors: SpPresenter new.
	self assert: table items size equals: 1
]

{ #category : 'tests' }
HTML5InspectorTest >> testText [

	| page |
	page := HTML5Parser parse: '<ul><li>a <em>b</em></ul>'.
	self assert: (page inspectorText: SpPresenter new) text equals: '- a b'.
	self assert: (page inspectorMarkdown: SpPresenter new) text equals: '- a *b*'
]

{ #category : 'tests' }
HTML5InspectorTest >> testTree [

	| document tree body |
	document := HTML5Parser parse: '<!DOCTYPE html><body class=a>b<template><i></i></template>'.
	tree := document inspectorTree: SpPresenter new.
	self assert: tree roots asArray equals: { document }.
	self assert: ((tree children value: document) collect: tree display) equals: #( '<!DOCTYPE html>' '<html>' ).
	body := document body.
	self assert: (tree display value: body) equals: '<body class="a">'.
	self assert: ((tree children value: body) collect: tree display) equals: #( '''b''' '<template>' ).
	self assert: (tree children value: body lastChild) equals: { body lastChild content }.
	self assertEmpty: (tree children value: body firstChild)
]
