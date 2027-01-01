"
I read the test pages that `scripts/article/fetch.mjs` brings, and write what I find in them for the programs that compare it:

- `writePages` reads the pages of Readability for `scripts/article/compare.mjs`;
- `writeJapanesePagesOf:` reads the pages in Shift_JIS, for the same program;
- `writeBenchmark` reads those of article-extraction-benchmark for its own `evaluate.py`.

The pages belong to others, so the repository does not have them. docs/testing.md says how to run all of it.
"
Class {
	#name : 'HTML5ArticlePages',
	#superclass : 'Object',
	#category : 'HTML5-Article-Tests-Suites',
	#package : 'HTML5-Article-Tests',
	#tag : 'Suites'
}

{ #category : 'accessing' }
HTML5ArticlePages class >> benchmarkFiles [
	"Answer the compressed pages of article-extraction-benchmark."

	^ self filesIn: 'benchmark/html' select: [ :each | each basename endsWith: '.html.gz' ]
]

{ #category : 'accessing' }
HTML5ArticlePages class >> cache [

	^ HTML5Repository directory / 'scripts' / 'article' / 'cache'
]

{ #category : 'private' }
HTML5ArticlePages class >> filesIn: aPath select: aBlock [

	| folder |
	folder := aPath splitOn: $/.
	folder := folder inject: self cache into: [ :file :each | file / each ].
	folder exists ifFalse: [ ^ self error: 'There are no test pages. scripts/article/fetch.mjs brings them.' ].
	^ (folder children select: aBlock) sort: [ :one :other | one basename < other basename ]
]

{ #category : 'accessing' }
HTML5ArticlePages class >> japaneseFoldersOf: aName [
	"Answer the folders of the pages in Shift_JIS: two for 'japanese', and the one from the Wayback Machine for 'kakaku'. scripts/article/readability.mjs writes there what is expected of them."

	^ self filesIn: aName select: [ :each | each isDirectory ]
]

{ #category : 'accessing' }
HTML5ArticlePages class >> pageFolders [
	"Answer the folders of the test pages of Readability. Each has a page, and what is expected of it."

	^ self filesIn: 'readability/test/test-pages' select: [ :each | each isDirectory ]
]

{ #category : 'accessing' }
HTML5ArticlePages class >> pageIn: aFolder [

	^ (aFolder / 'source.html' readStreamEncoded: 'utf-8' do: [ :stream | stream upToEnd ]) trimBoth
]

{ #category : 'accessing' }
HTML5ArticlePages class >> pageOfBenchmark: aFile [

	^ aFile binaryReadStreamDo: [ :stream | (GZipReadStream on: stream) upToEnd asByteArray utf8Decoded ]
]

{ #category : 'accessing' }
HTML5ArticlePages class >> parse: aString [
	"The programs that wrote the expected articles parse without scripts."

	^ HTML5Parser new
		  isScripting: false;
		  parse: aString
]

{ #category : 'accessing' }
HTML5ArticlePages class >> parseJapanesePageIn: aFolder [
	"The servers give no charset, so each page itself names its encoding."

	^ HTML5Parser new
		  isScripting: false;
		  parseBytes: (aFolder / 'source.html' binaryReadStreamDo: [ :stream | stream upToEnd ])
]

{ #category : 'writing' }
HTML5ArticlePages class >> resultOf: aDocument [
	"Answer the article under the names that Readability has for its parts."

	| reader article |
	reader := HTML5ArticleReader new
		          address: 'http://fakehost/test/page.html';
		          keptClasses: #( 'caption' 'page' );
		          yourself.
	article := reader read: aDocument.
	^ Dictionary new
		  at: 'readerable' put: (reader isProbablyArticle: aDocument);
		  at: 'content' put: (article ifNotNil: [ article html ]);
		  at: 'title' put: (article ifNotNil: [ article title ]);
		  at: 'byline' put: (article ifNotNil: [ article author ]);
		  at: 'excerpt' put: (article ifNotNil: [ article summary ]);
		  at: 'siteName' put: (article ifNotNil: [ article siteName ]);
		  at: 'publishedTime' put: (article ifNotNil: [ article published ]);
		  at: 'lang' put: (article ifNotNil: [ article language ]);
		  at: 'dir' put: (article ifNotNil: [ article direction ]);
		  yourself
]

{ #category : 'writing' }
HTML5ArticlePages class >> write: aDictionary to: aFile [

	aFile ensureDelete.
	aFile parent ensureCreateDirectory.
	aFile writeStreamEncoded: 'utf-8' do: [ :stream |
			(STONWriter on: stream)
				jsonMode: true;
				nextPut: aDictionary ]
]

{ #category : 'writing' }
HTML5ArticlePages class >> writeBenchmark [
	"Answer the file that evaluate.py of the benchmark reads. A page without an article has the empty text, as the other programs give it."

	| results file |
	results := Dictionary new.
	self benchmarkFiles do: [ :each |
			| article |
			article := HTML5ArticleReader new read: (self parse: (self pageOfBenchmark: each)).
			results
				at: (each basename copyUpTo: $.)
				put: (Dictionary with: 'articleBody' -> (article ifNil: [ '' ] ifNotNil: [ article text ])) ].
	file := self cache / 'pharo-benchmark.json'.
	self write: results to: file.
	^ file
]

{ #category : 'writing' }
HTML5ArticlePages class >> writeJapanesePagesOf: aName [
	"Answer the file that scripts/article/compare.mjs reads with --japanese or --kakaku."

	| results file |
	results := Dictionary new.
	(self japaneseFoldersOf: aName) do: [ :each | results at: each basename put: (self resultOf: (self parseJapanesePageIn: each)) ].
	file := self cache / (aName , '.json').
	self write: results to: file.
	^ file
]

{ #category : 'writing' }
HTML5ArticlePages class >> writePages [
	"Answer the file that scripts/article/compare.mjs reads."

	| results file |
	results := Dictionary new.
	self pageFolders do: [ :each | results at: each basename put: (self resultOf: (self parse: (self pageIn: each))) ].
	file := self cache / 'pages.json'.
	self write: results to: file.
	^ file
]
