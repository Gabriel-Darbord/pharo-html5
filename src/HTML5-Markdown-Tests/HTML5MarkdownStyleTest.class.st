"
I test the styles that a program can choose for its Markdown, and the base of relative addresses.
"
Class {
	#name : 'HTML5MarkdownStyleTest',
	#superclass : 'HTML5WriterTestCase',
	#category : 'HTML5-Markdown-Tests-Units',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Units'
}

{ #category : 'tests' }
HTML5MarkdownStyleTest >> testBase [

	writer base: 'https://example.org/a/'.
	self
		assert: '<a href="../b">b</a> <img src=c alt=c> <a href="#d">d</a> <sub><a href=e>e</a></sub>'
		gives: '[b](https://example.org/b) ![c](https://example.org/a/c) [d](#d) <sub>[e](https://example.org/a/e)</sub>'
]

{ #category : 'tests' }
HTML5MarkdownStyleTest >> testBaseOfThePage [

	self assert: '<base href="https://example.org/x/"><a href=b>b</a>' gives: '[b](https://example.org/x/b)'.
	self assert: '<a href=b>b</a>' gives: '[b](b)'.
	writer base: 'https://example.org/a/'.
	self assert: '<base href="/x/"><a href=b>b</a>' gives: '[b](https://example.org/x/b)'
]

{ #category : 'tests' }
HTML5MarkdownStyleTest >> testBullet [

	writer bullet: '*   '.
	self assert: '<ul><li>a<li>b<p>c</ul>' gives: '*   a¶¶*   b¶¶    c'.
	self assert: '<ul><li>a</ul><ul><li>b</ul>' gives: '*   a¶¶-   b'
]

{ #category : 'tests' }
HTML5MarkdownStyleTest >> testEmphasisMarks [

	writer
		emphasisMark: '_';
		strongMark: '__'.
	self assert: '<i>a</i> <b>b</b> c<i>d</i>' gives: '_a_ __b__ c*d*'
]

{ #category : 'tests' }
HTML5MarkdownStyleTest >> testFence [

	writer fence: '~~~~'.
	self assert: '<pre>~~~~</pre>' gives: '~~~~~¶~~~~¶~~~~~'
]

{ #category : 'tests' }
HTML5MarkdownStyleTest >> testHeadingStyle [

	writer headingStyle: #setext.
	self assert: '<h1>ab</h1><h2>c</h2><h3>d</h3>' gives: 'ab¶===¶¶c¶---¶¶### d'
]

{ #category : 'tests' }
HTML5MarkdownStyleTest >> testLineBreakStyle [

	writer lineBreakStyle: #spaces.
	self assert: 'a<br>b' gives: 'a  ¶b'
]

{ #category : 'tests' }
HTML5MarkdownStyleTest >> testLinkStyle [

	writer linkStyle: #numbered.
	self assert: '<a href=x title=t>a</a> <a href=x title=t>b</a> <a href=y>c</a>' gives: '[a][1] [b][1] [c][2]¶¶[1]: x "t"¶[2]: y'.
	writer linkStyle: #collapsed.
	self assert: '<a href=x>a</a> <a href=y>a</a> <a href=x>a</a>' gives: '[a][] [a][1] [a][]¶¶[a]: x¶[1]: y'
]

{ #category : 'tests' }
HTML5MarkdownStyleTest >> testNumberMark [

	writer numberMark: ')  '.
	self assert: '<ol><li>a</ol><ol><li>b</ol>' gives: '1)  a¶¶1.  b'
]

{ #category : 'tests' }
HTML5MarkdownStyleTest >> testRuleMark [

	writer ruleMark: '* * *'.
	self assert: 'a<hr>' gives: 'a¶¶* * *'
]

{ #category : 'tests' }
HTML5MarkdownStyleTest >> testShortcutLinks [
	"A label of one letter can be the box of a task, and a parenthesis after a label would make it a link with an address."

	writer linkStyle: #shortcut.
	self assert: '<a href=x>ab</a>. <a href=y>cd</a>(e) <a href=z>x</a>' gives: '[ab]. [cd][](e) [x][]¶¶[ab]: x¶[cd]: y¶[x]: z'
]

{ #category : 'tests' }
HTML5MarkdownStyleTest >> testSpacesInCode [

	self assert: '<code>a  b</code>' gives: '`a b`'.
	writer preservesSpacesInCode: true.
	self assert: '<code>a  b</code>' gives: '`a  b`'
]

{ #category : 'tests' }
HTML5MarkdownStyleTest >> testStylesThatMarkdownDoesNotHave [

	{
		(#bullet: -> #( '' '-' '. ' '-      ' )).
		(#numberMark: -> #( '.' '- ' )).
		(#fence: -> #( '``' '`~`' '---' )).
		(#ruleMark: -> #( '--' '*-*' ' ***' )).
		(#emphasisMark: -> #( '**' '+' )).
		(#strongMark: -> #( '*' )).
		(#headingStyle: -> #( #underlined )).
		(#codeStyle: -> #( #none )).
		(#lineBreakStyle: -> #( #tab )).
		(#linkStyle: -> #( #notes )) } do: [ :setting |
			setting value do: [ :each |
					self
						should: [ writer perform: setting key with: each ]
						raise: Error
						whoseDescriptionIncludes: 'no such style'
						description: setting key , each printString ] ].
	self assert: '<ul><li>a' gives: '- a'
]
