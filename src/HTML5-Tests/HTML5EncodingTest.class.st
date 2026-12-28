"
I test the encodings one by one: their labels, their tables against the files of the Encoding Standard, and what becomes of wrong bytes.
"
Class {
	#name : 'HTML5EncodingTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Tests-Encodings',
	#package : 'HTML5-Tests',
	#tag : 'Encodings'
}

{ #category : 'tests' }
HTML5EncodingTest >> codesOf: aByteArray in: aLabel [

	^ (HTML5Encoding named: aLabel) in: [ :encoding |
		  (encoding decode: aByteArray from: 1) asArray collect: [ :each | each asInteger ] ]
]

{ #category : 'tests' }
HTML5EncodingTest >> testEveryLabel [

	| file |
	file := (HTML5Repository fileAt: 'data/encoding/encodings.json') readStreamDo: [ :stream | STONJSON fromStream: stream ].
	file do: [ :group |
			(group at: 'encodings') do: [ :each |
					(each at: 'labels') do: [ :label |
							self assert: (HTML5Encoding named: label) name equals: (each at: 'name').
							self assert: (HTML5Encoding named: ' ' , label asUppercase , String cr) name equals: (each at: 'name') ] ] ]
]

{ #category : 'tests' }
HTML5EncodingTest >> testMissingDecoder [
	"Without the package HTML5-EastAsian, these encodings have no decoder. The text of the error says so, and its group is one of the baseline."

	| groups |
	#( 'GBK' 'gb18030' 'Big5' 'EUC-JP' 'ISO-2022-JP' 'Shift_JIS' 'EUC-KR' ) do: [ :each |
			self assert: (HTML5EastAsianEncoding canDecode: each).
			self deny: (HTML5MissingEncoding canDecode: each).
			self
				should: [
						HTML5MissingEncoding new
							name: each;
							decode: #[ 65 ] from: 1 ]
				raise: HTML5UnsupportedEncoding
				whoseDescriptionIncludes: 'The page is in ' , each , '. To read it, load the group EastAsian'
				description: 'the name of the encoding, and the group' ].
	groups := BaselineOfHTML5 project version groups collect: [ :each | each name ].
	self assertCollection: groups includesAll: #( 'EastAsian' )
]

{ #category : 'tests' }
HTML5EncodingTest >> testNamedInContent [

	| named |
	named := [ :content | (HTML5Encoding namedInContent: content) ifNotNil: [ :encoding | encoding name ] ].
	self assert: (named value: 'text/html; charset=utf-8') equals: 'UTF-8'.
	self assert: (named value: 'text/html; CHARSET = "utf-8" x') equals: 'UTF-8'.
	self assert: (named value: 'charset charset=''utf-8''') equals: 'UTF-8'.
	self assert: (named value: 'charset=utf-8;x') equals: 'UTF-8'.
	self assert: (named value: 'charset=utf-8 x') equals: 'UTF-8'.
	self assert: (named value: 'charset="utf-8') isNil.
	self assert: (named value: 'charset="utf-8''') isNil.
	self assert: (named value: 'charset=') isNil.
	self assert: (named value: 'charset') isNil.
	self assert: (named value: '') isNil
]

{ #category : 'tests' }
HTML5EncodingTest >> testOthers [

	self assert: (self codesOf: #[ 65 128 255 ] in: 'x-user-defined') equals: #( 65 16rF780 16rF7FF ).
	self assert: (self codesOf: #[ 65 66 ] in: 'iso-2022-kr') equals: #( 16rFFFD ).
	self assert: (self codesOf: #[  ] in: 'iso-2022-kr') equals: #(  )
]

{ #category : 'tests' }
HTML5EncodingTest >> testSingleByte [
	"Each byte of each table."

	(HTML5Repository fileAt: 'data/encoding') files do: [ :file |
			(file basename beginsWith: 'index-') ifTrue: [
					| expected label |
					label := file basenameWithoutExtension allButFirst: 6.
					expected := (0 to: 127) asArray , (Array new: 128 withAll: 16rFFFD).
					file contents linesDo: [ :line |
							| parts |
							parts := line substrings.
							(parts isEmpty or: [ parts first = '#' ]) ifFalse: [
								expected at: parts first asInteger + 129 put: (Integer readFrom: (parts second allButFirst: 2) base: 16) ] ].
					self assert: label -> (self codesOf: (0 to: 255) asByteArray in: label) equals: label -> expected ] ].
	self assert: (self codesOf: #[ 224 65 ] in: 'iso-8859-8-i') equals: #( 1488 65 )
]

{ #category : 'tests' }
HTML5EncodingTest >> testTheTablesAreThoseOfTheFiles [

	| generator |
	generator := HTML5EncodingsGenerator on: (HTML5Repository fileAt: 'data/encoding').
	self assert: (HTML5Encoding class sourceCodeAt: #labels) equals: generator labelsSource.
	self assert: (HTML5Encoding class sourceCodeAt: #tables) equals: generator tablesSource
]

{ #category : 'tests' }
HTML5EncodingTest >> testUTF16 [
	"A first half of a pair and an odd byte at the end are one error."

	self assert: (self codesOf: #[ 65 0 16rAC 16r20 16r3D 16rD8 0 16rDE ] in: 'utf-16le') equals: #( 65 16r20AC 16r1F600 ).
	self assert: (self codesOf: #[ 0 65 16r20 16rAC 16rD8 16r3D 16rDE 0 ] in: 'utf-16be') equals: #( 65 16r20AC 16r1F600 ).
	self
		assert: (self codesOf: #[ 16rD8 16r3D 0 65 16rDE 0 0 66 16rD8 16r3D ] in: 'utf-16be')
		equals: #( 16rFFFD 65 16rFFFD 66 16rFFFD ).
	self assert: (self codesOf: #[ 0 65 0 ] in: 'utf-16be') equals: #( 65 16rFFFD ).
	self assert: (self codesOf: #[ 16rD8 16r3D 0 ] in: 'utf-16be') equals: #( 16rFFFD ).
	self assert: (self codesOf: #[ 16rDE 0 0 ] in: 'utf-16be') equals: #( 16rFFFD 16rFFFD ).
	self assert: (self codesOf: #[ 97 0 61 216 0 ] in: 'utf-16le') equals: #( 97 16rFFFD )
]

{ #category : 'tests' }
HTML5EncodingTest >> testUTF8 [

	self assert: (self codesOf: #[ 65 195 169 226 130 172 240 159 152 128 66 ] in: 'utf-8') equals: #( 65 233 16r20AC 16r1F600
	   66 ).
	self
		assert: (self codesOf: #[ 0 127 194 128 223 191 224 160 128 239 191 191 240 144 128 128 244 143 191 191 ] in: 'utf-8')
		equals: #( 0 127 16r80 16r7FF 16r800 16rFFFF 16r10000 16r10FFFF ).
	self assert: (self codesOf: #[ 65 66 ] in: 'utf-8') equals: #( 65 66 ).
	self assert: (self codesOf: #[  ] in: 'utf-8') equals: #(  )
]

{ #category : 'tests' }
HTML5EncodingTest >> testUnknownLabel [

	self assert: (HTML5Encoding named: 'utf-7') isNil.
	self assert: (HTML5Encoding named: '') isNil.
	self assert: (HTML5Encoding named: 'utf 8') isNil.
	self assert: (HTML5Encoding named: (String with: (Character value: 16r212A)) , 'oi8-r') isNil
]

{ #category : 'tests' }
HTML5EncodingTest >> testWrongUTF8 [
	"One U+FFFD for each longest start of a character: the example of the Unicode Standard, table 3-8, and others."

	| wrong |
	wrong := 16rFFFD.
	self
		assert: (self codesOf: #[ 16r61 16rF1 16r80 16r80 16rE1 16r80 16rC2 16r62 16r80 16r63 16r80 16rBF 16r64 ] in: 'utf-8')
		equals: {
				16r61.
				wrong.
				wrong.
				wrong.
				16r62.
				wrong.
				16r63.
				wrong.
				wrong.
				16r64 }.
	self assert: (self codesOf: #[ 16rC0 16rAF 65 ] in: 'utf-8') equals: {
			wrong.
			wrong.
			65 }.
	self assert: (self codesOf: #[ 16rED 16rA0 16r80 ] in: 'utf-8') equals: {
			wrong.
			wrong.
			wrong }.
	self assert: (self codesOf: #[ 16rF4 16r90 16r80 16r80 ] in: 'utf-8') equals: {
			wrong.
			wrong.
			wrong.
			wrong }.
	self assert: (self codesOf: #[ 16rE0 16r9F 16rBF ] in: 'utf-8') equals: {
			wrong.
			wrong.
			wrong }.
	self assert: (self codesOf: #[ 65 16rE2 16r82 ] in: 'utf-8') equals: {
			65.
			wrong }.
	self assert: (self codesOf: #[ 16rFF 16rC3 16rA9 ] in: 'utf-8') equals: {
			wrong.
			233 }
]
