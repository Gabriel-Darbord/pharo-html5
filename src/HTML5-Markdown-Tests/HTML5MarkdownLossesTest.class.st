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
HTML5MarkdownLossesTest >> testThingsWithoutText [

	writer keepNoHTML.
	self assert: 'a<iframe src=x></iframe><video controls>b</video>' gives: 'a' losing: #( '<iframe>' '<video>' ).
	self assert: '<select><option>a</select><textarea>b</textarea>' gives: '' losing: #( '<select>' '<textarea>' )
]
