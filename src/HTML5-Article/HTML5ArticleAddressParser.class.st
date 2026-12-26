"
I read one address for `HTML5ArticleAddress`, from the left to the right: the scheme, the host, the path, the query and the fragment. What the text does not have comes from the base, which is the address of the page, or nil.

A browser forgives much, and so do I: white space around the address, `\` in place of `/`, one or three slashes before the host, and letters that should have been written as numbers.
"
Class {
	#name : 'HTML5ArticleAddressParser',
	#superclass : 'Object',
	#instVars : [
		'base',
		'rest',
		'result',
		'isSpecial'
	],
	#category : 'HTML5-Article-Addresses',
	#package : 'HTML5-Article',
	#tag : 'Addresses'
}

{ #category : 'private' }
HTML5ArticleAddressParser >> addPart: aString isLast: aBoolean [
	"One point is the same folder and two points are the folder around it. A point can also be written with its number."

	| segments name |
	segments := result segments.
	name := (aString includes: $%)
		        ifTrue: [ (HTML5Characters lowercase: aString) copyReplaceAll: '%2e' with: '.' ]
		        ifFalse: [ aString ].
	name = '..' ifTrue: [ self leaveFolder ].
	(name = '.' or: [ name = '..' ]) ifFalse: [
			^ segments addLast: ((segments isEmpty and: [ self isDrive: aString ])
					   ifTrue: [ aString copyReplaceAll: '|' with: ':' ]
					   ifFalse: [ self encode: aString keeping: #path ]) ].
	aBoolean ifTrue: [ segments addLast: '' ]
]

{ #category : 'private' }
HTML5ArticleAddressParser >> charactersToEncodeIn: aSymbol [

	aSymbol == #path ifTrue: [ ^ ' "#<>?^`{}' ].
	aSymbol == #query ifTrue: [
			^ isSpecial
				  ifTrue: [ ' "#<>''' ]
				  ifFalse: [ ' "#<>' ] ].
	aSymbol == #fragment ifTrue: [ ^ ' "<>`' ].
	aSymbol == #user ifTrue: [ ^ ' "#<>?^`{}/:;=@[\]|' ].
	^ ''
]

{ #category : 'private' }
HTML5ArticleAddressParser >> credentialsFrom: aString [

	| colon |
	colon := aString indexOf: $:.
	colon = 0 ifTrue: [
			^ aString isEmpty
				  ifTrue: [ '' ]
				  ifFalse: [ (self encode: aString keeping: #user) , '@' ] ].
	^ (self encode: (aString first: colon - 1) keeping: #user) , ':' , (self encode: (aString allButFirst: colon) keeping: #user)
	  , '@'
]

{ #category : 'private' }
HTML5ArticleAddressParser >> decode: aString [
	"Answer the string with each percent sign and the two digits after it replaced, or nil when that is no UTF-8."

	| bytes stream |
	(aString includes: $%) ifFalse: [ ^ aString ].
	stream := aString utf8Encoded readStream.
	bytes := ByteArray streamContents: [ :out |
			         [ stream atEnd ] whileFalse: [
					         | byte digits |
					         byte := stream next.
					         digits := byte = 37 ifTrue: [ stream next: 2 ].
					         digits ifNotNil: [
							         (digits size = 2 and: [ digits allSatisfy: [ :each | each asCharacter digitValue between: 0 and: 15 ] ]) ifFalse: [
								         ^ nil ].
							         byte := digits first asCharacter digitValue * 16 + digits last asCharacter digitValue ].
					         out nextPut: byte ] ].
	^ [ bytes utf8Decoded ]
		  on: Error
		  do: [ nil ]
]

{ #category : 'private' }
HTML5ArticleAddressParser >> defaultPorts [

	^ {
		  ('http' -> 80).
		  ('https' -> 443).
		  ('ws' -> 80).
		  ('wss' -> 443).
		  ('ftp' -> 21) } asDictionary
]

{ #category : 'private' }
HTML5ArticleAddressParser >> does: aCharacter stayWithout: aString [

	^ (aCharacter asInteger between: 32 and: 126) and: [ (aString includes: aCharacter) not ]
]

{ #category : 'private' }
HTML5ArticleAddressParser >> driveOfBase [
	"Answer a new collection, with the disk of the base in it when it has one."

	| segments |
	segments := base segments.
	^ (segments isNotEmpty and: [ self isDrive: segments first ])
		  ifTrue: [ OrderedCollection with: segments first ]
		  ifFalse: [ OrderedCollection new ]
]

{ #category : 'private' }
HTML5ArticleAddressParser >> encode: aString keeping: aSymbol [
	"Write each character that this part of an address does not keep as the numbers of its bytes."

	| others |
	others := self charactersToEncodeIn: aSymbol.
	(aString allSatisfy: [ :each | self does: each stayWithout: others ]) ifTrue: [ ^ aString ].
	^ String streamContents: [ :stream |
			  aString do: [ :each |
					  (self does: each stayWithout: others)
						  ifTrue: [ stream nextPut: each ]
						  ifFalse: [
								  each asString utf8Encoded do: [ :byte |
										  stream
											  nextPut: $%;
											  nextPutAll: (byte printPaddedWith: $0 to: 2 base: 16) ] ] ] ]
]

{ #category : 'private' }
HTML5ArticleAddressParser >> hostFrom: aString [
	"Answer the host as a browser writes it, or nil when it has a character that no host has."

	isSpecial ifTrue: [ ^ self webHostFrom: aString ].
	(self isNumberedHost: aString) ifTrue: [ ^ HTML5Characters lowercase: aString ].
	^ (aString anySatisfy: [ :each | ' <>[]^|' includes: each ])
		  ifTrue: [ nil ]
		  ifFalse: [ self encode: aString keeping: #control ]
]

{ #category : 'private' }
HTML5ArticleAddressParser >> isDrive: aString [
	"Answer whether the first part of a path is a disk of Windows."

	^ result scheme = 'file' and: [
		  aString size = 2 and: [ (':|' includes: aString last) and: [ aString first asInteger < 128 and: [ aString first isLetter ] ] ] ]
]

{ #category : 'private' }
HTML5ArticleAddressParser >> isNumberedHost: aString [
	"An address of IPv6 is between brackets."

	^ aString isNotEmpty and: [ aString first == $[ and: [ aString last == $] ] ]
]

{ #category : 'private' }
HTML5ArticleAddressParser >> isSlash: aCharacter [

	^ aCharacter == $/ or: [ isSpecial and: [ aCharacter == $\ ] ]
]

{ #category : 'private' }
HTML5ArticleAddressParser >> leaveFolder [

	| segments |
	segments := result segments.
	(segments isEmpty or: [ segments size = 1 and: [ self isDrive: segments first ] ]) ifFalse: [ segments removeLast ]
]

{ #category : 'parsing' }
HTML5ArticleAddressParser >> parse: aString in: aBase [
	"Answer nil when the string is no address."

	base := aBase.
	rest := (aString trimBoth: [ :each | each asInteger <= 32 ]) reject: [ :each | #( 9 10 13 ) includes: each asInteger ].
	^ self readScheme ifNil: [ self parseRelative ] ifNotNil: [ :scheme | self parseWithScheme: scheme ]
]

{ #category : 'private' }
HTML5ArticleAddressParser >> parseAuthority: aString [
	"The string starts with the host, or with the name of a user before it."

	| end authority at |
	end := aString findFirst: [ :each | (self isSlash: each) or: [ '?#' includes: each ] ].
	end = 0 ifTrue: [ end := aString size + 1 ].
	authority := aString first: end - 1.
	rest := aString allButFirst: end - 1.
	at := authority lastIndexOf: $@.
	(self readHost: (authority allButFirst: at) credentials: (at > 0
			  ifTrue: [ self credentialsFrom: (authority first: at - 1) ]
			  ifFalse: [ '' ])) ifFalse: [ ^ nil ].
	^ self parsePathOnto: OrderedCollection new
]

{ #category : 'private' }
HTML5ArticleAddressParser >> parseFragmentOnly [

	rest isEmpty ifFalse: [ result fragment: (self encode: rest allButFirst keeping: #fragment) ].
	^ result
]

{ #category : 'private' }
HTML5ArticleAddressParser >> parsePathOnto: aCollection [
	"What is left has the path, the query and the fragment. The collection has the parts of the path before it."

	| parts |
	self readEnd.
	result segments: aCollection.
	rest isEmpty ifTrue: [
			isSpecial ifTrue: [ aCollection addLast: '' ].
			^ result ].
	(self startsWithSlashes: 1) ifTrue: [ rest := rest allButFirst ].
	parts := self partsOf: rest.
	parts withIndexDo: [ :each :index | self addPart: each isLast: index = parts size ].
	^ result
]

{ #category : 'private' }
HTML5ArticleAddressParser >> parseRelative [

	| folders |
	base ifNil: [ ^ nil ].
	isSpecial := base isSpecial.
	result := base copy.
	result fragment: nil.
	(rest isEmpty or: [ rest first == $# ]) ifTrue: [ ^ self parseFragmentOnly ].
	base isOpaque ifTrue: [ ^ nil ].
	(self startsWithSlashes: 2) ifTrue: [
			^ self parseAuthority: ((isSpecial and: [ base scheme ~= 'file' ])
					   ifTrue: [ rest trimLeft: [ :each | self isSlash: each ] ]
					   ifFalse: [ rest allButFirst: 2 ]) ].
	(self startsWithSlashes: 1) ifTrue: [ ^ self parsePathOnto: self driveOfBase ].
	rest first == $? ifTrue: [
			self readEnd.
			^ result ].
	folders := base segments copy.
	folders isEmpty ifFalse: [ folders removeLast ].
	^ self parsePathOnto: folders
]

{ #category : 'private' }
HTML5ArticleAddressParser >> parseWithScheme: aString [
	"An old way to write a relative address has only the scheme before it."

	result := HTML5ArticleAddress new.
	result scheme: aString.
	isSpecial := result isSpecial.
	isSpecial ifTrue: [
			(base isNotNil and: [ base scheme = aString and: [ (self startsWithSlashes: 2) not ] ]) ifTrue: [ ^ self parseRelative ].
			aString = 'file' ifFalse: [ ^ self parseAuthority: (rest trimLeft: [ :each | self isSlash: each ]) ] ].
	(self startsWithSlashes: 2) ifTrue: [ ^ self parseAuthority: (rest allButFirst: 2) ].
	(isSpecial or: [ self startsWithSlashes: 1 ]) ifTrue: [
			isSpecial ifTrue: [ result credentials: '' host: '' port: nil ].
			^ self parsePathOnto: OrderedCollection new ].
	self readEnd.
	result opaquePath: (self encode: rest keeping: #control).
	^ result
]

{ #category : 'private' }
HTML5ArticleAddressParser >> partsOf: aString [

	^ (isSpecial
		   ifTrue: [ aString copyReplaceAll: '\' with: '/' ]
		   ifFalse: [ aString ]) splitOn: $/
]

{ #category : 'private' }
HTML5ArticleAddressParser >> readEnd [
	"Take the fragment and the query from the end."

	| index |
	index := rest indexOf: $#.
	index > 0 ifTrue: [
			result fragment: (self encode: (rest allButFirst: index) keeping: #fragment).
			rest := rest first: index - 1 ].
	index := rest indexOf: $?.
	index = 0 ifTrue: [ ^ result query: nil ].
	result query: (self encode: (rest allButFirst: index) keeping: #query).
	rest := rest first: index - 1
]

{ #category : 'private' }
HTML5ArticleAddressParser >> readHost: aString credentials: aCredentials [
	"Answer whether the string is a host, with or without a port."

	| colon host port |
	colon := aString lastIndexOf: $:.
	colon < (aString lastIndexOf: $]) ifTrue: [ colon := 0 ].
	host := colon = 0
		        ifTrue: [ aString ]
		        ifFalse: [ aString first: colon - 1 ].
	port := colon = 0
		        ifTrue: [ '' ]
		        ifFalse: [ aString allButFirst: colon ].
	(port size > 5 or: [ port anySatisfy: [ :each | (each between: $0 and: $9) not ] ]) ifTrue: [ ^ false ].
	port := port isEmpty ifFalse: [ port asInteger ].
	(port isNotNil and: [ port > 65535 ]) ifTrue: [ ^ false ].
	host := (self hostFrom: host) ifNil: [ ^ false ].
	(isSpecial and: [ host isEmpty and: [ result scheme ~= 'file' ] ]) ifTrue: [ ^ false ].
	result credentials: aCredentials host: host port: (port = (self defaultPorts at: result scheme ifAbsent: [ nil ])
			 ifTrue: [ nil ]
			 ifFalse: [ port ]).
	^ true
]

{ #category : 'private' }
HTML5ArticleAddressParser >> readScheme [
	"Answer the letters before the first colon, in lowercase, and go after it. Answer nil when there is no scheme."

	| colon scheme |
	colon := rest indexOf: $:.
	colon < 2 ifTrue: [ ^ nil ].
	scheme := HTML5Characters lowercase: (rest first: colon - 1).
	(scheme first between: $a and: $z) ifFalse: [ ^ nil ].
	(scheme allSatisfy: [ :each | (each between: $a and: $z) or: [ (each between: $0 and: $9) or: [ '+-.' includes: each ] ] ])
		ifFalse: [ ^ nil ].
	rest := rest allButFirst: colon.
	^ scheme
]

{ #category : 'private' }
HTML5ArticleAddressParser >> startsWithSlashes: aNumber [

	^ rest size >= aNumber and: [ (1 to: aNumber) allSatisfy: [ :index | self isSlash: (rest at: index) ] ]
]

{ #category : 'private' }
HTML5ArticleAddressParser >> webHostFrom: aString [
	"The name of a host has no more than 253 characters. A much longer one would take much time, and it leads nowhere."

	| host |
	(self isNumberedHost: aString) ifTrue: [ ^ HTML5Characters lowercase: aString ].
	aString size > 1000 ifTrue: [ ^ nil ].
	host := (self decode: aString) ifNil: [ ^ nil ].
	host := '.' join: ((host asLowercase splitOn: $.) collect: [ :each | HTML5ArticlePunycode encode: each ]).
	^ (host anySatisfy: [ :each | each asInteger <= 32 or: [ each asInteger = 127 or: [ '#/:<>?@[\]^|%' includes: each ] ] ])
		  ifTrue: [ nil ]
		  ifFalse: [ host ]
]
