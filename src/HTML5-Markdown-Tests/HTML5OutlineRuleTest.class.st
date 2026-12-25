"
I test the rules that a program gives to a writer.
"
Class {
	#name : 'HTML5OutlineRuleTest',
	#superclass : 'HTML5WriterTestCase',
	#category : 'HTML5-Markdown-Tests-Units',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Units'
}

{ #category : 'tests' }
HTML5OutlineRuleTest >> testKeepAsHTML [

	writer keepAsHTML: 'table, i'.
	self assert: '<table><tr><th>a</table><i class=x>b</i>' gives: '<table><tbody><tr><th>a</th></tr></tbody></table>¶¶<i>b</i>'.
	writer := HTML5MarkdownWriter new.
	writer
		keepNoHTML;
		keepAsHTML: 'sub'.
	self assert: 'a<sub>b</sub><sup>c</sup>' gives: 'a<sub>b</sub>c' losing: #( '<sup>' )
]

{ #category : 'tests' }
HTML5OutlineRuleTest >> testLaterRuleCounts [

	writer
		on: 'b'
		do: [ :element | '1' ];
		on: '.x'
		do: [ :element | '2' ].
	self assert: '<b class=x>a</b> <b>c</b>' gives: '2 1'
]

{ #category : 'tests' }
HTML5OutlineRuleTest >> testLeaveOut [

	writer leaveOut: 'nav, .ad'.
	self assert: '<nav>a</nav>b <i class=ad>c</i>d' gives: 'b d' losing: #(  )
]

{ #category : 'tests' }
HTML5OutlineRuleTest >> testRuleForABlock [

	writer
		on: 'div'
		do: [ :element :content |
				String streamContents: [ :stream |
						stream
							nextPutAll: ':::';
							lf;
							nextPutAll: content;
							lf;
							nextPutAll: ':::' ] ].
	self assert: 'a<div>b<p>c<ul><li>d</ul></div>e<ul><li><div>x</div></ul>' gives: 'a¶¶:::¶b¶¶c¶¶- d¶:::¶¶e¶¶- :::¶  x¶  :::'
]

{ #category : 'tests' }
HTML5OutlineRuleTest >> testRuleForAnElementThatIsNotShown [

	writer
		on: 'script[type^=math]'
		do: [ :element | '$' , element text , '$' ].
	self assert: 'a <script type="math/tex">x_1</script><script>y</script>' gives: 'a $x_1$'
]

{ #category : 'tests' }
HTML5OutlineRuleTest >> testRuleInARule [

	writer
		on: 'b'
		do: [ :element :content | '(' , content , ')' ];
		on: 'i'
		do: [ :element :content | '{' , content , '}' ].
	self assert: '<b>a<i>b<b>c</b></i></b>' gives: '(a{b(c)})'
]

{ #category : 'tests' }
HTML5OutlineRuleTest >> testRuleInTextForPeople [

	writer := HTML5TextWriter new.
	writer
		on: 'b'
		do: [ :element :content | content asUppercase ].
	self assert: 'a <b>b</b>' gives: 'a B'
]

{ #category : 'tests' }
HTML5OutlineRuleTest >> testRuleThatAnswersNil [

	writer
		on: 'a'
		do: [ :element | (element attributeAt: 'href') = 'x' ifTrue: [ 'X' ] ].
	self assert: '<a href=x>a</a> <a href=y>b</a>' gives: 'X [b](y)'
]

{ #category : 'tests' }
HTML5OutlineRuleTest >> testRuleWithContent [

	writer
		on: 'b'
		do: [ :element :content | '<<' , content , '>>' ].
	self assert: 'x <b>a<i>b</i></b> *<b></b>' gives: 'x <<a*b*>> *<<>>'
]

{ #category : 'tests' }
HTML5OutlineRuleTest >> testRuleWithOtherLineEnds [
	"The lines of Pharo end with a carriage return."

	{
		String cr.
		String crlf.
		String lf } do: [ :end |
			writer := self newWriter.
			writer
				on: 'div'
				do: [ :element | 'a' , end , 'b' , end , 'c' ].
			self assert: '<ul><li><div></div></ul>' gives: '- a¶  b¶  c'.
			self assert: '<blockquote><div></div></blockquote>' gives: '> a¶> b¶> c' ]
]

{ #category : 'tests' }
HTML5OutlineRuleTest >> testWrongSelector [

	self should: [ writer leaveOut: 'b[' ] raise: HTML5SelectorError
]
