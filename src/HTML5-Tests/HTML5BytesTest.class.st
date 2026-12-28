"
I test how the parser finds the encoding of a page, and that the text is then right.
"
Class {
	#name : 'HTML5BytesTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Tests-Encodings',
	#package : 'HTML5-Tests',
	#tag : 'Encodings'
}

{ #category : 'tests' }
HTML5BytesTest >> assert: aDocument text: aString encoding: aName [

	self assert: aDocument body text equals: aString.
	self assert: aDocument encoding equals: aName
]

{ #category : 'tests' }
HTML5BytesTest >> testByteOrderMark [
	"It wins from the server and from the page, and is no part of the text."

	self assert: (HTML5Parser parseBytes: #[ 16rEF 16rBB 16rBF 16rC3 16rA9 ] charset: 'latin1') text: 'é' encoding: 'UTF-8'.
	self assert: (HTML5Parser parseBytes: #[ 16rFF 16rFE 16rE9 0 ]) text: 'é' encoding: 'UTF-16LE'.
	self assert: (HTML5Parser parseBytes: #[ 16rFE 16rFF 0 16rE9 ]) text: 'é' encoding: 'UTF-16BE'.
	self assert: (HTML5Parser parseBytes: #[ 16rEF 16rBB 16rBF ] , '<meta charset=latin1>é' utf8Encoded) text: 'é' encoding: 'UTF-8'
]

{ #category : 'tests' }
HTML5BytesTest >> testDefault [

	self assert: (HTML5Parser parseBytes: #[ 128 ]) text: '€' encoding: 'windows-1252'.
	self
		assert: (HTML5Parser new
				 defaultEncoding: 'utf-8';
				 parseBytes: 'é' utf8Encoded)
		text: 'é'
		encoding: 'UTF-8'.
	self
		should: [ HTML5Parser new defaultEncoding: 'none' ]
		raise: Error
		whoseDescriptionIncludes: 'none'
		description: 'the label'
]

{ #category : 'tests' }
HTML5BytesTest >> testEmpty [

	self assert: (HTML5Parser parseBytes: #[  ]) text: '' encoding: 'windows-1252'
]

{ #category : 'tests' }
HTML5BytesTest >> testFile [

	| file |
	file := FileSystem memory root / 'page.html'.
	file binaryWriteStreamDo: [ :stream | stream nextPutAll: '<meta charset=utf-8>é' utf8Encoded ].
	self assert: (HTML5Parser parseFile: file) text: 'é' encoding: 'UTF-8'
]

{ #category : 'tests' }
HTML5BytesTest >> testMeta [

	self assert: (HTML5Parser parseBytes: '<meta charset=utf-8>é' utf8Encoded) text: 'é' encoding: 'UTF-8'.
	self assert: (HTML5Parser parseBytes: '<meta charset=utf-16>é' utf8Encoded) text: 'é' encoding: 'UTF-8'.
	self assert: (HTML5Parser parseBytes: '<meta charset=x-user-defined>' asByteArray , #[ 128 ]) text: '€' encoding: 'windows-1252'.
	self
		assert: (HTML5Parser parseBytes: '<meta http-equiv=Content-Type content="text/html; charset=utf-8">é' utf8Encoded)
		text: 'é'
		encoding: 'UTF-8'.
	self
		assert: (HTML5Parser parseBytes: '<meta content="text/html; charset=utf-8">' asByteArray , #[ 128 ])
		text: '€'
		encoding: 'windows-1252'
]

{ #category : 'tests' }
HTML5BytesTest >> testMetaAfterThePrescan [
	"The parser starts again, and a meta that comes later still does not count."

	| filler |
	filler := '<!--' , (String new: 1100 withAll: $x) , '-->'.
	self
		assert: (HTML5Parser parseBytes: (filler , '<meta charset=utf-8><meta charset=greek>é') utf8Encoded)
		text: 'é'
		encoding: 'UTF-8'.
	self
		assert: (HTML5Parser parseBytes: (filler , '<meta http-equiv=content-type content="charset=utf-8">é') utf8Encoded)
		text: 'é'
		encoding: 'UTF-8'.
	self
		assert: (HTML5Parser parseBytes: (filler , '<meta charset=latin1><meta charset=utf-8>') asByteArray , #[ 128 ])
		text: '€'
		encoding: 'windows-1252'.
	self
		assert: (HTML5Parser parseBytes: (filler , '<meta charset=utf-8>') asByteArray , #[ 128 ] charset: 'windows-1252')
		text: '€'
		encoding: 'windows-1252'
]

{ #category : 'tests' }
HTML5BytesTest >> testServer [

	self assert: (HTML5Parser parseBytes: '<meta charset=latin1>é' utf8Encoded charset: 'UTF8') text: 'é' encoding: 'UTF-8'.
	self assert: (HTML5Parser parseBytes: '<meta charset=utf-8>é' utf8Encoded charset: 'unknown') text: 'é' encoding: 'UTF-8'
]

{ #category : 'tests' }
HTML5BytesTest >> testStream [

	self assert: (HTML5Parser parseStream: '<p>é' readStream) text: 'é' encoding: nil.
	self assert: (HTML5Parser parseStream: '<meta charset=utf-8>é' utf8Encoded readStream) text: 'é' encoding: 'UTF-8'
]

{ #category : 'tests' }
HTML5BytesTest >> testUTF16WithoutMark [
	"The two bytes of each character of <?x are enough."

	self assert: (HTML5Parser parseBytes: '<?xml ?><p>1' asByteArray , #[  ] charset: nil) text: '1' encoding: 'windows-1252'.
	self
		assert: (HTML5Parser parseBytes: (('<?x?><meta charset=greek>1' asByteArray flatCollect: [ :each |
						   {
							   each.
							   0 } ]) as: ByteArray))
		text: '1'
		encoding: 'UTF-16LE'.
	self
		assert: (HTML5Parser parseBytes: (('<?x?>1' asByteArray flatCollect: [ :each |
						   {
							   0.
							   each } ]) as: ByteArray))
		text: '1'
		encoding: 'UTF-16BE'
]

{ #category : 'tests' }
HTML5BytesTest >> testUnsupported [
	"The group EastAsian is loaded with the tests, so the test puts in the encodings of an image without it."

	| encodings |
	encodings := HTML5Encoding encodings.
	[
		#( 'Shift_JIS' 'GBK' ) do: [ :each |
				encodings at: each asLowercase put: (HTML5MissingEncoding new
						 name: each;
						 yourself) ].
		self
			should: [ HTML5Parser parseBytes: '<meta charset=shift_jis>' asByteArray ]
			raise: HTML5UnsupportedEncoding
			whoseDescriptionIncludes: 'Shift_JIS'
			description: 'the name of the encoding'.
		self
			should: [ HTML5Parser parseBytes: #[ 65 ] charset: 'gbk' ]
			raise: HTML5UnsupportedEncoding
			whoseDescriptionIncludes: 'load the group EastAsian of BaselineOfHTML5'
			description: 'what to load' ] ensure: [ HTML5Encoding reset ]
]

{ #category : 'tests' }
HTML5BytesTest >> testXMLDeclaration [

	self assert: (HTML5Parser parseBytes: '<?xml version="1.0" encoding="utf-8"?>é' utf8Encoded) text: 'é' encoding: 'UTF-8'.
	self assert: (HTML5Parser parseBytes: '<?xml encoding = ''utf-16''?>é' utf8Encoded) text: 'é' encoding: 'UTF-8'.
	self
		assert: (HTML5Parser parseBytes: '<?xml encoding=''utf-8''?><meta charset=latin1>' asByteArray , #[ 128 ])
		text: '€'
		encoding: 'windows-1252'.
	#( '<?xml encoding=utf-8?>' '<?xml encoding="utf 8"?>' '<?xml encoding="utf-8' '<?xml ?> encoding="utf-8"'
	   '<?XML encoding="utf-8"?>' ) do: [ :each | self assert: (HTML5EncodingPrescan on: each asByteArray) encoding isNil ]
]
