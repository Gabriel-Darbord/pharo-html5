"
I test what is found in small pages, one rule at a time: what stays in an article, what is left out, and what is repaired. HTML5ArticlePagesTest has the real pages.
"
Class {
	#name : 'HTML5ArticleReaderTest',
	#superclass : 'TestCase',
	#instVars : [
		'reader'
	],
	#category : 'HTML5-Article-Tests-Units',
	#package : 'HTML5-Article-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5ArticleReaderTest >> assert: aString becomes: another [
	"In an article, the first HTML must give the second."

	| html start |
	html := (self contentOf: aString) html.
	start := '<div><article>' , self words.
	self assert: (html beginsWith: start).
	self
		assert: (html copyFrom: start size + 1 to: html size - self words size - '</article></div>' size)
		equals: another withUnixLineEndings
]

{ #category : 'private' }
HTML5ArticleReaderTest >> assertKept: aString [

	self assert: aString becomes: aString
]

{ #category : 'private' }
HTML5ArticleReaderTest >> contentOf: aString [
	"Answer the content of the article that is made of the string and of enough text."

	^ (reader read: (HTML5Parser parse: '<article>' , self words , aString , self words , '</article>')) content
]

{ #category : 'running' }
HTML5ArticleReaderTest >> setUp [

	super setUp.
	reader := HTML5ArticleReader new address: 'https://example.org/a/page.html'
]

{ #category : 'tests - repairing' }
HTML5ArticleReaderTest >> testAddresses [

	self
		assert: '<p>See <a href="../b?c#d">this page</a> of the site.</p>'
		becomes: '<p>See <a href="https://example.org/b?c#d">this page</a> of the site.</p>';
		assert: '<p><img src=x.png srcset="x.png 1x, y.png 2x"></p>'
		becomes:
			'<p><img src="https://example.org/a/x.png" srcset="https://example.org/a/x.png 1x, https://example.org/a/y.png 2x"></p>'.
	reader address: nil.
	self assertKept: '<p>See <a href="../b">this page</a> of the site.</p>'
]

{ #category : 'tests - finding' }
HTML5ArticleReaderTest >> testArticleIsTable [

	| page |
	page := HTML5Parser parse: '<table><tr><th>Name<th>Words<tr><td>A<td>' , self words , '<tr><td>B<td>' , self words , '</table>'.
	self assert: ((reader read: page) content elementsNamed: 'th') size equals: 2.
	self assert: (reader read: page) content firstChild name equals: 'table'
]

{ #category : 'tests - repairing' }
HTML5ArticleReaderTest >> testBaseElement [

	| article |
	article := reader read: (HTML5Parser parse:
			            '<base href=//other.org/x/><article>' , self words
			            , '<p>Go to <a href=y>this page</a> and <a href=#z>this place</a>.</article>').
	self
		assert: ((article content elementsNamed: 'a') collect: [ :each | each attributeAt: 'href' ] as: Array)
		equals: #( 'https://other.org/x/y' 'https://other.org/x/#z' )
]

{ #category : 'tests - finding' }
HTML5ArticleReaderTest >> testContentHasItsOwnNodes [

	| page article |
	page := HTML5Parser parse: '<article>' , self words , '</article>'.
	article := reader read: page.
	self assert: article content parent isNil.
	article content attributeAt: 'id' put: 'x'.
	self assert: article content class equals: HTML5Element.
	self assertEmpty: (page elementsSelect: [ :each | each id = 'x' ])
]

{ #category : 'tests - finding' }
HTML5ArticleReaderTest >> testDirection [

	self assert: (reader read: (HTML5Parser parse: '<body dir=rtl><article>' , self words)) direction equals: 'rtl'.
	self assert: (reader read: (HTML5Parser parse: '<article>' , self words)) direction equals: nil
]

{ #category : 'tests - finding' }
HTML5ArticleReaderTest >> testDocumentMessages [

	| page |
	page := HTML5Parser parse: '<title>Bees</title><article>' , self words , self words , '</article>'.
	self assert: page isProbablyArticle.
	self assert: page article title equals: 'Bees'.
	self assert: (HTML5Parser parse: '') article equals: nil
]

{ #category : 'tests - finding' }
HTML5ArticleReaderTest >> testJoinsNeighbours [
	"Some sites put each part of the text into an element of its own."

	| article |
	article := reader read: (HTML5Parser parse:
			            '<main><section>' , self words , self words , '</section><div class=ad-break>Buy this</div><section>' , self words
			            , self words , '</section></main>').
	self assert: (article content elementsNamed: 'p') size equals: 4.
	self deny: (article text includesSubstring: 'Buy')
]

{ #category : 'tests - cleaning' }
HTML5ArticleReaderTest >> testKeepsFigures [

	self assertKept: '<figure><img src="https://example.org/a.png" alt="A cat"><figcaption>A cat</figcaption></figure>'
]

{ #category : 'tests - cleaning' }
HTML5ArticleReaderTest >> testKeepsPartsOfText [

	self
		assertKept: '<h2>A heading</h2>';
		assertKept: '<h3>A <em>smaller</em> one</h3>';
		assertKept: '<ul><li>One thing</li><li>Another thing</li></ul>';
		assertKept: '<ol><li>One thing</li></ol>';
		assertKept: '<dl><dt>Word</dt><dd>What it means</dd></dl>';
		assertKept: '<blockquote><p>Said by somebody</p></blockquote>';
		assertKept: '<pre><code>a := 1.
	b := 2.</code></pre>';
		assertKept: '<p>A note<sup id="r1"><a href="#n1">1</a></sup></p>';
		assertKept: '<ol><li id="n1">The note. <a href="#r1">Back</a></li></ol>'
]

{ #category : 'tests - cleaning' }
HTML5ArticleReaderTest >> testKeepsTablesOfData [

	self assertKept:
		'<table><caption>Cats</caption><thead><tr><th>Name</th><th>Legs</th></tr></thead><tbody><tr><td>Tom</td><td>4</td></tr></tbody></table>'
]

{ #category : 'tests - cleaning' }
HTML5ArticleReaderTest >> testKeptClasses [

	reader keptClasses: #( 'caption' ).
	self assert: '<p class="big caption">Text</p>' becomes: '<p class="caption">Text</p>'
]

{ #category : 'tests - finding' }
HTML5ArticleReaderTest >> testLayoutWithTables [
	"The cell with the menu goes. The table was not one of data, so its best part is a div."

	| cell |
	cell := '<td>' , self words , self words , '</td>'.
	self
		assert:
		(reader read: (HTML5Parser parse: '<table><tr><td class=menu><a href=/>Home</a>' , cell , '<tr><td>End</table>')) content html
		equals: '<div><div>' , cell , '</div></div>'.
	self
		assert: (reader read: (HTML5Parser parse: '<table><tr><td class=menu><a href=/>Home</a>' , cell , '</table>')) content html
		equals: '<div><div><tbody><tr>' , cell , '</tr></tbody></div></div>'
]

{ #category : 'tests - repairing' }
HTML5ArticleReaderTest >> testLazyImages [

	self
		assert: '<p><img data-src="b.png"></p>' becomes: '<p><img data-src="b.png" src="https://example.org/a/b.png"></p>';
		assert: '<p><img src="data:image/gif;base64,R0lGODlhAQABAAAAACw=" data-original="b.jpg"></p>'
		becomes: '<p><img data-original="b.jpg" src="https://example.org/a/b.jpg"></p>'.
	self
		assert: ((self contentOf: '<p><img src=wait.gif><noscript><img src=/c.png></noscript></p>') elementsNamed: 'img') first html
		equals: '<img src="https://example.org/c.png" data-old-src="wait.gif">'
]

{ #category : 'tests - finding' }
HTML5ArticleReaderTest >> testLeastLength [
	"With a smaller number, the reader does not try the looser rules for a short article."

	| page |
	page := HTML5Parser parse:
		        '<div class=sidebar><p>Another text, which is somewhat longer than the article.</div><article><p>A short text, but one that is an article.</article>'.
	self assert: (reader explain: page) rules equals: 'Too little was found, so names did not exclude an element.'.
	reader leastLength: 20.
	self assert: (reader explain: page) rules equals: 'All the rules were used.'.
	self assert: (reader read: page) text equals: 'A short text, but one that is an article.'
]

{ #category : 'tests - cleaning' }
HTML5ArticleReaderTest >> testLeavesControls [

	self
		assert: '<form><input name=mail><button>Send</button></form>' becomes: '';
		assert: '<div><button>Share</button></div>' becomes: '';
		assert: '<select><option>One</select>' becomes: '';
		assert: '<aside>Read this too</aside>' becomes: '';
		assert: '<div class="share"><a href=/x>Send it to a friend</a></div>' becomes: '';
		assert: '<style>p {}</style><script>x</script><!-- note -->' becomes: ''
]

{ #category : 'tests - cleaning' }
HTML5ArticleReaderTest >> testLeavesHiddenElements [

	#( '<p hidden>No</p>' '<p style="display:none">No</p>' '<p style="Display : NONE !important">No</p>'
	   '<p aria-hidden=true>No</p>' '<div role=dialog aria-modal=true>No</div>' ) do: [ :each | self assert: each becomes: '' ].
	self assert: '<p style="display:none;display:block">Yes</p>' becomes: '<p>Yes</p>'
]

{ #category : 'tests - cleaning' }
HTML5ArticleReaderTest >> testLeavesListsOfLinks [

	self assert: '<div><a href=/1>One more story to read</a> <a href=/2>And another one</a></div>' becomes: ''
]

{ #category : 'tests - finding' }
HTML5ArticleReaderTest >> testLeavesWhatIsAroundTheArticle [

	| article |
	article := reader read: (HTML5Parser parse:
			            '<header>Top</header><div class=sidebar>' , self words , '</div><nav><a href=/>Home</a></nav><div id=story>'
			            , self words , self words , '</div><footer>End</footer>').
	self assert: article content html equals: '<div><div id="story">' , self words , self words , '</div></div>'
]

{ #category : 'tests - finding' }
HTML5ArticleReaderTest >> testLineOfTheAuthorIsNotInAShortArticle [
	"The reader tries four times, because the text is short."

	| article |
	article := (HTML5Parser parse: '<p class=byline>Ada Winter</p><p>It snowed today.') article.
	self assert: article author equals: 'Ada Winter'.
	self assert: article text equals: 'It snowed today.'
]

{ #category : 'tests - finding' }
HTML5ArticleReaderTest >> testLinesWithoutParagraphs [
	"The page has only breaks."

	| line article |
	line := 'Some words, and more words, make a sentence. '.
	article := reader read:
		           (HTML5Parser parse: '<div>' , line , '<br><br>' , line , '<br>' , line , '<br> <br><br>' , line , '</div>').
	self assert: (article content elementsNamed: 'p') size equals: 3.
	self assert: article text lines size equals: 4
]

{ #category : 'tests - repairing' }
HTML5ArticleReaderTest >> testLinksToScripts [

	self assert: '<p>Do <a href=" JavaScript:go()">this</a> or that.</p>' becomes: '<p>Do this or that.</p>'
]

{ #category : 'tests - finding' }
HTML5ArticleReaderTest >> testLooserRules [
	"The only text of the page has the class of a sidebar."

	| page explanation |
	page := HTML5Parser parse: '<div class=sidebar>' , self words , '</div>'.
	explanation := reader explain: page.
	self assert: explanation article content html equals: '<div>' , self words , '</div>'.
	self assert: explanation rules equals: 'Too little was found, so names did not exclude an element.'
]

{ #category : 'tests - finding' }
HTML5ArticleReaderTest >> testNoArticle [

	#( '' '<p></p>' '<frameset><frame>' '<script>var words;</script>' '<p hidden>Hidden' ) do: [ :each |
			| page |
			page := HTML5Parser parse: each.
			self assert: each -> (reader read: page) equals: each -> nil.
			self deny: (reader isProbablyArticle: page) ]
]

{ #category : 'tests - cleaning' }
HTML5ArticleReaderTest >> testOneTitle [
	"The title is not in the content, because the article has it. A second heading like it stays."

	| page |
	page := HTML5Parser parse:
		        '<title>Bees in the garden</title><article><h1>Bees in the garden</h1>' , self words , '<h2>Bees in the garden</h2>'
		        , self words , '</article>'.
	self assert: ((reader read: page) content elementsSelect: [ :each | #( h1 h2 ) includes: each name ]) size equals: 1
]

{ #category : 'tests - finding' }
HTML5ArticleReaderTest >> testPageIsNotChanged [

	| page html |
	page := HTML5Parser parse:
		        '<title>T</title><div class=menu>M</div><article><h1>T</h1>' , self words , '<img data-src=a.png></article>'.
	html := page html.
	self assert: (reader read: page) isNotNil.
	self assert: (reader explain: page) article isNotNil.
	self assert: page html equals: html
]

{ #category : 'tests - cleaning' }
HTML5ArticleReaderTest >> testRemovesLooks [

	self
		assert: '<p align=center style="color: red" class=x>Text</p>' becomes: '<p>Text</p>';
		assert: '<p><font color=red>Text</font></p>' becomes: '<p><span color="red">Text</span></p>'
]

{ #category : 'tests - finding' }
HTML5ArticleReaderTest >> testTextInManySmallElements [

	| line article |
	line := '<span>Some words, and more words,</span> <b>make</b> <span>a sentence. </span>'.
	article := reader read: (HTML5Parser parse:
			            '<div class=nav><a href=/>Home</a></div><div>'
			            , (String new join: ((1 to: 20) collect: [ :each | '<div>' , line , '</div>' ])) , '</div>').
	self assert: article text lines size equals: 20.
	self assert: article text lines first equals: 'Some words, and more words, make a sentence.'
]

{ #category : 'tests - finding' }
HTML5ArticleReaderTest >> testTextWithoutSpaces [

	| line page article |
	line := '这是一个句子，里面有很多字，但是没有空格，所以每个字都很重要。'.
	page := HTML5Parser parse:
		        '<ul><li><a href=/>首页</a></ul><div class=text>'
		        , (String new join: ((1 to: 8) collect: [ :each | '<p>' , line , line , '</p>' ])) , '</div>'.
	self assert: (reader isProbablyArticle: page).
	article := reader
		           leastLength: 100;
		           read: page.
	self assert: article text lines size equals: 8.
	self assert: article text lines first equals: line , line
]

{ #category : 'tests - videos' }
HTML5ArticleReaderTest >> testVideoHostIsTheWholeHost [

	#( 'https://youtube.com.evil.example/x' 'https://evil.example/https://www.youtube.com/x'
	   'https://user@evil.example/youtube.com' 'https://evil.example#youtube.com' 'https://notyoutube.com/x'
	   'youtube.com/x' 'javascript://youtube.com/%0Ago()' 'x//youtube.com/' ) do: [ :each |
		self assert: each -> (reader isVideoAddress: each) equals: each -> false ].
	#( '//youtube.com/x' 'HTTPS://WWW.YouTube.com/x' ' https://youtube.com/x' ) do: [ :each |
		self assert: each -> (reader isVideoAddress: each) equals: each -> true ]
]

{ #category : 'tests - videos' }
HTML5ArticleReaderTest >> testVideos [

	| allowed |
	allowed := '<iframe src="https://www.youtube.com/embed/x"></iframe>'.
	self assertKept: allowed.
	self assert: '<iframe src="https://ads.example/x"></iframe>' becomes: ''.
	reader videoHosts: #( 'videos.example' ).
	self assert: allowed becomes: ''.
	self assertKept: '<iframe src="https://videos.example/x"></iframe>'
]

{ #category : 'tests - videos' }
HTML5ArticleReaderTest >> testVideosInOtherAttributes [
	"What the page shows counts. Another attribute counts only when there is no address yet."

	self
		assert: '<iframe src=https://ads.example/x data-x=https://youtube.com/x></iframe>' becomes: '';
		assertKept: '<iframe data-src="https://youtube.com/embed/x"></iframe>'
]

{ #category : 'private' }
HTML5ArticleReaderTest >> words [
	"Answer a paragraph that is long enough for an article."

	^ '<p>' , (String new join: (Array new: 15 withAll: 'Some words, and more words, make a sentence. ')) , '</p>'
]
