"
I write pages made of tags in any order. No page may stop a writer, and each word, image and field of a page must be in the text or among the losses.
"
Class {
	#name : 'HTML5MarkdownRandomPagesTest',
	#superclass : 'TestCase',
	#instVars : [
		'random'
	],
	#category : 'HTML5-Markdown-Tests-Units',
	#package : 'HTML5-Markdown-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5MarkdownRandomPagesTest >> check: anInteger pagesOf: tags [

	anInteger timesRepeat: [
			| page |
			page := self pageFrom: tags.
			self writers do: [ :each | self check: page with: each ] ]
]

{ #category : 'private' }
HTML5MarkdownRandomPagesTest >> check: aString with: aWriter [

	| page text losses |
	page := HTML5Parser parse: aString.
	text := aWriter textOf: page.
	losses := aWriter losses collect: [ :each | each element ] as: IdentitySet.
	page body ifNotNil: [ :body |
			body descendantsDo: [ :node |
					(self marksOf: node) do: [ :mark |
							self
								assert: ((text includesSubstring: mark) or: [ self is: node explainedBy: losses ])
								description: [ mark , ' is lost from ' , aString ] ] ] ]
]

{ #category : 'accessing' }
HTML5MarkdownRandomPagesTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'private' }
HTML5MarkdownRandomPagesTest >> is: aNode explainedBy: losses [
	"Answer whether the node is in an element that is a loss, or in one whose contents no browser shows."

	^ { aNode } , aNode ancestors anySatisfy: [ :each |
		  each isElement and: [ (losses includes: each) or: [ each name == #iframe or: [ HTML5Display isNeverShown: each ] ] ] ]
]

{ #category : 'private' }
HTML5MarkdownRandomPagesTest >> marksOf: aNode [
	"Answer the words that must be in the text for the node itself: those of a text, the text of an image, the value of a field."

	| shown |
	shown := aNode isText
		         ifTrue: [ aNode data ]
		         ifFalse: [
				         (aNode isElement and: [ aNode isHTML ]) ifFalse: [ ^ #(  ) ].
				         aNode name == #img
					         ifTrue: [ aNode attributeAt: 'alt' ]
					         ifFalse: [ aNode name == #input ifTrue: [ aNode attributeAt: 'value' ] ] ].
	^ shown ifNil: [ #(  ) ] ifNotNil: [ shown allRegexMatches: '[wiv][0-9]+e' ]
]

{ #category : 'private' }
HTML5MarkdownRandomPagesTest >> pageFrom: tags [
	"Each word and each address is in the page once."

	| count |
	count := 0.
	^ String streamContents: [ :stream |
			  (random nextIntegerBetween: 3 and: 25) timesRepeat: [
					  count := count + 1.
					  stream nextPutAll: ((tags atRandom: random) copyReplaceAll: '#' with: count printString , 'e') ] ]
]

{ #category : 'running' }
HTML5MarkdownRandomPagesTest >> setUp [

	super setUp.
	random := Random seed: 42
]

{ #category : 'tests' }
HTML5MarkdownRandomPagesTest >> testCells [
	"The table is one of Markdown until a block in a cell makes it another."

	self
		check: 2000
		pagesOf:
			#( '<table><thead><tr><th>w#<tbody><tr><td>' '<table><thead><tr><th>' '<tbody><tr><td>' '<tr><td>' '</table>' '<a href=a#>'
			   '</a>' '<span>' '</span>' '<button>' '</button>' '<object>' '<i>' '</i>' '<code>' '</code>' '<p>' '</p>' '<div>' '</div>'
			   '<section>' '<br>' '<h2>' '<img src=x alt=i#>' '<script>a</script>' '<input value=v#>' 'w#' 'w#' 'w#' ' ' )
]

{ #category : 'tests' }
HTML5MarkdownRandomPagesTest >> testFields [

	self
		check: 2000
		pagesOf:
			#( '<pre>' '<pre>' '</pre>' '<textarea>' '</textarea>' '<select>' '</select>' '<option>' '<button>' '</button>' '<input value=v#>'
			   '<svg>' '</svg>' '<text>' '<math>' '<mi>' '</math>' '<iframe>' '</iframe>' '<object>' '</object>' '<video>' '</video>'
			   '<canvas>' '</canvas>' '<ruby>' '<rt>' '<details>' '<summary>' '<dialog>' '<p hidden>' '<b hidden>' '</b>' '<code>' '</code>'
			   '<sub>' '</sub>' '<q>' '<s>' '<a href=a#>' '</a>' '<script>' '</script>' '<xmp>' '</xmp>' '<foo>' '</foo>' '<marquee>'
			   '<img src=x alt=i#>' '<img alt=i#>' '<p>' '<br>' '<li>' '<td>' '<table>' 'w#' 'w#' 'w#' ' ' )
]

{ #category : 'tests' }
HTML5MarkdownRandomPagesTest >> testLists [

	self
		check: 2000
		pagesOf:
			#( '<ul>' '<ol>' '</ul>' '</ol>' '<li>' '<li>' '</li>' '<input type=checkbox value=c#>' '<li><input type=checkbox value=c#>'
			   '<pre>' '</pre>' '<h1>' '<h3>' '</h3>' '<p>' '</p>' '<div>' '</div>' '<blockquote>' '</blockquote>' '<hr>' '<table><tr><td>'
			   '</table>' '<a href=a#>' '</a>' '<em>' '</em>' '<code>' '</code>' '<br>' 'w#' 'w#' 'w#' ' ' )
]

{ #category : 'tests' }
HTML5MarkdownRandomPagesTest >> testTables [

	self
		check: 2000
		pagesOf:
			#( '<table>' '<table>' '</table>' '<tr>' '<td>' '<td>' '<td colspan=2>' '<th>' '</td>' '<caption>' '<tbody>' '<li>' '<ul>'
			   '</ul>' '<dl>' '<dt>' '<dd>' '<details>' '<summary>' '</summary>' '<p>' '</p>' '<div>' '<h2>' '</h2>' '<br>' '<b>' '</b>'
			   '<pre>' '</pre>' '<blockquote>' '<option>' '<img src=x alt=i#>' 'w#' 'w#' 'w#' ' ' )
]

{ #category : 'private' }
HTML5MarkdownRandomPagesTest >> writers [

	^ {
		  HTML5MarkdownWriter new.
		  (HTML5MarkdownWriter new
			   keepNoHTML;
			   yourself).
		  (HTML5MarkdownWriter new
			   keepAllHTML;
			   yourself).
		  (HTML5MarkdownWriter new
			   keepNoHTML;
			   isGitHub: false;
			   yourself).
		  HTML5TextWriter new }
]
