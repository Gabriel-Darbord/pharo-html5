"
I test pages in the encodings of China, Japan and Korea: that the parser finds the encoding, and that the text is then right. `HTML5EncodingPagesTest` tests each character of these encodings, but for GBK and gb18030, for which web-platform-tests has no such pages.
"
Class {
	#name : 'HTML5EastAsianTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Tests-Encodings',
	#package : 'HTML5-Tests',
	#tag : 'Encodings'
}

{ #category : 'private' }
HTML5EastAsianTest >> assert: aDocument text: aString encoding: aName [

	self assert: aDocument body text equals: aString.
	self assert: aDocument encoding equals: aName
]

{ #category : 'tests' }
HTML5EastAsianTest >> testByteOrderMark [
	"The mark of UTF-8 wins from the server. The bytes 84 31 95 33 are the same character in gb18030, but no mark for the standard, so it stays in the text."

	self assert: (HTML5Parser parseBytes: #[ 16rEF 16rBB 16rBF ] , '日' utf8Encoded charset: 'shift_jis') text: '日' encoding: 'UTF-8'.
	self
		assert: (HTML5Parser parseBytes: #[ 16r84 16r31 16r95 16r33 65 ] charset: 'gb18030')
		text: (String with: 16rFEFF asCharacter with: $A)
		encoding: 'gb18030'
]

{ #category : 'tests' }
HTML5EastAsianTest >> testDecodeFrom [

	self words do: [ :each |
			| encoding |
			encoding := HTML5Encoding named: each first.
			self assert: (encoding decode: each third from: 1) equals: each second.
			self assert: (encoding decode: #[ 255 254 ] , each third from: 3) equals: each second.
			self assert: (encoding decode: #[  ] from: 1) equals: ''.
			self assert: (encoding decode: #[ 255 254 ] from: 3) equals: '' ]
]

{ #category : 'tests' }
HTML5EastAsianTest >> testMeta [

	self words do: [ :each |
			self
				assert: (HTML5Parser parseBytes: ('<meta charset=' , each first , '>') asByteArray , each third)
				text: each second
				encoding: each first ]
]

{ #category : 'tests' }
HTML5EastAsianTest >> testMetaAfterThePrescan [
	"The parser has read the page as windows-1252, and starts again."

	| filler |
	filler := '<!--' , (String new: 1100 withAll: $x) , '-->'.
	self words do: [ :each |
			self
				assert: (HTML5Parser parseBytes: (filler , '<meta charset=' , each first , '>') asByteArray , each third)
				text: each second
				encoding: each first ]
]

{ #category : 'tests' }
HTML5EastAsianTest >> testServer [

	self words do: [ :each |
			self
				assert: (HTML5Parser parseBytes: '<title>x</title><p>' asByteArray , each third , '</p>' asByteArray charset: each first)
				text: each second
				encoding: each first ]
]

{ #category : 'tests' }
HTML5EastAsianTest >> testTheTwoOfChina [
	"By the standard, the decoder of GBK is that of gb18030."

	#( 'gbk' 'gb2312' 'gb18030' ) do: [ :each |
			self
				assert: ((HTML5Encoding named: each) decode: #[ 128 16r81 16r30 16r81 16r30 16rA8 16rBC ] from: 1)
				equals: (String with: 16r20AC asCharacter with: 16r80 asCharacter with: 16r1E3F asCharacter) ]
]

{ #category : 'tests' }
HTML5EastAsianTest >> testWrongBytes [
	"A wrong byte is U+FFFD. An ASCII character after the first byte of another one stays, so that no tag is lost."

	#( 'Shift_JIS' 'EUC-JP' 'GBK' 'gb18030' 'Big5' 'EUC-KR' ) do: [ :each |
			self
				assert: (HTML5Parser parseBytes: #[ 16rFF 65 16rB0 ] , '<b>1' asByteArray , #[ 16rB0 ] charset: each)
				text: (each = 'Shift_JIS'
						 ifTrue: [ '�Aｰ1ｰ' ]
						 ifFalse: [ '�A�1�' ])
				encoding: each ]
]

{ #category : 'private' }
HTML5EastAsianTest >> words [
	"Answer the name of each encoding with a word, and its bytes as Python writes them."

	^ {
		  {
			  'Shift_JIS'.
			  '日本語'.
			  #[ 147 250 150 123 140 234 ] }.
		  {
			  'EUC-JP'.
			  '日本語'.
			  #[ 198 252 203 220 184 236 ] }.
		  {
			  'ISO-2022-JP'.
			  '日本語'.
			  #[ 27 36 66 70 124 75 92 56 108 27 40 66 ] }.
		  {
			  'GBK'.
			  '中文'.
			  #[ 214 208 206 196 ] }.
		  {
			  'gb18030'.
			  '中𠮷'.
			  #[ 214 208 149 52 178 53 ] }.
		  {
			  'Big5'.
			  '中文'.
			  #[ 164 164 164 229 ] }.
		  {
			  'EUC-KR'.
			  '똠방'.
			  #[ 140 99 185 230 ] } }
]
