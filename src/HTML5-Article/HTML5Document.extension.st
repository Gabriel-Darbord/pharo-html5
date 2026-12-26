Extension { #name : 'HTML5Document' }

{ #category : '*HTML5-Article' }
HTML5Document >> article [
	"Answer the article of the page as an HTML5Article, or nil when there is none. HTML5ArticleReader has settings."

	^ HTML5ArticleReader new read: self
]

{ #category : '*HTML5-Article' }
HTML5Document >> isProbablyArticle [
	"Answer fast, and sometimes wrong, whether the page has an article."

	^ HTML5ArticleReader new isProbablyArticle: self
]
