"
I test how a selector is read and printed, what an error says, and the specificity.
"
Class {
	#name : 'HTML5SelectorParserTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Selectors-Tests-Units',
	#package : 'HTML5-Selectors-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5SelectorParserTest >> assert: aString at: anInteger expects: anotherString [

	[ HTML5Selector on: aString ]
		on: HTML5SelectorError
		do: [ :error |
				self assert: error source equals: aString.
				^ self assert: aString -> error position -> error expected equals: aString -> anInteger -> anotherString ].
	self fail: aString , ' is no selector'
]

{ #category : 'private' }
HTML5SelectorParserTest >> assert: aString prints: anotherString [

	self assert: aString -> (HTML5Selector on: aString) printString equals: aString -> anotherString.
	self assert: (HTML5Selector on: anotherString) printString equals: anotherString
]

{ #category : 'private' }
HTML5SelectorParserTest >> assert: aString weighs: anArray [

	self assert: aString -> (HTML5Selector on: aString) specificity equals: aString -> anArray
]

{ #category : 'tests' }
HTML5SelectorParserTest >> testAnPlusB [

	#( '2n+1' '2n+1' ' 2n + 1 ' '2n+1' 'ODD' '2n+1' 'even' '2n' '-n+3' '-n+3' '-N- 3' '-n-3' '+n' 'n' '+3' '3' '0n+2' '2' '-0' '0'
	   'n-1' 'n-1' '2n+0' '2n' '99999999999' '2147483647' '-99999999999n-99999999999' '-2147483648n-2147483648' ) pairsDo: [
		:given
		:printed | self assert: ':nth-child(' , given , ')' prints: ':nth-child(' , printed , ')' ].
	#( '+ 2n' '2 n' '2n1' '2n + -1' '2n - +1' '1.5' 'n+' '--n' '2n+1 2' ) do: [ :each |
		self should: [ HTML5Selector on: ':nth-child(' , each , ')' ] raise: HTML5SelectorError ]
]

{ #category : 'tests' }
HTML5SelectorParserTest >> testAttribute [

	self assert: '[ Title = "a" I ]' prints: '[Title="a" i]'.
	self assert: '[a=b]' prints: '[a="b"]'.
	self assert: '[a=''b"\''\\'']' prints: '[a="b\"''\\"]'.
	self assert: '[a|=b s]' prints: '[a|="b" s]'.
	self assert: '[*|a][|b]' prints: '[*|a][b]'.
	#( '~=' '|=' '^=' '$=' '*=' ) do: [ :each | self assert: '[a' , each , '""]' prints: '[a' , each , '""]' ]
]

{ #category : 'tests' }
HTML5SelectorParserTest >> testCombinators [

	self assert: 'a>b+c~d   e' prints: 'a > b + c ~ d e'.
	self assert: '  a  ,b ' prints: 'a, b'.
	self assert: 'a/**/b' at: 6 expects: 'a comma or the end'.
	self assert: 'a/**/.b/* > */ /**/c' prints: 'a.b c'.
	self assert: 'a' , String lf , String tab , 'b' prints: 'a b'
]

{ #category : 'tests' }
HTML5SelectorParserTest >> testCommentEnd [
	"The end of a comment of HTML is a sign of its own, and no name."

	self
		assert: 'p -->b' at: 3 expects: 'a selector';
		assert: '-->b' at: 1 expects: 'a selector';
		assert: '.-->b' at: 2 expects: 'a name';
		assert: ':not(-->b)' at: 6 expects: 'a selector'.
	self assert: 'p-->b' prints: 'p-- > b'.
	self assert: '-- >b' prints: '-- > b'.
	self assert: ':is(-->b, p)' prints: ':is(-->b, p)'
]

{ #category : 'tests' }
HTML5SelectorParserTest >> testDefaultNamespace [
	"Also a compound without a name is in the default namespace. Directly in :is(), :where() and :not(), only a name or an asterisk asks for it."

	| page names |
	page := HTML5Parser parse: '<p id=a class=c></p><svg id=b class=c><g id=c class=c></g></svg>'.
	names := Dictionary newFromPairs: #( '' 'http://www.w3.org/2000/svg' ).
	#( '.c' 'b c' '*.c' 'b c' '*|*.c' 'a b c' '#a' '' '[class]' 'b c' '.c .c' 'c' '*|*:is(.c)' 'a b c' '*|*:is(*.c)' 'b c' '*|*.c:not(#b)'
	   'a c' '*|*.c:not(*#a)' 'a b c' '*|*:where(:root .c)' '' '*|*.c:has(.c)' 'b' ':nth-child(1 of .c)' 'b c' ) pairsDo: [ :text :ids |
			| selector again |
			selector := HTML5Selector on: text namespaces: names.
			again := HTML5Selector on: selector printString namespaces: names.
			self assert: text -> selector printString equals: text -> text.
			{
				selector.
				again } do: [ :each |
				self assert: text -> (' ' join: ((each allIn: page) collect: [ :element | element id ])) equals: text -> ids ] ]
]

{ #category : 'tests' }
HTML5SelectorParserTest >> testErrorMessage [

	[ HTML5Selector on: 'p > .' ]
		on: HTML5SelectorError
		do: [ :error | ^ self assert: error messageText equals: 'Expected a name at 6 in ''p > .''' ].
	self fail
]

{ #category : 'tests' }
HTML5SelectorParserTest >> testErrors [
	"The place is that of the first character that cannot be there."

	self
		assert: '' at: 1 expects: 'a selector';
		assert: 'a,' at: 3 expects: 'a selector';
		assert: '> a' at: 1 expects: 'a selector';
		assert: 'a > > b' at: 5 expects: 'a selector';
		assert: 'a.b*' at: 4 expects: 'a comma or the end';
		assert: 'a{}' at: 2 expects: 'a comma or the end';
		assert: '#1' at: 1 expects: 'an id that does not start with a digit';
		assert: '[a b]' at: 4 expects: 'an operator such as =';
		assert: '[a=]' at: 4 expects: 'a name or a string';
		assert: '[a=b x]' at: 6 expects: 'i, s or a closing bracket';
		assert: 'svg|a' at: 1 expects: 'a prefix that is declared';
		assert: 'p :new-in-2040' at: 3 expects: 'a pseudo-class of the standard';
		assert: 'p::new-in-2040' at: 2 expects: 'a pseudo-element of the standard';
		assert: ':checked()' at: 1 expects: 'no parentheses after this pseudo-class';
		assert: ':not' at: 5 expects: 'an opening parenthesis';
		assert: ':not()' at: 6 expects: 'a selector';
		assert: ':nth-child(x)' at: 12 expects: 'a number, even, odd or a text such as 2n + 1';
		assert: ':nth-child(2 x)' at: 14 expects: 'of or a closing parenthesis';
		assert: ':nth-of-type(2 of a)' at: 16 expects: 'a closing parenthesis';
		assert: ':has(a:has(b))' at: 7 expects: 'no :has() in another one';
		assert: ':not(a::before)' at: 7 expects: 'no pseudo-element in a function';
		assert: '::before a' at: 9 expects: 'the end after a pseudo-element'
]

{ #category : 'tests' }
HTML5SelectorParserTest >> testEscapes [

	| page |
	self assert: '.\31 23' prints: '.\31 23'.
	self assert: '#a\:b\.c' prints: '#a\:b\.c'.
	self assert: '\61 b' prints: 'ab'.
	self assert: '#\0' prints: '#' , (Character value: 16rFFFD) asString.
	self assert: '.\-' prints: '.\-'.
	page := HTML5Parser parse: '<p class="1a x:y" id="ü">'.
	#( '.\31 a' '.\000031a' '.x\:y' '.x\3A y' '#ü' '#\fc' '\70' ) do: [ :each |
		self assert: each -> (page querySelectorAll: each) size equals: each -> 1 ]
]

{ #category : 'tests' }
HTML5SelectorParserTest >> testForgivingList [

	| page |
	page := HTML5Parser parse: '<b></b><i></i>'.
	self assert: (page querySelectorAll: ':is(b, :new, ::before, i)') size equals: 2.
	self assertEmpty: (page querySelectorAll: ':where()').
	#( ':not(b, :new)' ':has(:new)' ':nth-child(1 of :new)' 'b, :new' ':is(b])' ) do: [ :each |
		self should: [ HTML5Selector on: each ] raise: HTML5SelectorError ]
]

{ #category : 'tests' }
HTML5SelectorParserTest >> testNamespaces [

	| page svg names |
	svg := 'http://www.w3.org/2000/svg'.
	page := HTML5Parser parse: '<a></a><svg><a xlink:href=x></a></svg><math></math>'.
	names := Dictionary newFromPairs: {
			         's'.
			         svg }.
	self assert: ((HTML5Selector on: 's|a' namespaces: names) allIn: page) size equals: 1.
	self assert: ((HTML5Selector on: '*|a' namespaces: names) allIn: page) size equals: 2.
	self assert: ((HTML5Selector on: 'a' namespaces: names) allIn: page) size equals: 2.
	self assertEmpty: ((HTML5Selector on: '|a' namespaces: names) allIn: page).
	self assert: (HTML5Selector on: 's|a > s|*' namespaces: names) printString equals: 's|a > s|*'.
	names := Dictionary newFromPairs: {
			         ''.
			         svg.
			         'x'.
			         'http://www.w3.org/1999/xlink' }.
	self assert: ((HTML5Selector on: 'a' namespaces: names) allIn: page) size equals: 1.
	self assert: ((HTML5Selector on: '[x|href]' namespaces: names) allIn: page) size equals: 1.
	self assertEmpty: ((HTML5Selector on: '[href]' namespaces: names) allIn: page)
]

{ #category : 'tests' }
HTML5SelectorParserTest >> testPrinting [

	self assert: 'A:FIRST-child::BEFORE' prints: 'A:first-child::before'.
	self assert: ':before' prints: '::before'.
	self assert: '*.a' prints: '.a'.
	self assert: '*' prints: '*'.
	self assert: ':is(a , b>c)' prints: ':is(a, b > c)'.
	self assert: ':has(> a, +b)' prints: ':has(> a, + b)'.
	self assert: ':nth-last-child( 2 OF a,b)' prints: ':nth-last-child(2 of a, b)'.
	self assert: ':lang( en , "*-CH")' prints: ':lang(en, "*-CH")'.
	self assert: ':DIR(LTR)' prints: ':dir(LTR)'
]

{ #category : 'tests' }
HTML5SelectorParserTest >> testSpecificity [
	"The examples of Selectors 4, 15."

	self
		assert: '*' weighs: #( 0 0 0 );
		assert: 'LI' weighs: #( 0 0 1 );
		assert: 'UL LI' weighs: #( 0 0 2 );
		assert: 'UL OL+LI' weighs: #( 0 0 3 );
		assert: 'H1 + *[REL=up]' weighs: #( 0 1 1 );
		assert: 'UL OL LI.red' weighs: #( 0 1 3 );
		assert: 'LI.red.level' weighs: #( 0 2 1 );
		assert: '#x34y' weighs: #( 1 0 0 );
		assert: '#s12:not(FOO)' weighs: #( 1 0 1 );
		assert: '.foo :is(.bar, #baz)' weighs: #( 1 1 0 );
		assert: ':is(em, #foo)' weighs: #( 1 0 0 );
		assert: '.qux:where(em, #foo#bar#baz)' weighs: #( 0 1 0 );
		assert: ':nth-child(even of li, .item)' weighs: #( 0 2 0 );
		assert: ':not(em, strong#foo)' weighs: #( 1 0 1 );
		assert: 'a, #b, .c' weighs: #( 1 0 0 );
		assert: ':has(> a.b)' weighs: #( 0 1 1 );
		assert: 'a:hover::before' weighs: #( 0 1 2 )
]

{ #category : 'tests' }
HTML5SelectorParserTest >> testSpecificityOfNestedSelectors [
	"Each part is asked one time. When a level asks two times, 1,000 levels never end."

	#( ':is(' ':not(' 'i:is(b, ' ':nth-child(1 of ' ':where(a) :is(' ) with: #( 0 0 1000 0 0 ) do: [ :start :names |
			| text selector |
			text := String streamContents: [ :stream |
					        1000 timesRepeat: [ stream << start ].
					        stream << 'p.new'.
					        1000 timesRepeat: [ stream << ')' ] ].
			selector := HTML5Selector on: text.
			self should: [ selector specificity ] notTakeMoreThan: 1 second.
			self assert: start -> selector specificity equals: start -> {
					0.
					((start beginsWith: ':nth')
						 ifTrue: [ 1001 ]
						 ifFalse: [ 1 ]).
					(names + 1) } ]
]

{ #category : 'tests' }
HTML5SelectorParserTest >> testUnfinished [
	"The end of the text closes what is open, as at the end of a style sheet."

	self assert: '[a="b' prints: '[a="b"]'.
	self assert: ':is(a, :not(b' prints: ':is(a, :not(b))'.
	self assert: 'a /* b' prints: 'a'
]
