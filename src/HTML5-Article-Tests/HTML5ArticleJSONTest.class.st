"
I test the reader of JSON, with texts that are right and texts that are not.
"
Class {
	#name : 'HTML5ArticleJSONTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Article-Tests-Units',
	#package : 'HTML5-Article-Tests',
	#tag : 'Units'
}

{ #category : 'tests' }
HTML5ArticleJSONTest >> testDeep [
	"A page must not fill the memory with lists in lists."

	| text |
	text := [ :depth | (String new: depth withAll: $[) , (String new: depth withAll: $]) ].
	self assert: (HTML5ArticleJSON read: (text value: 100) ifInvalid: [ #invalid ]) isArray.
	self assert: (HTML5ArticleJSON read: (text value: 100000) ifInvalid: [ #invalid ]) equals: #invalid
]

{ #category : 'tests' }
HTML5ArticleJSONTest >> testInvalid [

	#( '' ' ' 'nul' 'nulll' 'undefined' '01' '+1' '1.' '.5' '1e' '-' '"' '"a' '"\x"' '"\u12g4"' '"\u12' '[1,]' '[,]' '[1 2]' '[' ']'
	   '{' '{"a"}' '{"a":}' '{a:1}' '{"a":1,}' '{"a":1 "b":2}' '1 2' '[1] x' '''a''' 'NaN' ) do: [ :each |
		self assert: each -> (HTML5ArticleJSON read: each ifInvalid: [ #invalid ]) equals: each -> #invalid ].
	self assert: (HTML5ArticleJSON read: (String with: $" with: Character lf with: $") ifInvalid: [ #invalid ]) equals: #invalid
]

{ #category : 'tests' }
HTML5ArticleJSONTest >> testNumbers [
	"No fact of a page needs a fraction. Such a number stays as it is written, because one like 1e999999999 fills the memory."

	self assert: (HTML5ArticleJSON read: '[1.5, 2e3, -0.25E-1, 7]' ifInvalid: [ nil ]) equals: #( '1.5' '2e3' '-0.25E-1' 7 )
]

{ #category : 'tests' }
HTML5ArticleJSONTest >> testValid [

	{
		('null' -> nil).
		('true' -> true).
		(' false ' -> false).
		('0' -> 0).
		('-12' -> -12).
		('""' -> '').
		('"a\"\\\/b"' -> 'a"\/b').
		('"\u00e9\ud83d\ude00"' -> (String with: (Character value: 16rE9) with: (Character value: 16r1F600))).
		('"\n\t"' -> (String with: Character lf with: Character tab)).
		('[]' -> #(  )).
		('[1, [2], {}]' -> {
			 1.
			 #( 2 ).
			 Dictionary new }).
		('{"a": {"b": null}, "a": 2}' -> (Dictionary with: 'a' -> 2)) } do: [ :each |
		self assert: each key -> (HTML5ArticleJSON read: each key ifInvalid: [ #invalid ]) equals: each ]
]
