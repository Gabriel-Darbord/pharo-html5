"
I test the regular expressions of `pattern` attributes. The expected answers are those of `new RegExp('^(?:' + pattern + ')$', 'v')` in Node.
"
Class {
	#name : 'HTML5InputPatternTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Selectors-Tests-Units',
	#package : 'HTML5-Selectors-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5InputPatternTest >> assert: aString matches: anArray [
	"The array has the values that match, then those that do not."

	| pattern |
	pattern := HTML5InputPattern on: aString.
	self assert: aString -> pattern isNotNil equals: aString -> true.
	anArray first do: [ :each | self assert: aString -> each -> (pattern matches: each) equals: aString -> each -> true ].
	anArray second do: [ :each | self assert: aString -> each -> (pattern matches: each) equals: aString -> each -> false ]
]

{ #category : 'tests' }
HTML5InputPatternTest >> testCharacters [

	self
		assert: 'a.c' matches: #( #( 'abc' 'a:c' ) #( 'ac' 'abcd' 'xabc' ) );
		assert: '\d\D\w\W\s\S' matches: #( #( '1a_- x' ) #( 'aa_- x' '1a-- x' ) );
		assert: '\x41\u0042\u{43}\.\/' matches: #( #( 'ABC./' ) #( 'ABCx/' ) ).
	self assert: '\d' matches: {
			#( '7' ).
			{ (String with: (Character value: 16r663)) } }.
	self assert: '\s' matches: {
			{ (String with: (Character value: 16rA0)) }.
			#( 'a' '' ) }
]

{ #category : 'tests' }
HTML5InputPatternTest >> testColon [
	"In a regular expression of Pharo, :isVowel: sends a message to the character."

	self
		assert: ':isVowel:' matches: #( #( ':isVowel:' ) #( 'a' ) );
		assert: 'urn:isbn:\d+' matches: #( #( 'urn:isbn:12' ) #( 'urn:isbn:' ) );
		assert: '[0-9]{2}:[0-9]{2}' matches: #( #( '12:30' ) #( '12-30' ) );
		assert: '[:alpha:]+' matches: #( #( 'p:a' ) #( 'b' ) )
]

{ #category : 'tests' }
HTML5InputPatternTest >> testEdges [

	self
		assert: '^a$|b' matches: #( #( 'a' 'b' ) #( 'ab' ) );
		assert: 'a\b.b\Bb' matches: #( #( 'a-bb' ) #( 'aabb' ) );
		assert: '(?=.*\d)(?=.*[a-z]).{8,}' matches: #( #( 'abcdefg1' ) #( 'abcdefgh' 'abc1' ) );
		assert: '(?!0)\d+' matches: #( #( '10' ) #( '01' ) )
]

{ #category : 'tests' }
HTML5InputPatternTest >> testGroups [

	self
		assert: 'a|ab|' matches: #( #( 'a' 'ab' '' ) #( 'b' ) );
		assert: '(a|ab)(c|bcd)' matches: #( #( 'ac' 'abc' 'abcd' 'abbcd' ) #( 'ab' ) );
		assert: '(?:ab)+' matches: #( #( 'abab' ) #( '' 'aba' ) )
]

{ #category : 'tests' }
HTML5InputPatternTest >> testRepeats [

	self
		assert: 'a*b+c?' matches: #( #( 'b' 'aabbc' ) #( 'ac' 'bcc' ) );
		assert: 'a{2}b{1,2}c{2,}' matches: #( #( 'aabcc' 'aabbccc' ) #( 'abcc' 'aabbbcc' 'aabc' ) );
		assert: 'a*?b+?c??d{1}?' matches: #( #( 'aabbd' 'bcd' ) #( 'ad' ) );
		assert: '(a?)*(b*)+' matches: #( #( '' 'aab' ) #( 'ba' ) )
]

{ #category : 'tests' }
HTML5InputPatternTest >> testSets [

	self
		assert: '[a-c_\-\]]+' matches: #( #( 'a_-]' ) #( 'd' ) );
		assert: '[^a\d]' matches: #( #( 'b' ) #( 'a' '1' '' ) );
		assert: '[[ab]c]+' matches: #( #( 'abc' ) #( 'd' ) );
		assert: '[^]' matches: #( #( 'a' ) #( '' ) );
		assert: '[]' matches: #( #(  ) #( 'a' '' ) )
]

{ #category : 'tests' }
HTML5InputPatternTest >> testTime [
	"Large counts and repeats in repeats do not take long."

	| text |
	text := String new: 1000 withAll: $a.
	self
		assert: 'a{100000}' matches: {
				#(  ).
				{ text } };
		assert: '((a?){1000000}){1000000}' matches: {
				{ (text first: 100) }.
				#( 'b' ) };
		assert: '(a+)+b' matches: {
				{ (text , 'b') }.
				{ text } }
]

{ #category : 'tests' }
HTML5InputPatternTest >> testUnreadable [
	"The first ones are errors in JavaScript too. I do not know the last ones."

	#( '(a' 'a)' '[a' 'a]' 'a{' 'a{x}' 'a{,2}' 'a{2,1}' '*' 'a**' '^*' '\' '\-' '\e' '\x4' '\u{110000}' '[b-a]' '[a-]' '[(]' '[a&&&b]'
	   '(?a)' ) do: [ :each | self assert: each -> (HTML5InputPattern on: each) equals: each -> nil ].
	#( '(a)\1' '(?<n>a)' '(?<=a)b' '(?<!a)b' '\p{L}' '[\w--a]' '[\w&&a]' ) do: [ :each |
		self assert: each -> (HTML5InputPattern on: each) equals: each -> nil ]
]
