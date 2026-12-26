"
I test the parts of the Markdown of GitHub: tables, strikethrough and task lists.
"
Class {
	#name : 'HTML5MarkdownTablesTest',
	#superclass : 'HTML5WriterTestCase',
	#category : 'HTML5-Markdown-Tests-Units',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Units'
}

{ #category : 'tests' }
HTML5MarkdownTablesTest >> testAlignment [

	self
		assert: '<table><tr><th align=left>a<th align=center>b<th align=right>c<th>d<tr><td>1<td>2<td>3<td>4</table>'
		gives: '| a | b | c | d |¶| :-- | :-: | --: | --- |¶| 1 | 2 | 3 | 4 |'
]

{ #category : 'tests' }
HTML5MarkdownTablesTest >> testBlockInAnInlineElementOfACell [
	"The table stays HTML, as with a block directly in the cell."

	| head |
	head := '<table><thead><tr><th>a</th></tr></thead><tbody><tr><td>'.
	#( '<a href="x"><p>b</p></a>' '<button><div>b</div></button>' '<span>b<i><section>c</section></i></span>'
	   '<span><div></div></span>' '<p>b</p>' ) do: [ :each |
			| html |
			writer := self newWriter.
			writer keepAllHTML.
			html := head , each , '</td></tr></tbody></table>'.
			self assert: html gives: html losing: #(  ).
			html := '<table><thead><tr><th>' , each , '</th></tr></thead></table>'.
			self assert: html gives: html losing: #(  ) ].
	writer := self newWriter.
	self assert: head , '<a href=x><p>b</p></a></table>' gives: '| a |¶| --- |¶| [b](x) |'
]

{ #category : 'tests' }
HTML5MarkdownTablesTest >> testCaption [

	self assert: '<table><caption>t</caption><tr><th>a</table>' gives: 't¶¶| a |¶| --- |'
]

{ #category : 'tests' }
HTML5MarkdownTablesTest >> testCellOverColumns [

	self
		assert: '<table><tr><td>a<td colspan=2>b</table>'
		gives: '<table><tbody><tr><td>a</td><td colspan="2">b</td></tr></tbody></table>'
		losing: #(  ).
	writer keepNoHTML.
	self assert: '<table><tr><td>a<td colspan=2>b</table>' gives: '|  |  |¶| --- | --- |¶| a | b |' losing: #( '<td colspan=''2''>' )
]

{ #category : 'tests' }
HTML5MarkdownTablesTest >> testEmptyTable [

	self assert: '<table></table>a' gives: 'a'
]

{ #category : 'tests' }
HTML5MarkdownTablesTest >> testItemsInCells [
	"An item is a block also without the list around it. A term or a summary is only a text then."

	self assert: '<table><tr><td><li>a</table>' gives: '<table><tbody><tr><td><li>a</li></td></tr></tbody></table>' losing: #(  ).
	self assert: '<table><tr><td>a<dd>b</table>' gives: '|  |¶| --- |¶| a<br>b |' losing: #(  ).
	self assert: '<table><tr><td><summary>a</summary></table>' gives: '|  |¶| --- |¶| a |' losing: #(  ).
	writer keepNoHTML.
	self assert: '<table><tr><td><li>a</table>' gives: '- a' losing: #( '<table>' )
]

{ #category : 'tests' }
HTML5MarkdownTablesTest >> testLinesInCells [

	self assert: '<table><tr><th>a<tr><td>b<br>c<tr><td><p>d<p>e</table>' gives: '| a |¶| --- |¶| b<br>c |¶| d<br>e |'.
	writer keepNoHTML.
	self assert: '<table><tr><th>a<tr><td>b<br>c</table>' gives: '| a |¶| --- |¶| b c |'
]

{ #category : 'tests' }
HTML5MarkdownTablesTest >> testShortRow [
	"A reader of GitHub adds the cells that are missing."

	self assert: '<table><tr><td>a<tr><td>b<td>c</table>' gives: '|  |  |¶| --- | --- |¶| a |¶| b | c |'
]

{ #category : 'tests' }
HTML5MarkdownTablesTest >> testSignsInCells [

	self
		assert: '<table><tr><th>a|b<tr><td><code>c|d</code><tr><td><a href="x|y">e</a></table>'
		gives: '| a\|b |¶| --- |¶| `c\|d` |¶| [e](x\|y) |'
]

{ #category : 'tests' }
HTML5MarkdownTablesTest >> testStrikethrough [

	self assert: '<del>a</del>' gives: '~~a~~'.
	self assert: 'a <s>b</s> c' gives: 'a ~~b~~ c'.
	self assert: '<s>a</s><del>b</del>' gives: '~~a~~<del>b</del>'
]

{ #category : 'tests' }
HTML5MarkdownTablesTest >> testTableInTable [

	self
		assert: '<table><tr><td><table><tr><td>a</table></table>'
		gives: '<table><tbody><tr><td><table><tbody><tr><td>a</td></tr></tbody></table></td></tr></tbody></table>'
		losing: #(  ).
	writer keepNoHTML.
	self assert: '<table><tr><td><table><tr><td>a</table></table>' gives: '|  |¶| --- |¶| a |' losing: #( '<table>' )
]

{ #category : 'tests' }
HTML5MarkdownTablesTest >> testTableWithoutHeader [

	self assert: '<table><tr><td>a<td>b</table>' gives: '|  |  |¶| --- | --- |¶| a | b |'
]

{ #category : 'tests' }
HTML5MarkdownTablesTest >> testTaskList [

	self assert: '<ul><li><input type=checkbox checked>a<li><input type=checkbox> b</ul>' gives: '- [x] a¶- [ ] b'.
	self assert: 'a<input type=checkbox>' gives: 'a<input type="checkbox">'
]

{ #category : 'tests' }
HTML5MarkdownTablesTest >> testTaskWithoutText [
	"For GitHub it is no task when no text follows in the same line."

	self assert: '<ul><li><input type=checkbox checked></ul>' gives: '- <input type="checkbox" checked="">' losing: #(  ).
	self assert: '<ul><li><input type=checkbox><pre>a</pre></ul>' gives: '- <input type="checkbox">¶¶  ```¶  a¶  ```' losing: #(  ).
	self assert: '<ul><li><input type=checkbox><ul><li>a</ul></ul>' gives: '- <input type="checkbox">¶¶  - a' losing: #(  ).
	self assert: '<ul><li><input type=checkbox><h2>a</h2></ul>' gives: '- <input type="checkbox">¶¶  ## a' losing: #(  ).
	writer keepNoHTML.
	self assert: '<ul><li><input type=checkbox></ul>' gives: '-' losing: #( '<input>' ).
	self assert: '<ul><li><input type=checkbox><h2>a</h2></ul>' gives: '- ## a' losing: #( '<input>' ).
	self assert: '<ul><li><input type=checkbox>a</ul>' gives: '- [ ] a' losing: #(  )
]

{ #category : 'tests' }
HTML5MarkdownTablesTest >> testWithoutGitHub [

	writer isGitHub: false.
	self
		assert: '<table><tr><td>a<td>b</table><del>c</del><ul><li><input type=checkbox>d</ul>'
		gives: '<table><tbody><tr><td>a</td><td>b</td></tr></tbody></table>¶¶<del>c</del>¶¶- <input type="checkbox">d'.
	writer keepNoHTML.
	self
		assert: '<table><tr><td>a<td>b</table><del>c</del><ul><li><input type=checkbox>d</ul>'
		gives: 'a¶¶b¶¶c¶¶- d'
		losing: #( '<table>' '<del>' '<input>' )
]
