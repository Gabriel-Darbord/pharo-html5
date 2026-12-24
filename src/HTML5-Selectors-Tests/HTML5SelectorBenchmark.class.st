"
I measure how long a search with a selector takes: 20 selectors on a big page, and others on pages of 1,000, 10,000 and 100,000 elements. I answer tables in Markdown.

The big page is the HTML Standard itself, because the 20 selectors are for it. Save https://html.spec.whatwg.org/ in a file first.

	HTML5SelectorBenchmark new
		page: 'single.html';
		report.
	HTML5SelectorBenchmark new growthReport

Each time is the shortest of seven for the page, and of three for the others. The time to read the selector is not in it.
"
Class {
	#name : 'HTML5SelectorBenchmark',
	#superclass : 'Object',
	#instVars : [
		'page'
	],
	#category : 'HTML5-Selectors-Tests-Benchmarks',
	#package : 'HTML5-Selectors-Tests',
	#tag : 'Benchmarks'
}

{ #category : 'accessing' }
HTML5SelectorBenchmark class >> growingSelectors [
	"Answer selectors that a simple search answers in a time that grows with the square of the page, each with the page that shows it. See nestedPage: and widePage:."

	^ {
		  ('i:nth-child(odd)' -> #widePage:).
		  ('i:nth-last-child(2n of .a)' -> #widePage:).
		  ('i:nth-last-of-type(3n)' -> #widePage:).
		  ('.z ~ i' -> #widePage:).
		  ('i:has(~ .z)' -> #widePage:).
		  ('i:has(~ :nth-child(5))' -> #widePage:).
		  ('p div' -> #nestedPage:).
		  ('div:has(p)' -> #nestedPage:).
		  ('div:has(b)' -> #nestedPage:).
		  (':is(p div) div' -> #nestedPage:).
		  ('div:lang(fr)' -> #nestedPage:) }
]

{ #category : 'instance creation' }
HTML5SelectorBenchmark class >> nestedPage: anInteger [
	"Answer a page with so many elements, all inside each other."

	^ HTML5Parser parse: (String new: anInteger * 5 streamContents: [ :stream |
				   anInteger timesRepeat: [ stream nextPutAll: '<div>' ].
				   stream nextPutAll: '<b>' ])
]

{ #category : 'accessing' }
HTML5SelectorBenchmark class >> pageSelectors [
	"They are for the page of the HTML Standard."

	^ #( '#parsing' 'a' '.example' 'dfn[id]' 'a[href^="https:"]' 'h2, h3, h4' 'dl.domintro > dt' 'pre > code.idl' 'td:first-child'
	     'tr:nth-child(odd) > td' 'ul li a' 'p + ul' 'h4 ~ p' 'div.example pre code' 'ol.toc > li > a[href*="form"]'
	     'p:not([class])' ':is(h3, h4, h5) + p' 'p:has(> code)' 'dl:has(dt + dd > p)' '#parsing ~ p code' )
]

{ #category : 'instance creation' }
HTML5SelectorBenchmark class >> widePage: anInteger [
	"Answer a page with so many elements, all children of one. One in three has the class a, and none has the class z."

	^ HTML5Parser parse: (String new: anInteger * 16 streamContents: [ :stream |
				   stream nextPutAll: '<div>'.
				   1 to: anInteger do: [ :each |
						   stream
							   nextPutAll: '<i class=';
							   nextPut: ('abc' at: each \\ 3 + 1);
							   nextPutAll: '></i>' ] ])
]

{ #category : 'reporting' }
HTML5SelectorBenchmark >> growthReport [
	"Answer a table with a row for each selector and a column for each size of a page."

	| pages |
	pages := OrderedDictionary new.
	#( #nestedPage: #widePage: ) do: [ :shape |
		pages at: shape put: (#( 1000 10000 100000 ) collect: [ :size | self class perform: shape with: size ]) ].
	^ String streamContents: [ :stream |
			  self write: #( 'Selector' '1,000 elements' '10,000 elements' '100,000 elements' ) on: stream.
			  self write: #( '---' '---:' '---:' '---:' ) on: stream.
			  self class growingSelectors do: [ :each |
					  self
						  write: { ('`' , each key , '`') }
							  , ((pages at: each value) collect: [ :node | self shortestOf: 3 for: (HTML5Selector on: each key) in: node ])
						  on: stream ] ]
]

{ #category : 'accessing' }
HTML5SelectorBenchmark >> page: aFileOrPath [
	"The file is in UTF-8."

	page := HTML5Parser parse: (aFileOrPath asFileReference binaryReadStreamDo: [ :stream | stream upToEnd utf8Decoded ])
]

{ #category : 'reporting' }
HTML5SelectorBenchmark >> report [
	"Answer a table with a row for each selector."

	^ String streamContents: [ :stream |
			  self write: #( 'Selector' 'Elements' 'Time' ) on: stream.
			  self write: #( '---' '---:' '---:' ) on: stream.
			  self class pageSelectors do: [ :each |
					  | selector |
					  selector := HTML5Selector on: each.
					  self
						  write: {
								  ('`' , each , '`').
								  (selector allIn: page) size asString.
								  (self shortestOf: 7 for: selector in: page) }
						  on: stream ] ]
]

{ #category : 'private' }
HTML5SelectorBenchmark >> shortestOf: anInteger for: aSelector in: aNode [

	| times |
	Smalltalk garbageCollect.
	times := (1 to: anInteger) collect: [ :each | Time millisecondsToRun: [ aSelector allIn: aNode ] ].
	^ times min asString , ' ms'
]

{ #category : 'private' }
HTML5SelectorBenchmark >> write: cells on: aStream [

	aStream nextPutAll: '| '.
	cells do: [ :each | aStream nextPutAll: each ] separatedBy: [ aStream nextPutAll: ' | ' ].
	aStream
		nextPutAll: ' |';
		lf
]
