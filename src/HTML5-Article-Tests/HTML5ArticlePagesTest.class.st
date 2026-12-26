"
I read the test pages of Readability and those of article-extraction-benchmark. They belong to others, so the repository does not have them. `scripts/article/fetch.mjs` brings them. I am skipped when the environment variable `HTML5_ARTICLE_PAGES` is not set.

Whether the articles are the right ones, two programs in `scripts/article` say, from the files that I write. The page docs/testing.md tells how to run them.
"
Class {
	#name : 'HTML5ArticlePagesTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Article-Tests-Suites',
	#package : 'HTML5-Article-Tests',
	#tag : 'Suites'
}

{ #category : 'private' }
HTML5ArticlePagesTest >> allPagesDo: aBlock [
	"The block gets the name of each page and its HTML."

	| count |
	count := 0.
	HTML5ArticlePages pageFolders do: [ :each |
			count := count + 1.
			aBlock value: each basename value: (HTML5ArticlePages pageIn: each) ].
	HTML5ArticlePages benchmarkFiles do: [ :each |
			count := count + 1.
			aBlock value: each basename value: (HTML5ArticlePages pageOfBenchmark: each) ].
	self assert: count equals: 311
]

{ #category : 'running' }
HTML5ArticlePagesTest >> defaultTimeLimit [
	"There are 311 pages, and each one is read many times."

	^ 20 minutes
]

{ #category : 'running' }
HTML5ArticlePagesTest >> setUp [

	super setUp.
	OSEnvironment current at: 'HTML5_ARTICLE_PAGES' ifAbsent: [ self skip: 'HTML5_ARTICLE_PAGES is not set' ]
]

{ #category : 'tests' }
HTML5ArticlePagesTest >> testCutPages [
	"A page can end anywhere. Its article is found or not, but nothing fails. The seed makes the places the same each time."

	| random reader |
	random := Random seed: 42.
	reader := HTML5ArticleReader new address: 'https://example.org/news/page.html'.
	self allPagesDo: [ :name :html |
			20 timesRepeat: [
					| end answer |
					end := random nextInteger: html size.
					answer := [
						          (reader read: (HTML5ArticlePages parse: (html first: end)))
							          ifNil: [ #none ]
							          ifNotNil: [ :article | article text isString ifTrue: [ #article ] ] ]
						          on: Error
						          do: [ :error | error description ].
					self assert: name -> end -> (#( none article ) includes: answer) equals: name -> end -> true ] ]
]

{ #category : 'tests' }
HTML5ArticlePagesTest >> testExplanations [
	"Each page has the same article with an explanation, and each part that is not in the article has a reason."

	self allPagesDo: [ :name :html |
			| page explanation article |
			page := HTML5ArticlePages parse: html.
			explanation := HTML5ArticleReader new explain: page.
			article := HTML5ArticleReader new read: page.
			self
				assert: name -> ((explanation article ifNotNil: [ :found | found html ]) = (article ifNotNil: [ :found | found html ]))
				equals: name -> true.
			self assert: name -> (explanation left allSatisfy: [ :each | each reason isNotNil ]) equals: name -> true.
			self assert: name -> explanation kept isEmpty equals: name -> article isNil ]
]

{ #category : 'tests' }
HTML5ArticlePagesTest >> testPagesAreNotChanged [

	self allPagesDo: [ :name :html |
			| page before |
			page := HTML5ArticlePages parse: html.
			before := page html.
			HTML5ArticleReader new explain: page.
			self assert: name -> (page html = before) equals: name -> true ]
]

{ #category : 'tests' }
HTML5ArticlePagesTest >> testWritePages [
	"The files are for scripts/article/compare.mjs and scripts/article/benchmark.mjs."

	self assert: HTML5ArticlePages writePages exists.
	self assert: HTML5ArticlePages writeBenchmark exists
]
