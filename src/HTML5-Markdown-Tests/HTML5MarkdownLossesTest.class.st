"
I test what becomes of the elements that Markdown has no form for, and what a writer reports as lost.
"
Class {
	#name : 'HTML5MarkdownLossesTest',
	#superclass : 'HTML5WriterTestCase',
	#category : 'HTML5-Markdown-Tests-Units',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Units'
}

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testAllHTML [

	writer keepAllHTML.
	self assert: '<p class=x>a</p><!--c--><b title=y>b</b>' gives: '<p class="x">a</p>¶¶<!--c-->¶¶<b title="y">b</b>' losing: #(  )
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testAttributesOfLists [

	writer keepNoHTML.
	self
		assert: '<ol type=a reversed><li value=3>a<li>b</ol>'
		gives: '1. a¶2. b'
		losing: #( '<ol reversed=''''>' '<ol type=''a''>' '<li value=''3''>' )
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testCodeWithoutText [

	self assert: '<pre><img src=x alt=a></pre>' gives: '![a](x)' losing: #(  ).
	self assert: '<pre><input value=a></pre>' gives: '<input value="a">' losing: #(  ).
	self assert: '<pre><svg><circle/></svg></pre>' gives: '' losing: #( '<svg>' ).
	self assert: '<pre></pre>' gives: '' losing: #(  ).
	writer keepNoHTML.
	self assert: '<pre><img src=x alt=a></pre>' gives: '![a](x)' losing: #(  ).
	self assert: '<pre><textarea>b</textarea></pre>' gives: '' losing: #( '<textarea>' )
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testCommentInOneLine [

	writer keepAllHTML.
	self assert: '<p>a<!--b¶c--></p>' gives: 'a<!--b¶c-->' losing: #(  ).
	self assert: '<h1>a<!--b¶c--></h1>' gives: '# a' losing: { ('<!--b¶c-->' copyReplaceAll: '¶' with: String lf) }
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testElementOfALoss [

	| page |
	page := HTML5Parser parse: 'H<sub>2</sub>O'.
	writer keepNoHTML.
	writer textOf: page.
	self assert: writer losses size equals: 1.
	self assert: writer losses first element identicalTo: (page querySelector: 'sub').
	self deny: writer losses first isAttribute
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testEmptyLinesInHTML [
	"No reference can stand for a line feed in a script or a comment. An empty line ends the HTML around them, but not a script of its own."

	writer keepAllHTML.
	self assert: '<p>x</p><script>a¶¶*b*</script>' gives: 'x¶¶<script>a¶¶*b*</script>' losing: #(  ).
	self assert: '<div>a<script>b¶*c*</script></div>' gives: '<div>a<script>b¶*c*</script></div>' losing: #(  ).
	self assert: '<div>a<script>b¶¶*c*</script></div>' gives: '<div>a<script></script></div>' losing: #( '<script>' ).
	self
		assert: '<div>a<!--b¶ ¶*c*--></div>'
		gives: '<div>a</div>'
		losing: { ('<!--b¶ ¶*c*-->' copyReplaceAll: '¶' with: String lf) }
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testHiddenElements [
	"They are losses also in an element that stays HTML, or in code."

	self assert: 'a<p hidden>b</p>' gives: 'a' losing: #( '<p>' ).
	self assert: '<button>a<b hidden>b</b></button>' gives: '<button>a</button>' losing: #( '<b>' ).
	self assert: '<button>a<script>b</script></button>' gives: '<button>a</button>' losing: #(  ).
	self assert: '<code>a<span hidden>b</span></code>' gives: '`a`' losing: #( '<span>' ).
	self assert: '<pre>a<p hidden>b</pre>' gives: '```¶a¶```' losing: #( '<p>' ).
	self assert: '<pre>a<script>b</script></pre>' gives: '```¶a¶```' losing: #(  )
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testInlineElementsTogether [
	"An empty line between them would be a space."

	writer keepAllHTML.
	self assert: '<div><i><p>a</p>b</i><i>c<p>d</p></i></div>' gives: '<div><i><p>a</p>b</i><i>c<p>d</p></i></div>' losing: #(  ).
	self
		assert: '<ul><li><i><p>a</p>b</i><i>c<p>d</p></i></li></ul>'
		gives: '<ul>¶¶<li><i><p>a</p>b</i><i>c<p>d</p></i></li>¶¶</ul>'
		losing: #(  ).
	self assert: '<div><i><p>a</p></i> <i><p>b</p></i></div>' gives: '<div>¶¶<i>¶¶a¶¶</i>¶¶<i>¶¶b¶¶</i>¶¶</div>' losing: #(  )
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testLineFeedAfterAnInlineTag [
	"A second line feed would end the HTML there, and the text after it would be Markdown."

	writer keepAllHTML.
	self assert: '<a href=x>¶1. a<p>b</p></a>' gives: '<a href="x">¶1. a<p>b</p></a>' losing: #(  ).
	self assert: '<a href=x>¶¶[k]: /u<p>b</p></a>' gives: '<a href="x">¶[k]: /u<p>b</p></a>' losing: #(  ).
	self assert: '<span>*a*<div>b</div></span>' gives: '<span>¶*a*<div>b</div></span>' losing: #(  )
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testLinesAfterAnEndTag [
	"The end tag of a script ends the HTML of a pre as well."

	writer keepAllHTML.
	self
		assert: '<pre><b>a</b><script>b</script><script>c¶*d*</script></pre>'
		gives: '<pre><b>a</b><script>b</script><script></script></pre>'
		losing: #( '<script>' ).
	self assert: '<div><style>a</pre>¶¶*b*</style></div>' gives: '<div>¶¶<style></style>¶¶</div>' losing: #( '<style>' )
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testLinkWithNothingToSee [

	self assert: '<a href=x><input></a>' gives: '[<input>](x)' losing: #(  ).
	writer keepNoHTML.
	self assert: '<a href=x><input></a>' gives: '' losing: #( '<input>' '<a>' )
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testLossesAreThoseOfTheLastText [

	writer keepNoHTML.
	self assert: '<sub>a</sub>' gives: 'a' losing: #( '<sub>' ).
	self assert: 'a' gives: 'a' losing: #(  )
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testMeaningfulHTML [
	"What a browser does not show is left out, and so are attributes that are only for style sheets and scripts."

	self assert: 'H<sub class=x>2</sub>O' gives: 'H<sub>2</sub>O' losing: #(  ).
	self assert: '<p class=x id=y>a</p><!--b-->' gives: 'a' losing: #(  ).
	self assert: '<dl><dt>a<dd>b</dl>' gives: '<dl>¶¶<dt>a</dt>¶<dd>b</dd>¶¶</dl>' losing: #(  ).
	self assert: '<iframe src=x></iframe>' gives: '<iframe src="x"></iframe>' losing: #(  )
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testNoHTML [

	writer keepNoHTML.
	self assert: 'H<sub>2</sub>O <mark>a</mark>' gives: 'H2O a' losing: #( '<sub>' '<mark>' ).
	self assert: '<dl><dt>a<dd>b</dl>' gives: 'a¶¶b' losing: #( '<dl>' ).
	self assert: '<ruby>a<rt>b</rt></ruby>' gives: 'a(b)' losing: #( '<ruby>' ).
	self assert: '<details><summary>a</summary>b</details>' gives: 'a¶¶b' losing: #( '<details>' )
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testScriptInALine [
	"Its signs would be Markdown there, and no reference can stand for them."

	writer keepAllHTML.
	self assert: 'a <script>b</script>' gives: 'a <script>b</script>' losing: #(  ).
	self assert: 'a <script>b*</script>' gives: 'a <script></script>' losing: #( '<script>' ).
	self assert: 'a <button><script>b*</script></button>' gives: 'a <button><script></script></button>' losing: #( '<script>' )
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testSpacesInAnEmptyLine [
	"A reader leaves them out in an item."

	writer keepAllHTML.
	self assert: '<p>x</p><!--a¶ ¶b-->' gives: 'x¶¶<!--a¶ ¶b-->' losing: #(  ).
	self
		assert: '<ul><li><p>c</p><!--a¶ ¶b--></li><li><p>d</p></li></ul>'
		gives: '- c¶¶- d'
		losing: { ('<!--a¶ ¶b-->' copyReplaceAll: '¶' with: String lf) }
]

{ #category : 'tests' }
HTML5MarkdownLossesTest >> testThingsWithoutText [

	writer keepNoHTML.
	self assert: 'a<iframe src=x></iframe><video controls>b</video>' gives: 'a' losing: #( '<iframe>' '<video>' ).
	self assert: '<select><option>a</select><textarea>b</textarea>' gives: '' losing: #( '<select>' '<textarea>' )
]
