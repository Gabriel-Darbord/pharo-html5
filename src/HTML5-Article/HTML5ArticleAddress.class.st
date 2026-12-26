"
I am the address of a page or of a picture. I read an address as a browser does, by the URL standard of WHATWG, and I complete a relative one with that of its page.

```smalltalk
| page |
page := HTML5ArticleAddress from: 'https://example.org/news/today.html'.
(page resolve: '../img/a cat.png') asString. ""'https://example.org/img/a%20cat.png'""
(page resolve: '//cdn.example.org?x=1') asString. ""'https://cdn.example.org/?x=1'""
(page resolve: 'mailto:me@example.org') asString. ""'mailto:me@example.org'""
HTML5ArticleAddress from: '/no/page/is/known'. ""nil""
```

I answer nil for what is no address. I differ from the standard in four points: a host with more than 1000 characters is no address, I do not shorten the address of a machine of IPv6, I do not read a host that is one number, and a host with letters that are not of ASCII is only made lowercase before it gets its form in ASCII.
"
Class {
	#name : 'HTML5ArticleAddress',
	#superclass : 'Object',
	#instVars : [
		'scheme',
		'credentials',
		'host',
		'port',
		'segments',
		'opaquePath',
		'query',
		'fragment'
	],
	#category : 'HTML5-Article-Addresses',
	#package : 'HTML5-Article',
	#tag : 'Addresses'
}

{ #category : 'instance creation' }
HTML5ArticleAddress class >> from: aString [
	"Answer nil when the string is not a whole address."

	^ HTML5ArticleAddressParser new parse: aString in: nil
]

{ #category : 'converting' }
HTML5ArticleAddress >> asString [

	^ String streamContents: [ :stream | self writeOn: stream ]
]

{ #category : 'accessing' }
HTML5ArticleAddress >> credentials: aString host: aHost port: aNumber [

	credentials := aString.
	host := aHost.
	port := aNumber
]

{ #category : 'accessing' }
HTML5ArticleAddress >> fragment: aString [

	fragment := aString
]

{ #category : 'accessing' }
HTML5ArticleAddress >> host [
	"Answer nil for an address without a machine, such as one of mail."

	^ host
]

{ #category : 'initialization' }
HTML5ArticleAddress >> initialize [

	super initialize.
	credentials := ''
]

{ #category : 'testing' }
HTML5ArticleAddress >> isOpaque [
	"Answer whether there is nothing to complete a relative address with."

	^ segments isNil
]

{ #category : 'testing' }
HTML5ArticleAddress >> isSpecial [
	"Answer whether the address is one of the web, or of a file, for which a browser forgives more."

	^ #( 'http' 'https' 'ws' 'wss' 'ftp' 'file' ) includes: scheme
]

{ #category : 'accessing' }
HTML5ArticleAddress >> opaquePath: aString [

	opaquePath := aString
]

{ #category : 'copying' }
HTML5ArticleAddress >> postCopy [

	super postCopy.
	segments := segments copy
]

{ #category : 'printing' }
HTML5ArticleAddress >> printOn: aStream [

	self writeOn: aStream
]

{ #category : 'accessing' }
HTML5ArticleAddress >> query [

	^ query
]

{ #category : 'accessing' }
HTML5ArticleAddress >> query: aString [

	query := aString
]

{ #category : 'resolving' }
HTML5ArticleAddress >> resolve: aString [
	"Answer the address that the string means in my page, or nil when it is none."

	^ HTML5ArticleAddressParser new parse: aString in: self
]

{ #category : 'accessing' }
HTML5ArticleAddress >> scheme [

	^ scheme
]

{ #category : 'accessing' }
HTML5ArticleAddress >> scheme: aString [

	scheme := aString
]

{ #category : 'accessing' }
HTML5ArticleAddress >> segments [
	"Answer the parts of the path, or nil when the path has no parts."

	^ segments
]

{ #category : 'accessing' }
HTML5ArticleAddress >> segments: aCollection [

	segments := aCollection
]

{ #category : 'converting' }
HTML5ArticleAddress >> writeOn: aStream [

	aStream
		nextPutAll: scheme;
		nextPut: $:.
	host ifNotNil: [
			aStream
				nextPutAll: '//';
				nextPutAll: credentials;
				nextPutAll: host.
			port ifNotNil: [
					aStream
						nextPut: $:;
						print: port ] ].
	self writePathOn: aStream.
	query ifNotNil: [
			aStream
				nextPut: $?;
				nextPutAll: query ].
	fragment ifNotNil: [
			aStream
				nextPut: $#;
				nextPutAll: fragment ]
]

{ #category : 'private' }
HTML5ArticleAddress >> writePathOn: aStream [
	"Two slashes at the start of a path would be read as those before a host."

	segments ifNil: [ ^ aStream nextPutAll: opaquePath ].
	(host isNil and: [ segments size > 1 and: [ segments first isEmpty ] ]) ifTrue: [ aStream nextPutAll: '/.' ].
	segments do: [ :each |
			aStream
				nextPut: $/;
				nextPutAll: each ]
]
