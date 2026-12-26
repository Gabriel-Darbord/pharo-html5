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

{ #category : 'private' }
HTML5ArticleGrowthTest >> attributes: aNumber value: aString [
	"Answer so many attributes with different names and the same value."

	^ String streamContents: [ :stream |
			  1 to: aNumber do: [ :index |
					  stream nextPutAll: ' data-a'.
					  index printOn: stream.
					  stream
						  nextPut: $=;
						  nextPutAll: aString ] ]
]

{ #category : 'running' }
HTML5ArticleGrowthTest >> defaultTimeLimit [
	"A slow computer needs more than the ten seconds of SUnit."

	^ 3 minutes
]

{ #category : 'private' }
HTML5ArticleGrowthTest >> pages [

	^ self pagesInRow , self pagesInDepth , self pagesAroundText , self pagesWithAttributes
]

{ #category : 'private' }
HTML5ArticleGrowthTest >> pagesAroundText [
	"Most are deeper than the count, because in a page of 4,000 a walk to the bottom from each element is still fast."

	| nested text |
	text := self repeat: '<p>Some words, and more words.</p>' times: 60.
	nested := [ :start :middle :end :depth |
	          [ :count |
		          '<title>Some long title</title><article>' , text , (self repeat: start times: count * depth) , middle
		          , (self repeat: end times: count * depth) , text ] ].
	^ {
		  (#nestedDivsAroundMenu -> (nested
			    value: '<div>'
			    value: '<div class=sidebar>' , (self repeat: 'Some words ' times: 20) , '</div>' , text
			    value: '</div>'
			    value: 10)).
		  (#nestedDivsAroundWord -> (nested value: '<div>' value: 'Note' value: '</div>' value: 4)).
		  (#nestedHeadings -> (nested value: '<div><h1>' value: 'Note' value: '</h1></div>' value: 4)).
		  (#nestedHeadingsAndLongTitle -> [ :count |
			   '<title>' , (self repeat: 'Word ' times: count) , '</title><article>' , text , (self repeat: '<div><h1>a' times: count)
			   , (self repeat: '</h1></div>' times: count) , text ]).
		  (#nestedAsidesAroundFootnotes
		   -> (nested value: '<aside>Us' value: '<ol class=footnotes><li>Note</ol>' value: '</aside>' value: 4)).
		  (#nestedLinksAroundFootnotes
		   -> (nested value: '<div><a href=/>Us</a>' value: '<ol class=footnotes><li>Note</ol>' value: '</div>' value: 4)) }
]

{ #category : 'private' }
HTML5ArticleGrowthTest >> pagesInDepth [

	| nested |
	nested := [ :start :end |
	          [ :count | (self repeat: start times: count) , 'Some words, and more.' , (self repeat: end times: count) ] ].
	^ {
		  (#nestedDivs -> (nested value: '<div>' value: '</div>')).
		  (#nestedDivsWithText -> (nested value: '<div>Some words, and more.' value: '</div>')).
		  (#nestedSpans -> (nested value: '<span>' value: '</span>')).
		  (#nestedLists -> (nested value: '<ul><li>Some words, and more.' value: '</ul>')).
		  (#nestedTables -> (nested value: '<table><tr><td>Some words, and more.' value: '</table>')) }
]

{ #category : 'private' }
HTML5ArticleGrowthTest >> pagesInRow [
	"Each block makes the HTML of a page with so many repetitions."

	| text |
	text := self repeat: '<p>Some words, and more words.</p>' times: 60.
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
		  (#times -> [ :count | text , '<div hidden>' , (self repeat: '<time></time>' times: count * 8) ]) }
]

{ #category : 'private' }
HTML5ArticleGrowthTest >> pagesWithAttributes [
	"One element has many attributes."

	| text page |
	text := self repeat: '<p>Some words, and more words.</p>' times: 60.
	page := [ :start :value :end | [ :count | text , start , (self attributes: count * 8 value: value) , end , text ] ].
	^ {
		  (#attributesOfBoxes -> [ :count |
			   | box |
			   box := '<div' , (self attributes: count * 8 value: 'x') , '>'.
			   box , box , text ]).
		  (#attributesOfImage -> (page value: '<p><img' value: 'a.png' value: '></p>')).
		  (#attributesOfPicture -> (page value: '<picture' value: 'a.png' value: '><img src=b.png></picture>')).
		  (#attributesOfImagesAroundNoscript -> [ :count |
			   | names |
			   names := self attributes: count * 4 value: 'b.png'.
			   text , '<p><img' , (self attributes: count * 4 value: 'a.png') , '><noscript><img src=b.png' , names
			   , (names copyReplaceAll: 'data' with: 'data-old-data') , '></noscript></p>' , text ]) }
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
