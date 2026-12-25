"
I test the Markdown of each kind of element, and which characters get a backslash.
"
Class {
	#name : 'HTML5MarkdownTest',
	#superclass : 'HTML5WriterTestCase',
	#category : 'HTML5-Markdown-Tests-Units',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Units'
}

{ #category : 'tests' }
HTML5MarkdownTest >> testCarriageReturns [
	"A reader takes one for the end of a line."

	self assert: '<ul><li><pre>a&#13;b</pre></ul>' gives: '- ```¶  a¶  b¶  ```'.
	self assert: '<blockquote><pre>a&#13;&#10;b</pre></blockquote>' gives: '> ```¶> a¶> b¶> ```'
]

{ #category : 'tests - blocks' }
HTML5MarkdownTest >> testCodeBlocks [

	self assert: '<pre><code class="language-st">a¶  b¶</code></pre>' gives: '```st¶a¶  b¶```'.
	self assert: '<pre>```</pre>' gives: '````¶```¶````'.
	self assert: '<pre>a <b>c</b></pre>' gives: '```¶a c¶```'.
	writer codeStyle: #indented.
	self assert: '<pre>a</pre>' gives: '    a'.
	self assert: '<ul><li>b<pre>a</pre>' gives: '- b¶  ```¶  a¶  ```'.
	self assert: '<pre>a</pre><ol start=2><li>b' gives: '```¶a¶```¶¶2. b'
]

{ #category : 'tests - inlines' }
HTML5MarkdownTest >> testEmphasis [

	self assert: '<em>a</em> <strong>b</strong>' gives: '*a* **b**'.
	self assert: 'a<em> b </em>c' gives: 'a *b* c'.
	self assert: '<b><i>a</i></b>' gives: '**_a_**'.
	self assert: '<b><b>a</b></b>' gives: '**a**'.
	self assert: '<b></b>a' gives: 'a'.
	self assert: '<b>a</b><b>b</b>' gives: '**a**__b__'.
	self assert: 'a<b>.b</b>' gives: 'a<b>.b</b>'
]

{ #category : 'tests - inlines' }
HTML5MarkdownTest >> testEmphasisOverBlocks [

	self assert: '<b><p>a<p>b</b>' gives: '**a**¶¶**b**'
]

{ #category : 'tests - blocks' }
HTML5MarkdownTest >> testHeadings [

	self assert: '<h1>a</h1><h6>b</h6>' gives: '# a¶¶###### b'.
	self assert: '<h1>a<br>b</h1>' gives: 'a\¶b¶==='.
	self assert: '<h3>a<br>b</h3>' gives: '### a<br>b'.
	self assert: '<h2>a #</h2>' gives: '## a \#'.
	self assert: '<h2></h2>a' gives: 'a'
]

{ #category : 'tests - inlines' }
HTML5MarkdownTest >> testImages [

	self assert: '<img src=a alt="b ¶ c">' gives: '![b c](a)'.
	self assert: '<a href=x><img src=a alt=b></a>' gives: '[![b](a)](x)'.
	self assert: '<img alt=b>' gives: 'b'
]

{ #category : 'tests - inlines' }
HTML5MarkdownTest >> testInlineCode [

	self assert: '<code>a *b* &amp;amp;</code>' gives: '`a *b* &amp;`'.
	self assert: '<code>a`b</code>' gives: '``a`b``'.
	self assert: '<code>`</code>' gives: '`` ` ``'.
	self assert: '<code>a<b>b</b></code>' gives: '<code>a**b**</code>'.
	self assert: '<code>a</code><code>b</code>' gives: '`a`<code>b</code>'
]

{ #category : 'tests - blocks' }
HTML5MarkdownTest >> testLineBreaks [

	self assert: '<p>a<br>b<br>' gives: 'a\¶b'.
	self assert: '<p>a<br><br>b' gives: 'a\¶\¶b'.
	self assert: '<p><b>a<br></b>b' gives: '**a**\¶b'
]

{ #category : 'tests' }
HTML5MarkdownTest >> testLineBreaksInCode [

	self assert: '<code>a<br>b</code>' gives: '<code>a\¶b</code>'.
	writer keepNoHTML.
	self assert: '<code>a<br>b</code>' gives: '`a b`'
]

{ #category : 'tests - inlines' }
HTML5MarkdownTest >> testLinks [

	self assert: '<a href="/b" title="c &quot;d&quot;">a</a>' gives: '[a](/b "c \"d\"")'.
	self assert: '<a href="b c">a</a>' gives: '[a](<b c>)'.
	self assert: '<a href="b(">a</a>' gives: '[a](b\()'.
	self assert: '<a href="https://a.b/">https://a.b/</a>' gives: '<https://a.b/>'.
	self assert: '<a href="mailto:a@b.c">a@b.c</a>' gives: '<a@b.c>'.
	self assert: '<a name=x>a</a>' gives: 'a'.
	self assert: '<a href=b>[a]</a>' gives: '[\[a\]](b)'
]

{ #category : 'tests - blocks' }
HTML5MarkdownTest >> testLists [

	self assert: '<ul><li>a<li>b' gives: '- a¶- b'.
	self assert: '<ul><li><p>a<li><p>b' gives: '- a¶¶- b'.
	self assert: '<ol start=9><li>a<li>b' gives: '9. a¶10. b'.
	self assert: '<ol><li>a<ul><li>b</ul><li>c' gives: '1. a¶   - b¶2. c'.
	self assert: '<ul><li>a</ul><ul><li>b</ul>' gives: '- a¶¶* b'.
	self assert: '<ul><li><li>b' gives: '-¶- b'.
	self assert: '<li>a</li><li>b</li>' gives: '- a¶- b'
]

{ #category : 'tests - blocks' }
HTML5MarkdownTest >> testListsInLists [
	"The Markdown of a list that a list may not have directly in it."

	self assert: '<ul><li>a</li><ul><li>b</ul></ul>' gives: '- a¶  - b'.
	self assert: '<ul><li><ul><li>a' gives: '- - a'.
	self assert: '<ul><li>a<ol start=3><li>b' gives: '- a¶¶  3. b'
]

{ #category : 'tests - escapes' }
HTML5MarkdownTest >> testNoNeedlessBackslash [

	#( '2 * 3 * 4' 'snake_case_name' '1986 was a year' 'a # b' 'a - b' '[x] a' 'a | b' 'AT&T & more' '1.5' '-5' '#tag' 'a > b'
	   '3 < 4' '!' 'a!' '(a)' 'a \ b' ) do: [ :each | self assert: each gives: each ]
]

{ #category : 'tests - inlines' }
HTML5MarkdownTest >> testOtherElements [

	self assert: 'H<sub class=x>2</sub>O' gives: 'H<sub>2</sub>O'.
	self assert: '<q>a</q>' gives: '“a”'.
	self assert: '<script>a</script><style>b</style><!--c-->d' gives: 'd'.
	self assert: '<details><summary>a</summary>b *c*</details>' gives: '<details>¶¶<summary>a</summary>¶¶b \*c\*¶¶</details>'
]

{ #category : 'tests - blocks' }
HTML5MarkdownTest >> testParagraphs [

	self assert: '<p>a<p>b' gives: 'a¶¶b'.
	self assert: '<div>a<div>b</div>c</div>' gives: 'a¶¶b¶¶c'.
	self assert: '<p>  a 	 b  <p> </p>' gives: 'a b'.
	self assert: '' gives: ''
]

{ #category : 'tests - blocks' }
HTML5MarkdownTest >> testQuotes [

	self assert: '<blockquote>a<p>b</blockquote>c' gives: '> a¶>¶> b¶¶c'.
	self assert: '<blockquote>a<blockquote>b' gives: '> a¶>¶> > b'.
	self assert: '<ul><li>a<blockquote>b' gives: '- a¶  > b'
]

{ #category : 'tests' }
HTML5MarkdownTest >> testRuleAfterANumberAndABullet [
	"After the number, bullets with a line of the same sign are only a line for a reader."

	self assert: '<ol><li><ul><li><hr></ul></ol>' gives: '1. - ***'.
	writer ruleMark: '---'.
	self assert: '<ol><li><ul><li><hr></ul></ol>' gives: '1. - ___'.
	self assert: '<blockquote><ul><li><hr></ul></blockquote>' gives: '> - ___'.
	self assert: '<ul><li><ol><li><hr></ol></ul>' gives: '- 1. ---'.
	self assert: '<ol><li><ul><li><ul><li><ul><li></ul></ul></ul></ol>' gives: '1. - - *'
]

{ #category : 'tests - blocks' }
HTML5MarkdownTest >> testRules [

	self assert: 'a<hr>b' gives: 'a¶¶***¶¶b'.
	self assert: '<ul><li><hr>' gives: '- ***'.
	writer ruleMark: '- - -'.
	self assert: '<ul><li><hr>' gives: '- ___'
]

{ #category : 'tests - escapes' }
HTML5MarkdownTest >> testSignsAtTheStartOfALine [

	self assert: '# a' gives: '\# a'.
	self assert: '1. a' gives: '1\. a'.
	self assert: '- a' gives: '\- a'.
	self assert: '&gt; a' gives: '\> a'.
	self assert: '***' gives: '\*\*\*'.
	self assert: '```' gives: '\`\`\`'.
	self assert: '~~~' gives: '\~\~\~'.
	self assert: 'a<br>---' gives: 'a\¶\---'.
	self assert: '&lt;div>' gives: '\<div>'.
	self assert: '[a]: b' gives: '\[a]: b'.
	self assert: '<ul><li>[ ] a' gives: '- \[ ] a'.
	self assert: '<ul><li>-' gives: '- \-'
]

{ #category : 'tests - escapes' }
HTML5MarkdownTest >> testSignsInALine [

	self assert: '*a*' gives: '\*a\*'.
	self assert: 'a `b`' gives: 'a \`b`'.
	self assert: '&lt;b>' gives: '\<b>'.
	self assert: '[a](b)' gives: '[a\](b)'.
	self assert: '&amp;amp;' gives: '\&amp;'.
	self assert: '\*' gives: '\\*'.
	self assert: '~~a~~' gives: '\~\~a\~\~'.
	self assert: '!<a href=b>a</a>' gives: '\![a](b)'.
	self assert: '``<code>a</code>' gives: '\`\``a`'
]
