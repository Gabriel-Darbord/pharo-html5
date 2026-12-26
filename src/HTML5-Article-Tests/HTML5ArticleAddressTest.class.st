"
I test addresses against the results that a browser gives.
"
Class {
	#name : 'HTML5ArticleAddressTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Article-Tests-Units',
	#package : 'HTML5-Article-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5ArticleAddressTest >> assert: aString from: aBase is: another [

	| address |
	address := (HTML5ArticleAddress from: aBase) resolve: aString.
	self assert: aString -> (address ifNotNil: [ address asString ]) equals: aString -> another
]

{ #category : 'tests' }
HTML5ArticleAddressTest >> testAbsolute [

	#( #( 'HTTPS://Example.ORG' 'https://example.org/' ) #( 'https://example.org:443/a' 'https://example.org/a' )
	   #( 'http://example.org:0080/a' 'http://example.org/a' ) #( 'http://example.org:81' 'http://example.org:81/' )
	   #( 'https:\\example.org\a' 'https://example.org/a' ) #( 'https:example.org' 'https://example.org/' )
	   #( ' https://example.org/a b ' 'https://example.org/a%20b' ) #( 'https://example.org/é?é#é' 'https://example.org/%C3%A9?%C3%A9#%C3%A9' )
	   #( 'https://bücher.example/' 'https://xn--bcher-kva.example/' )
	   #( 'https://me:pw@example.org/' 'https://me:pw@example.org/' ) #( 'mailto:a@b.c' 'mailto:a@b.c' )
	   #( 'data:,a b' 'data:,a b' ) #( 'tel:+33 1' 'tel:+33 1' ) ) do: [ :each |
		self assert: each first from: 'http://a/b' is: each second ]
]

{ #category : 'tests' }
HTML5ArticleAddressTest >> testLongHost [
	"A name of letters that are all different takes a time that is the square of its length."

	| host |
	host := String streamContents: [ :stream | 16r4E00 to: 16r9F00 do: [ :each | stream nextPut: (Character value: each) ] ].
	self assert: '//' , host from: 'http://a/b' is: nil
]

{ #category : 'tests' }
HTML5ArticleAddressTest >> testNoAddress [

	#( 'http://' 'https://exa mple.org' 'http://a:99999/' 'http://a:x/' 'http://a<b/' 'http://[::1/' ) do: [ :each |
		self assert: each from: 'http://a/b' is: nil ].
	#( '' 'a' '/a' '//a/b' '?a' ) do: [ :each | self assert: each -> (HTML5ArticleAddress from: each) equals: each -> nil ]
]

{ #category : 'tests' }
HTML5ArticleAddressTest >> testPunycode [
	"The examples of RFC 3492, and a word that is in ASCII already."

	| chinese |
	chinese := '他们为什么不说中文'.
	self assert: (HTML5ArticlePunycode encode: chinese) equals: 'xn--ihqwcrb4cv8a8dqg056pqjye'.
	self assert: (HTML5ArticlePunycode encode: '3年b組金八先生') equals: 'xn--3b-ww4c5e180e575a65lsy2b'.
	self assert: (HTML5ArticlePunycode encode: 'abc') equals: 'abc'
]

{ #category : 'tests' }
HTML5ArticleAddressTest >> testRelative [
	"The examples of RFC 3986, as a browser completes them."

	#( #( 'g' 'http://a/b/c/g' ) #( './g' 'http://a/b/c/g' ) #( 'g/' 'http://a/b/c/g/' ) #( '/g' 'http://a/g' )
	   #( '//g' 'http://g/' ) #( '?y' 'http://a/b/c/d;p?y' ) #( 'g?y' 'http://a/b/c/g?y' ) #( '#s' 'http://a/b/c/d;p?q#s' )
	   #( '' 'http://a/b/c/d;p?q' ) #( '.' 'http://a/b/c/' ) #( '..' 'http://a/b/' ) #( '../g' 'http://a/b/g' )
	   #( '../../../../g' 'http://a/g' ) #( '/./g' 'http://a/g' ) #( 'g.' 'http://a/b/c/g.' ) #( '..g' 'http://a/b/c/..g' )
	   #( './g/.' 'http://a/b/c/g/' ) #( 'g;x=1/../y' 'http://a/b/c/y' ) #( 'g?y/../x' 'http://a/b/c/g?y/../x' )
	   #( '%2e%2E/g' 'http://a/b/g' ) ) do: [ :each | self assert: each first from: 'http://a/b/c/d;p?q' is: each second ]
]

{ #category : 'tests' }
HTML5ArticleAddressTest >> testResolveChangesNothing [

	| page |
	page := HTML5ArticleAddress from: 'https://example.org/a/b?c#d'.
	page resolve: '../x?y#z'.
	self assert: page asString equals: 'https://example.org/a/b?c#d'
]
