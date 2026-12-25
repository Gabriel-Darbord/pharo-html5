"
I am a test of web-platform-tests for `innerText`: a piece of HTML and the text that a browser answers for it. The script `scripts/markdown/innertext.mjs` writes me into `tests/wpt-innertext/getter-tests.json`.

```smalltalk
HTML5InnerTextCase all size. ""276""
HTML5InnerTextCase all first html. ""'<div>abc'""
HTML5InnerTextCase all first innerText. ""'abc'""
```

I prepare the page as `getter.html` does, which is the page of these tests. It also gives some elements a text or a child with a script, because the parser would not put them there: I do the same for the classes `poke` and `poke-div`. A shadow root would change nothing here, so I leave it out.
"
Class {
	#name : 'HTML5InnerTextCase',
	#superclass : 'Object',
	#instVars : [
		'html',
		'expected',
		'message',
		'isInPicture'
	],
	#category : 'HTML5-Markdown-Tests-Suites',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Suites'
}

{ #category : 'accessing' }
HTML5InnerTextCase class >> all [
	"Answer all tests, in the order of their file."

	^ (STONJSON fromString: (HTML5Repository contentsAt: 'tests/wpt-innertext/getter-tests.json')) collect: [ :each |
			  self new
				  json: each;
				  yourself ]
]

{ #category : 'accessing' }
HTML5InnerTextCase >> expected [
	"Answer the text of a browser, or nil when the element has no innerText."

	^ expected
]

{ #category : 'accessing' }
HTML5InnerTextCase >> html [

	^ html
]

{ #category : 'accessing' }
HTML5InnerTextCase >> innerText [

	^ self target innerText
]

{ #category : 'testing' }
HTML5InnerTextCase >> isRight [

	^ self innerText = expected
]

{ #category : 'initialization' }
HTML5InnerTextCase >> json: aDictionary [

	html := aDictionary at: 'html'.
	expected := aDictionary at: 'expected'.
	message := aDictionary at: 'message'.
	isInPicture := aDictionary at: 'inPicture'
]

{ #category : 'accessing' }
HTML5InnerTextCase >> message [

	^ message
]

{ #category : 'private' }
HTML5InnerTextCase >> poke: aNode [

	(aNode elementsWithClass: 'poke') do: [ :each |
			each
				removeChildren;
				addChild: (HTML5Text with: 'abc') ].
	#( 'rp' 'optgroup' 'div' ) do: [ :name |
			(aNode elementsWithClass: 'poke-' , name) do: [ :each |
					| child |
					child := HTML5Element named: name.
					child addChild: (HTML5Text with: 'abc').
					each addChild: child ] ]
]

{ #category : 'printing' }
HTML5InnerTextCase >> printOn: aStream [

	aStream
		nextPutAll: message;
		nextPutAll: ' ';
		print: html
]

{ #category : 'accessing' }
HTML5InnerTextCase >> target [
	"Answer the element that the test asks for its text."

	| page container node |
	page := HTML5Parser parse: '<!DOCTYPE html><div id=container></div><svg id=svgContainer></svg>'.
	container := page elementById: (isInPicture
			              ifTrue: [ 'svgContainer' ]
			              ifFalse: [ 'container' ]).
	container addChild: (HTML5Parser parseFragment: html in: 'div').
	self poke: page.
	node := (page elementById: 'target') ifNil: [ container firstChild ].
	[ node isElement ] whileFalse: [ node := node nextSibling ].
	^ node
]
