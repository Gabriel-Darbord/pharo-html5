"
I measure how long HTML5Parser takes for a big page, for a deep one, and for texts that are made to be slow. I do the same with XMLParserHTML and Soup when they are in the image, and answer a table in Markdown.

The big page is the HTML Standard itself. Save https://html.spec.whatwg.org/ in a file first.

	HTML5Benchmark new
		page: 'single.html';
		report

I parse each text three times and take the shortest time, or once when that takes more than five seconds. A parser that needs more than the limit is stopped, and the table says so.
"
Class {
	#name : 'HTML5Benchmark',
	#superclass : 'Object',
	#instVars : [
		'inputs',
		'parsers',
		'limit'
	],
	#category : 'HTML5-Benchmarks',
	#package : 'HTML5-Benchmarks'
}

{ #category : 'adding' }
HTML5Benchmark >> add: aString text: aText [

	inputs add: aString -> aText
]

{ #category : 'initialization' }
HTML5Benchmark >> addInputs [

	self
		add: '1,000 paragraphs with links'
		text: (self repeat: '<p class="a">Some <b>text</b> with <a href="/b?c=1&amp;d=2">a link</a>.</p>' times: 1000).
	self add: '100,000 nested `div`' text: (self repeat: '<div>' times: 100000).
	self add: '10,000 open `b`, all different' text: (self number: '<b id=' times: 10000 end: '>').
	self
		add: '10,000 open `b`, then 10,000 `</i>`'
		text: (self number: '<b id=' times: 10000 end: '>') , (self repeat: '</i>' times: 10000).
	self add: '10,000 times `<a><div>`' text: (self repeat: '<a><div>' times: 10000).
	self add: '10,000 nested tables' text: (self repeat: '<table><td>' times: 10000).
	self add: '10,000 attributes in one tag' text: '<p ' , (self number: 'a' times: 10000 end: '=x ') , '>'.
	self add: '1,000,000 times `&`' text: (self repeat: '&' times: 1000000).
	self add: '100,000 times `&notit`' text: (self repeat: '&notit' times: 100000).
	self add: '1,000,000 times `<`' text: (self repeat: '<' times: 1000000).
	self add: '100,000 times `<!--`' text: (self repeat: '<!--' times: 100000)
]

{ #category : 'initialization' }
HTML5Benchmark >> addParsers [
	"The others are looked up by name: this package does not depend on them. XMLParserHTML refuses big pages until somebody removes its limits."

	parsers add: 'HTML5' -> [ :text | HTML5Parser parse: text ].
	self class environment
		at: #XMLHTMLParser ifPresent: [ :parser |
				parsers add: 'XMLParserHTML' -> [ :text |
								(parser on: text)
									removeLimits;
									parseDocument ] ];
		at: #Soup ifPresent: [ :parser | parsers add: 'Soup' -> [ :text | parser fromString: text ] ]
]

{ #category : 'initialization' }
HTML5Benchmark >> initialize [

	super initialize.
	limit := 60 seconds.
	inputs := OrderedCollection new.
	parsers := OrderedCollection new.
	self addParsers.
	self addInputs
]

{ #category : 'accessing' }
HTML5Benchmark >> limit: aDuration [
	"How long a parser may take for one text."

	limit := aDuration
]

{ #category : 'private' }
HTML5Benchmark >> number: aString times: anInteger end: anotherString [

	^ String streamContents: [ :stream |
			  1 to: anInteger do: [ :each |
					  stream
						  nextPutAll: aString;
						  print: each;
						  nextPutAll: anotherString ] ]
]

{ #category : 'adding' }
HTML5Benchmark >> page: aFileOrPath [
	"The file is in UTF-8. Every parser gets the same string, so that the time to decode it does not count."

	| text |
	text := aFileOrPath asFileReference binaryReadStreamDo: [ :stream | stream upToEnd utf8Decoded ].
	inputs addFirst: 'The page, ' , (text size / 1000000.0 printShowingDecimalPlaces: 1) , ' million characters' -> text
]

{ #category : 'private' }
HTML5Benchmark >> repeat: aString times: anInteger [

	^ String new: aString size * anInteger streamContents: [ :stream | anInteger timesRepeat: [ stream nextPutAll: aString ] ]
]

{ #category : 'running' }
HTML5Benchmark >> report [
	"Answer a table in Markdown, with a row for each text and a column for each parser."

	^ String streamContents: [ :stream |
			  self write: #( 'Text' ) , (parsers collect: [ :each | each key ]) asArray on: stream.
			  self write: #( '---' ) , (parsers collect: [ :each | '---:' ]) asArray on: stream.
			  inputs do: [ :input |
				  self write: { input key } , (parsers collect: [ :each | self resultOf: each value on: input value ]) asArray on: stream ] ]
]

{ #category : 'running' }
HTML5Benchmark >> resultOf: aParser on: aText [

	^ [ self timeOf: aParser on: aText ]
		  on: Error
		  do: [ :error | error return: error class name ]
]

{ #category : 'running' }
HTML5Benchmark >> timeOf: aParser on: aText [
	"Answer a text for the table. A slow parser gets one turn only."

	| shortest |
	shortest := limit.
	3 timesRepeat: [
			| time |
			Smalltalk garbageCollect.
			time := [ [ aParser value: aText ] timeToRun ]
				        valueWithin: limit
				        onTimeout: [ ^ 'more than ' , limit asSeconds printString , ' s' ].
			shortest := shortest min: time.
			time > 5 seconds ifTrue: [ ^ shortest asMilliSeconds printString , ' ms' ] ].
	^ shortest asMilliSeconds printString , ' ms'
]

{ #category : 'private' }
HTML5Benchmark >> write: cells on: aStream [

	aStream nextPutAll: '| '.
	cells do: [ :each | aStream nextPutAll: each ] separatedBy: [ aStream nextPutAll: ' | ' ].
	aStream
		nextPutAll: ' |';
		lf
]
