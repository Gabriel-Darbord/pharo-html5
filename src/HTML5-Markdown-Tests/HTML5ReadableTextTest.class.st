"
I test the text for people.
"
Class {
	#name : 'HTML5ReadableTextTest',
	#superclass : 'HTML5WriterTestCase',
	#category : 'HTML5-Markdown-Tests-Units',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5ReadableTextTest >> newWriter [

	^ HTML5TextWriter new
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testAddressWithLineEnds [

	self assert: '<a href="x&#10;y&#13;z">a</a>' gives: 'a [1]¶¶[1] xyz'
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testCode [

	self assert: '<pre>a  b¶  c</pre><code>d</code>' gives: 'a  b¶  c¶¶d'
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testDescriptions [

	self assert: '<dl><dt>a<dd>b</dl>' gives: 'a¶    b'
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testHeadings [

	self assert: '<h1>Title</h1><h2>Two</h2><h3>Three</h3>a' gives: 'Title¶=====¶¶Two¶---¶¶Three¶¶a'
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testImages [

	self assert: '<img src=x alt=cat> <img src=y>' gives: '[cat]' losing: #( '<img>' )
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testLinksAsNotes [

	self
		assert: '<a href="/x">b</a> <a href="/x">c</a> <a href="/y">d</a> <a href="https://example.org">https://example.org</a>'
		gives: 'b [1] c [1] d [2] https://example.org¶¶[1] /x¶[2] /y'
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testLists [

	self assert: '<ul><li>a<ul><li>b</ul><li>c</ul>' gives: '- a¶  - b¶- c'.
	self assert: '<ol start=9><li>a<li>b</ol>' gives: '9. a¶10. b'.
	writer bullet: '* '.
	self assert: '<ul><li>a' gives: '* a'
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testNoWidth [

	| line |
	line := String new: 200 withAll: $a.
	line at: 100 put: Character space.
	writer width: nil.
	self assert: '<p>' , line , '<br>b' gives: line , '¶b'
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testOtherLinkStyles [

	writer linkStyle: #inline.
	self assert: '<a href="/x">b</a>, <a href="mailto:a@example.org">a@example.org</a>' gives: 'b </x>, a@example.org'.
	writer linkStyle: #none.
	self assert: '<a href="/x">b</a>' gives: 'b'
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testSignsStay [
	"No sign has a meaning here, so none gets a backslash."

	self assert: '<p>*a* # [b](c) 1. &lt;d> \</p>' gives: '*a* # [b](c) 1. <d> \'
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testStruckText [

	self assert: 'a <del>b</del>' gives: 'a b' losing: #( '<del>' )
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testTable [

	self
		assert: '<table><tr><th>Name<th align=right>N<tr><td>a<td>10<tr><td>bcd<td>5</table>'
		gives: 'Name   N¶----  --¶a     10¶bcd    5'
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testTableThatIsTooWide [

	writer width: 12.
	self
		assert: '<table><tr><th>Name<th>What<tr><td>Something<td>Something else<tr><td>a<td>b</table>'
		gives: 'Name:¶Something¶What:¶Something¶else¶¶Name: a¶What: b'
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testTaskWithoutText [
	"A person sees the box also without a text."

	self assert: '<ul><li><input type=checkbox checked></ul>' gives: '- [x]' losing: #(  )
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testWidth [

	writer width: 24.
	self
		assert:
		'<p>The quick brown fox jumps over anextremelylongandlonelyword here<blockquote>The quick brown fox jumps<ul><li>over the lazy dog, it says</ul></blockquote>'
		gives:
		'The quick brown fox¶jumps over¶anextremelylongandlonelyword¶here¶¶> The quick brown fox¶> jumps¶>¶> - over the lazy dog,¶>   it says'
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testWidthDeepInLists [
	"There is always room for some characters."

	writer width: 24.
	self assert: '<ul><li><ul><li><ul><li>The quick brown fox' gives: '- - - The quick brown fox'
]

{ #category : 'tests' }
HTML5ReadableTextTest >> testWrongStyles [

	self
		should: [ writer width: 0 ]
		raise: Error
		whoseDescriptionIncludes: 'needs a place'
		description: 'A line of no characters'.
	self
		should: [ writer linkStyle: #numbered ]
		raise: Error
		whoseDescriptionIncludes: 'no such style'
		description: 'A style of Markdown'
]
