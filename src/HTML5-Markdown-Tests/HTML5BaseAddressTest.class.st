"
I test relative addresses with the examples of RFC 3986, section 5.4, and with some of web pages.
"
Class {
	#name : 'HTML5BaseAddressTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Markdown-Tests-Units',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Units'
}

{ #category : 'asserting' }
HTML5BaseAddressTest >> assert: pairs on: aString [

	| base |
	base := HTML5BaseAddress on: aString.
	pairs pairsDo: [ :relative :absolute | self assert: relative -> (base resolve: relative) equals: relative -> absolute ]
]

{ #category : 'tests' }
HTML5BaseAddressTest >> testAbnormalExamples [
	"Those of section 5.4.2."

	self
		assert:
			#( '../../../g' 'http://a/g' '../../../../g' 'http://a/g' '/./g' 'http://a/g' '/../g' 'http://a/g' 'g.' 'http://a/b/c/g.'
			   '.g' 'http://a/b/c/.g' 'g..' 'http://a/b/c/g..' '..g' 'http://a/b/c/..g' './../g' 'http://a/b/g' './g/.' 'http://a/b/c/g/'
			   'g/./h' 'http://a/b/c/g/h' 'g/../h' 'http://a/b/c/h' 'g;x=1/./y' 'http://a/b/c/g;x=1/y' 'g;x=1/../y' 'http://a/b/c/y'
			   'g?y/./x' 'http://a/b/c/g?y/./x' 'g?y/../x' 'http://a/b/c/g?y/../x' 'g#s/./x' 'http://a/b/c/g#s/./x' 'g#s/../x' 'http://a/b/c/g#s/../x' )
		on: 'http://a/b/c/d;p?q'
]

{ #category : 'tests' }
HTML5BaseAddressTest >> testNormalExamples [
	"Those of section 5.4.1, without the empty address and #s: they are places in the page itself."

	self
		assert:
			#( 'g:h' 'g:h' 'g' 'http://a/b/c/g' './g' 'http://a/b/c/g' 'g/' 'http://a/b/c/g/' '/g' 'http://a/g' '//g' 'http://g' '?y' 'http://a/b/c/d;p?y'
			   'g?y' 'http://a/b/c/g?y' 'g#s' 'http://a/b/c/g#s' 'g?y#s' 'http://a/b/c/g?y#s' ';x' 'http://a/b/c/;x' 'g;x' 'http://a/b/c/g;x'
			   'g;x?y#s' 'http://a/b/c/g;x?y#s' '.' 'http://a/b/c/' './' 'http://a/b/c/' '..' 'http://a/b/' '../' 'http://a/b/'
			   '../g' 'http://a/b/g' '../..' 'http://a/' '../../' 'http://a/' '../../g' 'http://a/g' )
		on: 'http://a/b/c/d;p?q'
]

{ #category : 'tests' }
HTML5BaseAddressTest >> testOtherAddresses [

	self
		assert: #( 'mailto:a@example.org' 'mailto:a@example.org' 'data:,a' 'data:,a' 'a%20b' 'https://example.org/a%20b' )
		on: 'https://example.org'
]

{ #category : 'tests' }
HTML5BaseAddressTest >> testPlaceInThePage [

	self assert: #( '#s' '#s' '#' '#' ) on: 'http://a/b/c/d;p?q'
]
