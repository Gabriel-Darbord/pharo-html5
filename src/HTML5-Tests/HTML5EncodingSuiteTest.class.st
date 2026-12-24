"
I run the encoding tests of html5lib-tests, which are in `tests/html5lib-tests/encoding`: the name of the encoding that the parser finds for the bytes of each case.

I count the cases of each file, so that I fail when one is lost. The file in the folder `scripted` is left out: its page writes a `meta` element with a script.
"
Class {
	#name : 'HTML5EncodingSuiteTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Tests-Encodings',
	#package : 'HTML5-Tests',
	#tag : 'Encodings'
}

{ #category : 'private' }
HTML5EncodingSuiteTest >> casesIn: aFileName [
	"Answer the bytes and the name of the encoding of each case."

	| text |
	text := (HTML5Repository fileAt: 'tests/html5lib-tests/encoding/' , aFileName) binaryReadStreamDo: [ :stream |
		        stream upToEnd asString ].
	^ ((String lf , text splitOn: String lf , '#data' , String lf) allButFirst: 1) collect: [ :each |
			  | parts |
			  parts := each splitOn: String lf , '#encoding' , String lf.
			  parts first asByteArray -> (parts second copyUpTo: Character lf) ]
]

{ #category : 'private' }
HTML5EncodingSuiteTest >> encodingOf: aByteArray [
	"The name of an encoding that cannot be decoded is in the error."

	^ [ (HTML5Parser parseBytes: aByteArray) encoding ]
		  on: HTML5UnsupportedEncoding
		  do: [ :error | error encoding name ]
]

{ #category : 'private' }
HTML5EncodingSuiteTest >> runFile: aFileName count: anInteger [

	| cases |
	cases := self casesIn: aFileName.
	self assert: cases size equals: anInteger.
	cases do: [ :each |
		self assert: each key asString -> (self encodingOf: each key) asLowercase equals: each key asString -> each value asLowercase ]
]

{ #category : 'tests' }
HTML5EncodingSuiteTest >> testEveryFileIsRun [

	self
		assertCollection: ((HTML5Repository fileAt: 'tests/html5lib-tests/encoding') files collect: [ :each | each basename ])
		hasSameElements: #( 'test-yahoo-jp.dat' 'tests1.dat' 'tests2.dat' )
]

{ #category : 'tests' }
HTML5EncodingSuiteTest >> testTests1 [

	self runFile: 'tests1.dat' count: 59
]

{ #category : 'tests' }
HTML5EncodingSuiteTest >> testTests2 [

	self runFile: 'tests2.dat' count: 22
]

{ #category : 'tests' }
HTML5EncodingSuiteTest >> testYahooJapan [

	self runFile: 'test-yahoo-jp.dat' count: 1
]
