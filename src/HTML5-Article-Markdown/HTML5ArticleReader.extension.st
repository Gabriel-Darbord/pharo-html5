Extension { #name : 'HTML5ArticleReader' }

{ #category : '*HTML5-Article-Markdown' }
HTML5ArticleReader class >> markdownFromBytes: aByteArray charset: aLabelOrNil [
	"Answer the article of a page as Markdown, or nil when it has none. The label is the charset in the Content-Type of the answer, or nil."

	^ self new markdownFromBytes: aByteArray charset: aLabelOrNil
]

{ #category : '*HTML5-Article-Markdown' }
HTML5ArticleReader >> markdownFromBytes: aByteArray charset: aLabelOrNil [
	"Answer the article of a page as Markdown, or nil when it has none. The label is the charset in the Content-Type of the answer, or nil when the server did not say it. With my address, the addresses in the article are absolute."

	^ (self read: (HTML5Parser parseBytes: aByteArray charset: aLabelOrNil)) ifNotNil: [ :article | article markdown ]
]

{ #category : '*HTML5-Article-Markdown' }
HTML5ArticleReader class >> markdownFromBytes: aByteArray charset: aLabelOrNil address: aString [
	"The same for a page from this address, which makes the addresses in the article absolute."

	^ self new
		  address: aString;
		  markdownFromBytes: aByteArray charset: aLabelOrNil
]
