"
I test that the time to read a page grows with the page, and not with its square. A page with 10 times more elements may take up to 40 times longer, because the computer can be busy; with the square it would take 100 times longer.
"
Class {
	#name : 'HTML5ArticleGrowthTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Article-Tests-Units',
	#package : 'HTML5-Article-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5ArticleGrowthTest >> assertSteady: aBlock [

	| reader shortest |
	reader := HTML5ArticleReader new address: 'https://example.org/'.
	shortest := [ :page | ((1 to: 3) collect: [ :time | [ aBlock value: reader value: page ] timeToRunWithoutGC ]) min ].
	self pages do: [ :each |
			| small large |
			small := shortest value: (HTML5Parser parse: (each value value: 400)).
			large := shortest value: (HTML5Parser parse: (each value value: 4000)).
			self assert: each key -> (large <= (40 * (small max: 5))) equals: each key -> true ]
]

{ #category : 'running' }
HTML5ArticleGrowthTest >> defaultTimeLimit [
	"A slow computer needs more than the ten seconds of SUnit."

	^ 3 minutes
]

{ #category : 'private' }
HTML5ArticleGrowthTest >> pages [
	"Each block makes the HTML of a page with so many repetitions. The menu is ten times deeper, because in a page of 4,000 a walk to the bottom from each element is still fast."

	| nested |
	nested := [ :start :end |
	          [ :count | (self repeat: start times: count) , 'Some words, and more.' , (self repeat: end times: count) ] ].
	^ {
		  (#paragraphs -> [ :count | self repeat: '<p>Some words, and more words, make a sentence.</p>' times: count ]).
		  (#breaks -> [ :count | '<div>' , (self repeat: 'Some words, and more.<br><br>' times: count) ]).
		  (#links -> [ :count | '<div>' , (self repeat: '<a href=x>Some words, and more.</a> ' times: count) ]).
		  (#images
		   -> [ :count | self repeat: '<p><img data-src=a.png class=lazy><noscript><img src=a.png></noscript>Text</p>' times: count ]).
		  (#sections
		   -> [ :count | self repeat: '<div class=comment><h2>Head</h2><p>Some words, and more words.</p></div>' times: count ]).
		  (#rows -> [ :count | '<table>' , (self repeat: '<tr><td>Some words<td>and more, and more' times: count) , '</table>' ]).
		  (#items -> [ :count | '<ul>' , (self repeat: '<li>Some words, and more, and more' times: count) , '</ul>' ]).
		  (#emptyElements -> [ :count | self repeat: '<div><p></p></div>' times: count ]).
		  (#nestedDivs -> (nested value: '<div>' value: '</div>')).
		  (#nestedDivsWithText -> (nested value: '<div>Some words, and more.' value: '</div>')).
		  (#nestedSpans -> (nested value: '<span>' value: '</span>')).
		  (#nestedDivsAroundMenu
		   -> [ :count |
			   | text |
			   text := self repeat: '<p>Some words, and more words.</p>' times: 60.
			   '<article>' , text , (self repeat: '<div>' times: count * 10) , '<div class=sidebar>' , (self repeat: 'Some words ' times: 20)
			   , '</div>' , text , (self repeat: '</div>' times: count * 10) , text ]).
		  (#nestedLists -> (nested value: '<ul><li>Some words, and more.' value: '</ul>')).
		  (#nestedTables -> (nested value: '<table><tr><td>Some words, and more.' value: '</table>')) }
]

{ #category : 'private' }
HTML5ArticleGrowthTest >> repeat: aString times: aNumber [

	^ String new: aString size * aNumber streamContents: [ :stream | aNumber timesRepeat: [ stream nextPutAll: aString ] ]
]

{ #category : 'tests' }
HTML5ArticleGrowthTest >> testExplain [

	self assertSteady: [ :reader :page | reader explain: page ]
]

{ #category : 'tests' }
HTML5ArticleGrowthTest >> testIsProbablyArticle [

	self assertSteady: [ :reader :page | reader isProbablyArticle: page ]
]

{ #category : 'tests' }
HTML5ArticleGrowthTest >> testRead [

	self assertSteady: [ :reader :page | reader read: page ]
]

{ #category : 'tests' }
HTML5ArticleGrowthTest >> testText [

	self assertSteady: [ :reader :page | HTML5ArticleLines of: page body ]
]
