"
I read the pages of web-platform-tests in the encodings of Japan, Korea and Taiwan, with the charset that their server gives. `scripts/encodings/fetch.mjs` brings them. I am skipped when the environment variable `HTML5_ENCODING_PAGES` is not set.

- A page `*_chars*.html` has a `span` for each character of its encoding, and the attribute `data-cp` names the character.
- A page `*_errors.html` has wrong bytes. What is expected of them is in another page, which a browser runs, in lines such as `assert_equals(nodes[0].textContent, ""..."")`.

The method `foldedCharacters` has the few characters that cannot come back.
"
Class {
	#name : 'HTML5EncodingPagesTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Tests-Encodings',
	#package : 'HTML5-Tests',
	#tag : 'Encodings'
}

{ #category : 'running' }
HTML5EncodingPagesTest >> defaultTimeLimit [
	"The pages have more than 400,000 characters, each in an element."

	^ 5 minutes
]

{ #category : 'private' }
HTML5EncodingPagesTest >> documentIn: aFile [

	^ HTML5Parser
		  parseBytes: (aFile binaryReadStreamDo: [ :stream | stream upToEnd ])
		  charset: (aFile withExtension: 'charset') contents
]

{ #category : 'private' }
HTML5EncodingPagesTest >> expectedIn: aFile [
	"Answer the text after each assert_equals. The lines that are comments do not count."

	| start |
	start := 'assert_equals('.
	^ (((aFile withExtension: 'expected') readStreamEncoded: 'utf-8' do: [ :stream | stream upToEnd ]) lines select: [ :each |
		   each trimBoth beginsWith: start ]) collect: [ :each | ((each copyAfter: $,) copyAfter: $") copyUpToLast: $" ]
]

{ #category : 'private' }
HTML5EncodingPagesTest >> foldedCharacters [
	"Answer the characters that another one stands for, by the name of the encoding. The pages have what an encoder writes. The standard makes the encoders of EUC-JP and Shift_JIS write the byte 5C for U+00A5 and 7E for U+203E, and those of all three write U+2212 as U+FF0D. A decoder reads these bytes as the usual characters, and so do the tests for browsers."

	| all |
	all := {
		       (16rA5 -> 16r5C).
		       (16r203E -> 16r7E).
		       (16r2212 -> 16rFF0D) }.
	^ {
		  ('EUC-JP' -> all).
		  ('Shift_JIS' -> all).
		  ('ISO-2022-JP' -> { all last }) } asDictionary
]

{ #category : 'private' }
HTML5EncodingPagesTest >> pagesNamed: aPattern [

	| folder |
	folder := HTML5Repository directory / 'scripts' / 'encodings' / 'cache'.
	folder exists ifFalse: [ self error: 'There are no pages. scripts/encodings/fetch.mjs brings them.' ].
	^ folder files select: [ :each | aPattern match: each basename ]
]

{ #category : 'running' }
HTML5EncodingPagesTest >> setUp [

	super setUp.
	OSEnvironment current at: 'HTML5_ENCODING_PAGES' ifAbsent: [ self skip: 'HTML5_ENCODING_PAGES is not set' ]
]

{ #category : 'tests' }
HTML5EncodingPagesTest >> testCharacters [
	"No other character may differ, and each one of the list must."

	| pages |
	pages := self pagesNamed: '*_chars*.html'.
	self assert: pages size equals: 29.
	pages do: [ :file |
			| document spans different |
			document := self documentIn: file.
			spans := (document elementsNamed: 'span') select: [ :each | (each attributeAt: 'data-cp') isNotNil ].
			self assert: file basename -> (spans size > 2000) equals: file basename -> true.
			different := OrderedCollection new.
			spans do: [ :each |
					| code |
					code := Integer readFrom: (each attributeAt: 'data-cp') base: 16.
					each text = code asCharacter asString ifFalse: [ different add: code -> each text first asInteger ] ].
			self
				assert: file basename -> different asArray
				equals: file basename -> (self foldedCharacters at: document encoding ifAbsent: [ #(  ) ]) ]
]

{ #category : 'tests' }
HTML5EncodingPagesTest >> testErrors [

	| pages |
	pages := self pagesNamed: '*_errors.html'.
	self assert: pages size equals: 5.
	pages do: [ :file |
			| expected |
			expected := self expectedIn: file.
			self assert: file basename -> (expected size > 7) equals: file basename -> true.
			self
				assert: file basename -> (((self documentIn: file) elementsNamed: 'span') collect: [ :each | each text ] as: Array)
				equals: file basename -> expected asArray ]
]
