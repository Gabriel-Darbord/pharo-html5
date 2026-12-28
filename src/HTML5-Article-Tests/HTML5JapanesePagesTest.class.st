"
I read two pages of the web in Shift_JIS, and write their articles for `scripts/article/compare.mjs --japanese`, which compares them with those of Readability: a novel of Aozora Bunko, and the front page of a shop guide, which is no article.

`node fetch.mjs japanese` in `scripts/article` brings the pages. I am skipped when the environment variable `HTML5_JAPANESE_PAGES` is not set.
"
Class {
	#name : 'HTML5JapanesePagesTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Article-Tests-Suites',
	#package : 'HTML5-Article-Tests',
	#tag : 'Suites'
}

{ #category : 'running' }
HTML5JapanesePagesTest >> defaultTimeLimit [
	"One of the pages is a whole novel."

	^ 2 minutes
]

{ #category : 'running' }
HTML5JapanesePagesTest >> setUp [

	super setUp.
	OSEnvironment current at: 'HTML5_JAPANESE_PAGES' ifAbsent: [ self skip: 'HTML5_JAPANESE_PAGES is not set' ]
]

{ #category : 'tests' }
HTML5JapanesePagesTest >> testEncodings [
	"Each page names its encoding, and no byte of it is wrong."

	| folders |
	folders := HTML5ArticlePages japaneseFolders.
	self assert: folders size equals: 2.
	folders do: [ :each |
			| page |
			page := HTML5ArticlePages parseJapanesePageIn: each.
			self assert: each basename -> page encoding equals: each basename -> 'Shift_JIS'.
			self deny: (page text includes: 16rFFFD asCharacter) ]
]

{ #category : 'tests' }
HTML5JapanesePagesTest >> testWritePages [

	self assert: HTML5ArticlePages writeJapanesePages exists
]
