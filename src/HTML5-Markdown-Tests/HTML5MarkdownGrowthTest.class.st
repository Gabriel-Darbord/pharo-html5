"
I check that strange pages have a text, and that no writer needs a time that grows with the square of a page.
"
Class {
	#name : 'HTML5MarkdownGrowthTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Markdown-Tests-Units',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5MarkdownGrowthTest >> assertSteadyOn: aBlock [
	"The block makes the HTML of a page of about so many elements. The large page has twenty times those of the small one: a time that grows with the square is 400 times as long."

	| small large |
	small := HTML5Parser parse: (aBlock value: 1000).
	large := HTML5Parser parse: (aBlock value: 20000).
	self writings do: [ :each |
			| shortest |
			shortest := [ :page | ((1 to: 3) collect: [ :time | [ each value value: page ] timeToRunWithoutGC ]) min ].
			self assert: each key -> ((shortest value: large) <= (100 * ((shortest value: small) max: 1))) equals: each key -> true ]
]

{ #category : 'accessing' }
HTML5MarkdownGrowthTest >> defaultTimeLimit [
	"A slow computer needs more than the ten seconds of SUnit."

	^ 2 minutes
]

{ #category : 'private' }
HTML5MarkdownGrowthTest >> repeat: aString times: anInteger [

	^ String new: aString size * anInteger streamContents: [ :stream | anInteger timesRepeat: [ stream nextPutAll: aString ] ]
]

{ #category : 'tests - pages' }
HTML5MarkdownGrowthTest >> testBrokenPages [

	{
		('<b><p>a</b>b' -> '**a**b').
		('<li>a<td>b' -> '- ab').
		('<a href=x>a<a href=y>b' -> '[a](x)[b](y)').
		('<table>a<tr>b<td>c' -> ('ab<lf><lf>|  |<lf>| --- |<lf>| c |' copyReplaceAll: '<lf>' with: String lf)).
		('<h1>a<h2>b' -> ('# a<lf><lf>## b' copyReplaceAll: '<lf>' with: String lf)).
		('<p>a</div></p></b>b' -> ('a<lf><lf>b' copyReplaceAll: '<lf>' with: String lf)).
		('a<' -> 'a<') } do: [ :each | self assert: each key -> (HTML5Parser parse: each key) markdown equals: each ]
]

{ #category : 'tests - growth' }
HTML5MarkdownGrowthTest >> testDeepElements [
	"Lists and quotes are not here: each level puts its sign before each line inside it, so their Markdown itself grows with the square."

	#( '<div>' '<span>' '<b><i>' '<sub>' '<div><b>' ) do: [ :each |
		self assertSteadyOn: [ :size | (self repeat: each times: size) , 'a' ] ]
]

{ #category : 'tests - pages' }
HTML5MarkdownGrowthTest >> testEmptyPages [

	#( '' '   ' '<!doctype html>' '<!-- a -->' '<p></p>' '<ul></ul>' '<table></table>' '<b></b>' '<br>' '<pre></pre>' '<script>a</script>' )
		do: [ :each |
				| page |
				page := HTML5Parser parse: each.
				self assert: each -> page markdown equals: each -> ''.
				self assert: each -> page readableText equals: each -> '' ]
]

{ #category : 'tests - growth' }
HTML5MarkdownGrowthTest >> testManyElements [

	#( '<p>a <b>b</b>' '<li>a' 'a<br>' '<b>a</b> ' '*a [' '<a href=x>a</a> ' '<pre>a</pre>' '<ul><li>a</ul>' '<sub>a</sub>'
	   '<h2>a</h2>' '<blockquote>a</blockquote>' ) do: [ :each | self assertSteadyOn: [ :size | self repeat: each times: size ] ]
]

{ #category : 'tests - growth' }
HTML5MarkdownGrowthTest >> testRowsAndCells [

	self assertSteadyOn: [ :size | '<table>' , (self repeat: '<tr><td>a<td>b' times: size) ].
	self assertSteadyOn: [ :size | '<table><tr>' , (self repeat: '<td>a' times: size) ]
]

{ #category : 'tests - pages' }
HTML5MarkdownGrowthTest >> testTableOfFiftyThousandRows [

	| page lines |
	page := HTML5Parser parse: '<table><tr><th>a<th>b' , (self repeat: '<tr><td>1<td>2' times: 50000).
	lines := page markdown lines.
	self assert: lines size equals: 50002.
	self assert: lines last equals: '| 1 | 2 |'.
	self assert: page readableText lines size equals: 50002.
	self assert: page body innerText lines size equals: 50001
]

{ #category : 'tests - pages' }
HTML5MarkdownGrowthTest >> testTenThousandLevels [

	#( '<div>' '<b>' '<span>' '<sub>' '<table><tr><td>' '<ul><li>' '<blockquote>' ) do: [ :each |
			| page |
			page := HTML5Parser parse: (self repeat: each times: 10000) , 'a'.
			self writings do: [ :writing |
				self assert: each -> writing key -> ((writing value value: page) includes: $a) equals: each -> writing key -> true ] ]
]

{ #category : 'private' }
HTML5MarkdownGrowthTest >> writings [

	^ {
		  (#innerText -> [ :page | page body innerText ]).
		  (#readableText -> [ :page | page readableText ]).
		  (#markdown -> [ :page | page markdown ]).
		  (#keepNoHTML -> [ :page |
			   HTML5MarkdownWriter new
				   keepNoHTML;
				   textOf: page ]).
		  (#keepAllHTML -> [ :page |
			   HTML5MarkdownWriter new
				   keepAllHTML;
				   textOf: page ]) }
]
