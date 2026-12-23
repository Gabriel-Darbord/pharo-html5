"
I parse HTML as the HTML Standard says, so I answer the tree that a browser builds, for any page. No text is too broken for me: I never signal an error for one. What was wrong is in the `parseErrors` of the result.

```smalltalk
| document |
document := HTML5Parser parse: '<p>One<p>Two <b>three'.
(document elementsNamed: 'p') size. ""2""
document body text. ""'OneTwo three'""
```

A part of a page parses as the content of an element, its context, because what a tag means depends on what is around it:

```smalltalk
(HTML5Parser parseFragment: '<td>1' in: 'tr') firstChild name. ""#td""
(HTML5Parser parseFragment: '<td>1' in: 'div') firstChild isText. ""true""
```

Take the links of a page, and a table as an array of rows:

```smalltalk
| page rows |
page := HTML5Parser parse: '<a href=/one>1</a> <a href=/two>2</a>
	<table><tr><th>City<th>People<tr><td>Oslo<td>700000<tr><td>Bergen<td>290000</table>'.
(page elementsNamed: 'a') collect: [ :each | each attributeAt: 'href' ]. ""#('/one' '/two')""
rows := (page firstElementNamed: 'table') elementsNamed: 'tr'.
rows collect: [ :row | row childElements collect: [ :cell | cell text ] ]. ""#(#('City' 'People') #('Oslo' '700000') #('Bergen' '290000'))""
```

For other settings make an instance. A browser runs scripts, and then the inside of `noscript` is text and not elements. That is also what I do; `isScripting: false` gives what a browser without scripts shows. I never run a script myself, and I load nothing.
"
Class {
	#name : 'HTML5Parser',
	#superclass : 'Object',
	#instVars : [
		'isScripting',
		'allowsShadowRoots'
	],
	#category : 'HTML5-Parsing',
	#package : 'HTML5',
	#tag : 'Parsing'
}

{ #category : 'parsing' }
HTML5Parser class >> parse: aString [
	"Answer the document."

	^ self new parse: aString
]

{ #category : 'parsing' }
HTML5Parser class >> parseFragment: aString [
	"Answer a fragment, for a text that can go anywhere: the context is a template element."

	^ self new parseFragment: aString
]

{ #category : 'parsing' }
HTML5Parser class >> parseFragment: aString in: aNameOrElement [
	"Answer a fragment for a text that goes into an element of HTML with this name, or into this element."

	^ self new parseFragment: aString in: aNameOrElement
]

{ #category : 'settings' }
HTML5Parser >> allowDeclarativeShadowRoots: aBoolean [
	"Make a shadow root of a template with the attribute shadowrootmode. A browser does so for a page that it opens. The default is not to, as for the parser that a script can use."

	allowsShadowRoots := aBoolean
]

{ #category : 'initialization' }
HTML5Parser >> initialize [

	super initialize.
	isScripting := true.
	allowsShadowRoots := false
]

{ #category : 'settings' }
HTML5Parser >> isScripting: aBoolean [
	"Parse for a browser that runs scripts, or for one that does not. Only noscript depends on it."

	isScripting := aBoolean
]

{ #category : 'private' }
HTML5Parser >> newBuilder [

	^ HTML5TreeBuilder new
		  isScripting: isScripting;
		  allowsShadowRoots: allowsShadowRoots;
		  yourself
]

{ #category : 'parsing' }
HTML5Parser >> parse: aString [

	| builder tokenizer |
	builder := self newBuilder.
	tokenizer := HTML5Tokenizer on: aString sink: builder.
	builder tokenizer: tokenizer.
	tokenizer run.
	^ builder document
		  errorLog: tokenizer errors;
		  yourself
]

{ #category : 'parsing' }
HTML5Parser >> parseFragment: aString [

	^ self parseFragment: aString in: 'template'
]

{ #category : 'parsing' }
HTML5Parser >> parseFragment: aString in: aNameOrElement [

	| builder tokenizer fragment element |
	element := aNameOrElement isString
		           ifTrue: [
				           HTML5Element new
					           name: (HTML5NameTable default nameFor: aNameOrElement) namespace: #html attributes: nil;
					           yourself ]
		           ifFalse: [ aNameOrElement ].
	builder := self newBuilder.
	tokenizer := HTML5Tokenizer on: aString sink: builder.
	builder tokenizer: tokenizer.
	element document ifNotNil: [ :document | builder document quirksMode: document quirksMode ].
	fragment := builder parseFragmentIn: element.
	tokenizer run.
	^ fragment
		  errorLog: tokenizer errors;
		  yourself
]
