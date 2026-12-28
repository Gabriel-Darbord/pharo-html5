"
I am a character encoding of the Encoding Standard (https://encoding.spec.whatwg.org/): I make a string of the bytes of a page. My class finds me by a label, which is what a server or a page writes.

```smalltalk
| encoding |
encoding := HTML5Encoding named: ' Latin1 '.
encoding name. ""'windows-1252'""
encoding decode: #[ 67 97 102 233 32 128 ] from: 1. ""'Café €'""
(HTML5Encoding named: 'utf-7') isNil. ""true""
```

As the standard says, bytes that are wrong become the character U+FFFD, and no error is signalled for them.

I have my own decoders, because those of Pharo differ from the standard for some bytes and signal errors for others. The decoders for Chinese, Japanese and Korean pages are in the package HTML5-EastAsian. Without it, these encodings are instances of `HTML5MissingEncoding`. A subclass in another package answers true to `canDecode:` for the encodings that it brings, and sends me `reset` when it is loaded.
"
Class {
	#name : 'HTML5Encoding',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#classInstVars : [
		'encodings'
	],
	#category : 'HTML5-Encodings',
	#package : 'HTML5',
	#tag : 'Encodings'
}

{ #category : 'testing' }
HTML5Encoding class >> canDecode: aName [
	"Answer whether my instances decode the encoding with this name. A subclass in another package says so for the encodings that it brings."

	^ false
]

{ #category : 'private' }
HTML5Encoding class >> charactersFrom: aString [

	^ Array new: 128 streamContents: [ :stream |
			  (aString substrings: ' ') do: [ :part |
					  | pieces code |
					  pieces := part substrings: '*'.
					  code := pieces first = '-'
						          ifTrue: [ 16rFFFD ]
						          ifFalse: [ Integer readFrom: pieces first base: 16 ].
					  pieces size = 1
						  ifTrue: [ stream nextPut: code asCharacter ]
						  ifFalse: [
						  code to: code + (Integer readFrom: pieces second base: 16) - 1 do: [ :each | stream nextPut: each asCharacter ] ] ] ]
]

{ #category : 'private' }
HTML5Encoding class >> encodings [
	"Answer a dictionary with the encoding of each label."

	^ encodings ifNil: [ encodings := self readEncodings ]
]

{ #category : 'private' }
HTML5Encoding class >> labelIn: aStream [
	"Answer what is between two quotes, or what comes before whitespace or a semicolon, or nil."

	| rest end |
	rest := aStream upToEnd.
	rest ifEmpty: [ ^ nil ].
	('"''' includes: rest first) ifTrue: [
			end := rest indexOf: rest first startingAt: 2.
			^ end = 0 ifFalse: [ rest copyFrom: 2 to: end - 1 ] ].
	end := rest findFirst: [ :each | each == $; or: [ HTML5Characters whitespace includes: each ] ].
	^ end = 0
		  ifTrue: [ rest ]
		  ifFalse: [ rest first: end - 1 ]
]

{ #category : 'data' }
HTML5Encoding class >> labels [
	"Each encoding, and its labels. HTML5EncodingsGenerator writes me."

	^ 'UTF-8=unicode-1-1-utf-8 unicode11utf8 unicode20utf8 utf-8 utf8 x-unicode20utf8
IBM866=866 cp866 csibm866 ibm866
ISO-8859-2=csisolatin2 iso-8859-2 iso-ir-101 iso8859-2 iso88592 iso_8859-2 iso_8859-2:1987 l2 latin2
ISO-8859-3=csisolatin3 iso-8859-3 iso-ir-109 iso8859-3 iso88593 iso_8859-3 iso_8859-3:1988 l3 latin3
ISO-8859-4=csisolatin4 iso-8859-4 iso-ir-110 iso8859-4 iso88594 iso_8859-4 iso_8859-4:1988 l4 latin4
ISO-8859-5=csisolatincyrillic cyrillic iso-8859-5 iso-ir-144 iso8859-5 iso88595 iso_8859-5 iso_8859-5:1988
ISO-8859-6=arabic asmo-708 csiso88596e csiso88596i csisolatinarabic ecma-114 iso-8859-6 iso-8859-6-e iso-8859-6-i iso-ir-127 iso8859-6 iso88596 iso_8859-6 iso_8859-6:1987
ISO-8859-7=csisolatingreek ecma-118 elot_928 greek greek8 iso-8859-7 iso-ir-126 iso8859-7 iso88597 iso_8859-7 iso_8859-7:1987 sun_eu_greek
ISO-8859-8=csiso88598e csisolatinhebrew hebrew iso-8859-8 iso-8859-8-e iso-ir-138 iso8859-8 iso88598 iso_8859-8 iso_8859-8:1988 visual
ISO-8859-8-I=csiso88598i iso-8859-8-i logical
ISO-8859-10=csisolatin6 iso-8859-10 iso-ir-157 iso8859-10 iso885910 l6 latin6
ISO-8859-13=iso-8859-13 iso8859-13 iso885913
ISO-8859-14=iso-8859-14 iso8859-14 iso885914
ISO-8859-15=csisolatin9 iso-8859-15 iso8859-15 iso885915 iso_8859-15 l9
ISO-8859-16=iso-8859-16
KOI8-R=cskoi8r koi koi8 koi8-r koi8_r
KOI8-U=koi8-ru koi8-u
macintosh=csmacintosh mac macintosh x-mac-roman
windows-874=dos-874 iso-8859-11 iso8859-11 iso885911 tis-620 windows-874
windows-1250=cp1250 windows-1250 x-cp1250
windows-1251=cp1251 windows-1251 x-cp1251
windows-1252=ansi_x3.4-1968 ascii cp1252 cp819 csisolatin1 ibm819 iso-8859-1 iso-ir-100 iso8859-1 iso88591 iso_8859-1 iso_8859-1:1987 l1 latin1 us-ascii windows-1252 x-cp1252
windows-1253=cp1253 windows-1253 x-cp1253
windows-1254=cp1254 csisolatin5 iso-8859-9 iso-ir-148 iso8859-9 iso88599 iso_8859-9 iso_8859-9:1989 l5 latin5 windows-1254 x-cp1254
windows-1255=cp1255 windows-1255 x-cp1255
windows-1256=cp1256 windows-1256 x-cp1256
windows-1257=cp1257 windows-1257 x-cp1257
windows-1258=cp1258 windows-1258 x-cp1258
x-mac-cyrillic=x-mac-cyrillic x-mac-ukrainian
GBK=chinese csgb2312 csiso58gb231280 gb2312 gb_2312 gb_2312-80 gbk iso-ir-58 x-gbk
gb18030=gb18030
Big5=big5 big5-hkscs cn-big5 csbig5 x-x-big5
EUC-JP=cseucpkdfmtjapanese euc-jp x-euc-jp
ISO-2022-JP=csiso2022jp iso-2022-jp
Shift_JIS=csshiftjis ms932 ms_kanji shift-jis shift_jis sjis windows-31j x-sjis
EUC-KR=cseuckr csksc56011987 euc-kr iso-ir-149 korean ks_c_5601-1987 ks_c_5601-1989 ksc5601 ksc_5601 windows-949
replacement=csiso2022kr hz-gb-2312 iso-2022-cn iso-2022-cn-ext iso-2022-kr replacement
UTF-16BE=unicodefffe utf-16be
UTF-16LE=csunicode iso-10646-ucs-2 ucs-2 unicode unicodefeff utf-16 utf-16le
x-user-defined=x-user-defined'
]

{ #category : 'accessing' }
HTML5Encoding class >> named: aString [
	"Encoding Standard, get an encoding: answer the one with this label, or nil. Its case and the whitespace around it do not matter."

	^ self encodings
		  at: (HTML5Characters lowercase: (aString trimBoth: [ :each | HTML5Characters whitespace includes: each ]))
		  ifAbsent: [ nil ]
]

{ #category : 'accessing' }
HTML5Encoding class >> namedInContent: aString [
	"2.5.3 Extracting character encodings from meta elements: from the text of the content attribute, such as text/html; charset=utf-8. Answer nil when it names none."

	| stream |
	stream := (HTML5Characters lowercase: aString) readStream.
	[
		(stream match: 'charset') ifFalse: [ ^ nil ].
		self skipWhitespaceIn: stream.
		stream peekFor: $= ] whileFalse.
	self skipWhitespaceIn: stream.
	^ (self labelIn: stream) ifNotNil: [ :label | self named: label ]
]

{ #category : 'private' }
HTML5Encoding class >> newEncodingNamed: aString [

	aString = 'UTF-8' ifTrue: [ ^ HTML5UTF8Encoding new ].
	(aString beginsWith: 'UTF-16') ifTrue: [
			^ HTML5UTF16Encoding new
				  isBigEndian: aString = 'UTF-16BE';
				  yourself ].
	aString = 'x-user-defined' ifTrue: [ ^ HTML5UserDefinedEncoding new ].
	aString = 'replacement' ifTrue: [ ^ HTML5ReplacementEncoding new ].
	^ (self subclasses detect: [ :each | each canDecode: aString ] ifNone: [ HTML5MissingEncoding ]) new
]

{ #category : 'private' }
HTML5Encoding class >> readEncodings [

	| result tables |
	tables := self readTables.
	result := Dictionary new.
	self labels linesDo: [ :line |
			| name encoding |
			name := line copyUpTo: $=.
			encoding := tables
				            at: name asLowercase
				            ifPresent: [ :characters |
						            HTML5SingleByteEncoding new
							            characters: characters;
							            yourself ]
				            ifAbsent: [ self newEncodingNamed: name ].
			encoding name: name.
			((line copyAfter: $=) substrings: ' ') do: [ :label | result at: label put: encoding ] ].
	^ result
]

{ #category : 'private' }
HTML5Encoding class >> readTables [
	"Answer a dictionary with the 128 characters of each encoding that has one byte for a character. ISO-8859-8-I differs from ISO-8859-8 only in how a browser shows its text."

	| result |
	result := Dictionary new.
	self tables linesDo: [ :line | result at: (line copyUpTo: $=) put: (self charactersFrom: (line copyAfter: $=)) ].
	result at: 'iso-8859-8-i' put: (result at: 'iso-8859-8').
	^ result
]

{ #category : 'class initialization' }
HTML5Encoding class >> reset [
	"After a change of the data."

	encodings := nil
]

{ #category : 'private' }
HTML5Encoding class >> skipWhitespaceIn: aStream [

	[ aStream atEnd not and: [ HTML5Characters whitespace includes: aStream peek ] ] whileTrue: [ aStream next ]
]

{ #category : 'data' }
HTML5Encoding class >> tables [
	"Each encoding with one byte for a character, and the codes of the bytes from 80 to FF. All numbers are hexadecimal. The part A0*60 is A0 and the numbers after it, 60 in all, and a - is a byte without a character. HTML5EncodingsGenerator writes me."

	^ 'ibm866=410*30 2591*3 2502 2524 2561*2 2556 2555 2563 2551 2557 255D 255C 255B 2510 2514 2534 252C 251C 2500 253C 255E*2 255A 2554 2569 2566 2560 2550 256C 2567*2 2564*2 2559 2558 2552*2 256B 256A 2518 250C 2588 2584 258C 2590 2580 440*10 401 451 404 454 407 457 40E 45E B0 2219 B7 221A 2116 A4 25A0 A0
iso-8859-10=80*21 104 112 122 12A 128 136 A7 13B 110 160 166 17D AD 16A 14A B0 105 113 123 12B 129 137 B7 13C 111 161 167 17E 2015 16B 14B 100 C1*6 12E 10C C9 118 CB 116 CD*4 145 14C D3*4 168 D8 172 DA*6 101 E1*6 12F 10D E9 119 EB 117 ED*4 146 14D F3*4 169 F8 173 FA*5 138
iso-8859-13=80*21 201D A2*3 201E A6*2 D8 A9 156 AB*4 C6 B0*4 201C B5*3 F8 B9 157 BB*4 E6 104 12E 100 106 C4*2 118 112 10C C9 179 116 122 136 12A 13B 160 143 145 D3 14C D5*3 172 141 15A 16A DC 17B 17D DF 105 12F 101 107 E4*2 119 113 10D E9 17A 117 123 137 12B 13C 161 144 146 F3 14D F5*3 173 142 15B 16B FC 17C 17E 2019
iso-8859-14=80*21 1E02*2 A3 10A*2 1E0A A7 1E80 A9 1E82 1E0B 1EF2 AD*2 178 1E1E*2 120*2 1E40*2 B6 1E56 1E81 1E57 1E83 1E60 1EF3 1E84*2 1E61 C0*10 174 D1*6 1E6A D8*6 176 DF*11 175 F1*6 1E6B F8*6 177 FF
iso-8859-15=80*24 20AC A5 160 A7 161 A9*B 17D B5*3 17E B9*3 152*2 178 BF*41
iso-8859-16=80*21 104*2 141 20AC 201E 160 A7 161 A9 218 AB 179 AD 17A*2 B0*2 10C 142 17D 201D B6*2 17E 10D 219 BB 152*2 178 17C C0*3 102 C4 106 C6*A 110 143 D2*3 150 D6 15A 170 D9*4 118 21A DF*4 103 E4 107 E6*A 111 144 F2*3 151 F6 15B 171 F9*4 119 21B FF
iso-8859-2=80*21 104 2D8 141 A4 13D 15A A7*2 160 15E 164 179 AD 17D 17B B0 105 2DB 142 B4 13E 15B 2C7 B8 161 15F 165 17A 2DD 17E 17C 154 C1*2 102 C4 139 106 C7 10C C9 118 CB 11A CD*2 10E 110 143 147 D3*2 150 D6*2 158 16E DA 170 DC*2 162 DF 155 E1*2 103 E4 13A 107 E7 10D E9 119 EB 11B ED*2 10F 111 144 148 F3*2 151 F6*2 159 16F FA 171 FC*2 163 2D9
iso-8859-3=80*21 126 2D8 A3*2 - 124 A7*2 130 15E 11E 134 AD - 17B B0 127 B2*4 125 B7*2 131 15F 11F 135 BD - 17C C0*3 - C4 10A 108 C7*9 - D1*4 120 D6*2 11C D9*4 16C 15C DF*4 - E4 10B 109 E7*9 - F1*4 121 F6*2 11D F9*4 16D 15D 2D9
iso-8859-4=80*21 104 138 156 A4 128 13B A7*2 160 112 122 166 AD 17D AF*2 105 2DB 157 B4 129 13C 2C7 B8 161 113 123 167 14A 17E 14B 100 C1*6 12E 10C C9 118 CB 116 CD*2 12A 110 145 14C 136 D4*5 172 DA*3 168 16A DF 101 E1*6 12F 10D E9 119 EB 117 ED*2 12B 111 146 14D 137 F4*5 173 FA*3 169 16B 2D9
iso-8859-5=80*21 401*C AD 40E*42 2116 451*C A7 45E*2
iso-8859-6=80*21 - - - A4 - - - - - - - 60C AD - - - - - - - - - - - - - 61B - - - 61F - 621*1A - - - - - 640*13 - - - - - - - - - - - - -
iso-8859-7=80*21 2018*2 A3 20AC 20AF A6*4 37A AB*3 - 2015 B0*4 384*3 B7 388*3 BB 38C BD 38E*14 - 3A3*2C -
iso-8859-8=80*21 - A2*8 D7 AB*F F7 BB*4 - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 2017 5D0*1B - - 200E*2 -
koi8-r=2500 2502 250C 2510 2514 2518 251C 2524 252C 2534 253C 2580 2584 2588 258C 2590*4 2320 25A0 2219*2 2248 2264*2 A0 2321 B0 B2 B7 F7 2550*3 451 2553*F 401 2562*B A9 44E 430*2 446 434*2 444 433 445 438*8 44F 440*4 436 432 44C 44B 437 448 44D 449 447 44A 42E 410*2 426 414*2 424 413 425 418*8 42F 420*4 416 412 42C 42B 417 428 42D 429 427 42A
koi8-u=2500 2502 250C 2510 2514 2518 251C 2524 252C 2534 253C 2580 2584 2588 258C 2590*4 2320 25A0 2219*2 2248 2264*2 A0 2321 B0 B2 B7 F7 2550*3 451 454 2554 456*2 2557*5 491 45E 255E*4 401 404 2563 406*2 2566*5 490 40E A9 44E 430*2 446 434*2 444 433 445 438*8 44F 440*4 436 432 44C 44B 437 448 44D 449 447 44A 42E 410*2 426 414*2 424 413 425 418*8 42F 420*4 416 412 42C 42B 417 428 42D 429 427 42A
macintosh=C4*2 C7 C9 D1 D6 DC E1 E0 E2 E4 E3 E5 E7 E9 E8 EA*2 ED EC EE*2 F1 F3 F2 F4 F6 F5 FA F9 FB*2 2020 B0 A2*2 A7 2022 B6 DF AE A9 2122 B4 A8 2260 C6 D8 221E B1 2264*2 A5 B5 2202 2211 220F 3C0 222B AA BA 3A9 E6 F8 BF A1 AC 221A 192 2248 2206 AB BB 2026 A0 C0 C3 D5 152*2 2013*2 201C*2 2018*2 F7 25CA FF 178 2044 20AC 2039*2 FB01*2 2021 B7 201A 201E 2030 C2 CA C1 CB C8 CD*3 CC D3*2 F8FF D2 DA*2 D9 131 2C6 2DC AF 2D8*3 B8 2DD 2DB 2C7
windows-1250=20AC 81 201A 83 201E 2026 2020*2 88 2030 160 2039 15A 164 17D 179 90 2018*2 201C*2 2022 2013*2 98 2122 161 203A 15B 165 17E 17A A0 2C7 2D8 141 A4 104 A6*4 15E AB*4 17B B0*2 2DB 142 B4*5 105 15F BB 13D 2DD 13E 17C 154 C1*2 102 C4 139 106 C7 10C C9 118 CB 11A CD*2 10E 110 143 147 D3*2 150 D6*2 158 16E DA 170 DC*2 162 DF 155 E1*2 103 E4 13A 107 E7 10D E9 119 EB 11B ED*2 10F 111 144 148 F3*2 151 F6*2 159 16F FA 171 FC*2 163 2D9
windows-1251=402*2 201A 453 201E 2026 2020*2 20AC 2030 409 2039 40A 40C 40B 40F 452 2018*2 201C*2 2022 2013*2 98 2122 459 203A 45A 45C 45B 45F A0 40E 45E 408 A4 490 A6*2 401 A9 404 AB*4 407 B0*2 406 456 491 B5*3 451 2116 454 BB 458 405 455 457 410*40
windows-1252=20AC 81 201A 192 201E 2026 2020*2 2C6 2030 160 2039 152 8D 17D 8F*2 2018*2 201C*2 2022 2013*2 2DC 2122 161 203A 153 9D 17E 178 A0*60
windows-1253=20AC 81 201A 192 201E 2026 2020*2 88 2030 8A 2039 8C*5 2018*2 201C*2 2022 2013*2 98 2122 9A 203A 9C*5 385*2 A3*7 - AB*4 2015 B0*4 384 B5*3 388*3 BB 38C BD 38E*14 - 3A3*2C -
windows-1254=20AC 81 201A 192 201E 2026 2020*2 2C6 2030 160 2039 152 8D*4 2018*2 201C*2 2022 2013*2 2DC 2122 161 203A 153 9D*2 178 A0*30 11E D1*C 130 15E DF*11 11F F1*C 131 15F FF
windows-1255=20AC 81 201A 192 201E 2026 2020*2 2C6 2030 8A 2039 8C*5 2018*2 201C*2 2022 2013*2 2DC 2122 9A 203A 9C*8 20AA A5*5 D7 AB*F F7 BB*5 5B0*14 5F0*5 - - - - - - - 5D0*1B - - 200E*2 -
windows-1256=20AC 67E 201A 192 201E 2026 2020*2 2C6 2030 679 2039 152 686 698 688 6AF 2018*2 201C*2 2022 2013*2 6A9 2122 691 203A 153 200C*2 6BA A0 60C A2*8 6BE AB*F 61B BB*4 61F 6C1 621*16 D7 637*4 640*4 E0 644 E2 645*4 E7*5 649*2 EE*2 64B*4 F4 64F*2 F7 651 F9 652 FB*2 200E*2 6D2
windows-1257=20AC 81 201A 83 201E 2026 2020*2 88 2030 8A 2039 8C A8 2C7 B8 90 2018*2 201C*2 2022 2013*2 98 2122 9A 203A 9C AF 2DB 9F*2 - A2*3 - A6*2 D8 A9 156 AB*4 C6 B0*8 F8 B9 157 BB*4 E6 104 12E 100 106 C4*2 118 112 10C C9 179 116 122 136 12A 13B 160 143 145 D3 14C D5*3 172 141 15A 16A DC 17B 17D DF 105 12F 101 107 E4*2 119 113 10D E9 17A 117 123 137 12B 13C 161 144 146 F3 14D F5*3 173 142 15B 16B FC 17C 17E 2D9
windows-1258=20AC 81 201A 192 201E 2026 2020*2 2C6 2030 8A 2039 152 8D*4 2018*2 201C*2 2022 2013*2 2DC 2122 9A 203A 153 9D*2 178 A0*23 102 C4*8 300 CD*3 110 D1 309 D3*2 1A0 D6*7 1AF 303 DF*4 103 E4*8 301 ED*3 111 F1 323 F3*2 1A1 F6*7 1B0 20AB FF
windows-874=20AC 81*4 2026 86*B 2018*2 201C*2 2022 2013*2 98*9 E01*3A - - - - E3F*1D - - - -
x-mac-cyrillic=410*20 2020 B0 490 A3 A7 2022 B6 406 AE A9 2122 402 452 2260 403 453 221E B1 2264*2 456 B5 491 408 404 454 407 457 409 459 40A 45A 458 405 AC 221A 192 2248 2206 AB BB 2026 A0 40B 45B 40C 45C 455 2013*2 201C*2 2018*2 F7 201E 40E 45E 40F 45F 2116 401 451 44F 430*1F 20AC'
]

{ #category : 'accessing' }
HTML5Encoding >> declared [
	"Answer the encoding to use for a page that names me in itself. As its first bytes could be read, it is not in UTF-16."

	^ self
]

{ #category : 'decoding' }
HTML5Encoding >> decode: aByteArray from: start [
	"Answer the text of the bytes from this place to the end. I do not look for a byte order mark."

	^ self subclassResponsibility
]

{ #category : 'testing' }
HTML5Encoding >> isUTF16 [

	^ false
]

{ #category : 'accessing' }
HTML5Encoding >> name [
	"Answer my name in the Encoding Standard."

	^ name
]

{ #category : 'initialization' }
HTML5Encoding >> name: aString [

	name := aString
]

{ #category : 'private' }
HTML5Encoding >> placeOfNonASCIIIn: aByteArray from: start [

	| index size |
	size := aByteArray size.
	index := start.
	[ index <= size and: [ (aByteArray at: index) < 128 ] ] whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : 'printing' }
HTML5Encoding >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		print: name
]
