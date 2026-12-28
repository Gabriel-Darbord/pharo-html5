"
I check the messages that answer the article of a page as Markdown, from the bytes of the page or from an article.
"
Class {
	#name : 'HTML5ArticleMarkdownTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Article-Tests-Units',
	#package : 'HTML5-Article-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5ArticleMarkdownTest >> page [

	^ '<title>Bees in winter | The Garden</title><meta property=og:site_name content="The Garden">
	<article><h1>Bees in winter</h1><p>They sit <b>close</b> together.<h1>Food</h1><p>They eat <a href=/honey>honey</a>.</article>
	<footer>Write to us</footer>'
]

{ #category : 'tests' }
HTML5ArticleMarkdownTest >> testAddress [

	| lines |
	lines := (HTML5ArticleReader markdownFromBytes: self page utf8Encoded charset: 'utf-8' address: 'https://example.org/bees/winter')
		         lines.
	self assert: lines last equals: 'They eat [honey](https://example.org/honey).'
]

{ #category : 'tests' }
HTML5ArticleMarkdownTest >> testBytes [

	| lines |
	lines := (HTML5ArticleReader markdownFromBytes: self page utf8Encoded charset: nil) lines.
	self assert: lines equals: #( '# Bees in winter' '' 'They sit **close** together.' '' '## Food' '' 'They eat [honey](/honey).' )
]

{ #category : 'tests' }
HTML5ArticleMarkdownTest >> testCharsetOfServer [
	"What the server says comes before what the page says."

	| page |
	page := '<meta charset=windows-1251><title>Café</title><p>Crème brûlée'.
	self
		assert: (HTML5ArticleReader markdownFromBytes: page utf8Encoded charset: 'utf-8') lines
		equals: #( '# Café' '' 'Crème brûlée' )
]

{ #category : 'tests' }
HTML5ArticleMarkdownTest >> testJapanese [
	"The page names its encoding, and the server does not."

	| page |
	page := '<meta charset=shift_jis><title>猫</title><p>名前はまだ<b>無い</b>。'.
	self
		assert: (HTML5ArticleReader markdownFromBytes: ((TextEncoding named: 'shift_jis') encode: page) charset: nil) lines
		equals: #( '# 猫' '' '名前はまだ**無い**。' )
]

{ #category : 'tests' }
HTML5ArticleMarkdownTest >> testLineEnds [
	"The lines between the title and the content end as all the others do."

	self deny: ((HTML5Parser parse: self page) article markdown includes: Character cr)
]

{ #category : 'tests' }
HTML5ArticleMarkdownTest >> testNoArticle [

	self assert: (HTML5ArticleReader markdownFromBytes: #[  ] charset: nil) isNil
]

{ #category : 'tests' }
HTML5ArticleMarkdownTest >> testNoTitle [

	self assert: (HTML5Parser parse: '<p>They sit close together.') article markdown equals: 'They sit close together.'
]

{ #category : 'tests' }
HTML5ArticleMarkdownTest >> testSettingsOfReader [

	| reader page |
	reader := HTML5ArticleReader new.
	reader videoHosts: #( 'video.example' ).
	page := '<title>Film</title><p>See it: <iframe src=https://video.example/7></iframe>' utf8Encoded.
	self assert: ((reader markdownFromBytes: page charset: nil) includesSubstring: 'https://video.example/7').
	self deny: ((HTML5ArticleReader markdownFromBytes: page charset: nil) includesSubstring: 'https://video.example/7')
]

{ #category : 'tests' }
HTML5ArticleMarkdownTest >> testStyle [

	| writer |
	writer := HTML5MarkdownWriter new.
	writer headingStyle: #setext.
	self
		assert: ((writer textOfArticle: (HTML5Parser parse: self page) article) lines first: 3)
		equals: #( 'Bees in winter' '==============' '' )
]

{ #category : 'tests' }
HTML5ArticleMarkdownTest >> testTitleIsText [
	"Signs of Markdown in the title are only signs."

	self
		assert: (HTML5Parser parse: '<title>What *is* a <bee>?</title><p>An animal.') article markdown lines first
		equals: '# What \*is\* a \<bee>?'
]
