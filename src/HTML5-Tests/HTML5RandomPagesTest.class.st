"
I parse pages made of tags in any order, and check what must be true of every page: the parser signals no error, and each node of the tree knows its parent and its neighbours.

The tags are those for which the parser moves or removes nodes of the tree while it builds it: a `selectedcontent` that gets a copy, a `template` that fills a marked place, tables and formatting elements. The random numbers start from a fixed seed, so that each run has the same pages. The parser keeps nothing between two pages, so a page that fails also fails alone.
"
Class {
	#name : 'HTML5RandomPagesTest',
	#superclass : 'TestCase',
	#instVars : [
		'random'
	],
	#category : 'HTML5-Tests-Parsing',
	#package : 'HTML5-Tests',
	#tag : 'Parsing'
}

{ #category : 'private' }
HTML5RandomPagesTest >> assert: anObject identicalTo: another description: aPage [

	self assert: anObject == another description: [ 'The tree is broken: ' , aPage ]
]

{ #category : 'private' }
HTML5RandomPagesTest >> check: aNumber pagesOf: anArray [

	aNumber timesRepeat: [
			| page |
			page := self pageFrom: anArray.
			self
				checkTree: ([ HTML5Parser parse: page ]
						 on: Error
						 do: [ :error | self fail: error messageText , ': ' , page ])
				of: page ]
]

{ #category : 'private' }
HTML5RandomPagesTest >> checkTree: aNode of: aPage [
	"The nodes wait in a collection, with the trees that hang on them."

	| waiting |
	waiting := OrderedCollection with: aNode.
	[ waiting isEmpty ] whileFalse: [
			| node previous child |
			node := waiting removeLast.
			node innerTreesDo: [ :tree | waiting add: tree ].
			previous := nil.
			child := node firstChild.
			[ child isNil ] whileFalse: [
					self assert: child parent identicalTo: node description: aPage.
					self assert: child previousSibling identicalTo: previous description: aPage.
					waiting add: child.
					previous := child.
					child := child nextSibling ].
			self assert: node lastChild identicalTo: previous description: aPage ]
]

{ #category : 'private' }
HTML5RandomPagesTest >> pageFrom: anArray [

	^ String streamContents: [ :stream |
		  (random nextIntegerBetween: 3 and: 25) timesRepeat: [ stream nextPutAll: (anArray atRandom: random) ] ]
]

{ #category : 'running' }
HTML5RandomPagesTest >> setUp [

	super setUp.
	random := Random seed: 42
]

{ #category : 'tests' }
HTML5RandomPagesTest >> testPatches [

	self
		check: 2000
		pagesOf: #( '<?start name="x"?>' '<?start name="x"?>' '<?marker name="x"?>' '<?marker name="y"?>' '<?end?>' '<template for=x>'
			   '<template for=x>' '<template for=y>' '<template>' '</template>' '</template>' '<div>' '</div>' '<table>' '</table>'
			   '<tr>' '<td>' '<col>' '<b>' '</b>' '<a>' '<p>' '</p>' '<select>' '<option>' '<selectedcontent>' '<frameset>' '<body>'
			   'x' ' ' )
]

{ #category : 'tests' }
HTML5RandomPagesTest >> testPatchesOfSelects [

	self
		check: 2000
		pagesOf: #( '<select>' '</select>' '<selectedcontent>' '<selectedcontent>' '</selectedcontent>' '<option>' '<option selected>'
			   '</option>' '<optgroup>' '</optgroup>' '<?start name="x"?>' '<?marker name="x"?>' '<?marker name="y"?>'
			   '<?end?>' '<template for=x>' '<template for=x>' '<template for=y>' '<template>' '</template>' '</template>' '<div>' '</div>'
			   '<table>' '</table>' '<td>' '<b>' '</b>' 'x' )
]

{ #category : 'tests' }
HTML5RandomPagesTest >> testSelectedContent [

	self
		check: 2000
		pagesOf:
			#( '<select>' '</select>' '<selectedcontent>' '<selectedcontent>' '</selectedcontent>' '<button>' '</button>' '<option>'
			   '<option>' '<option selected>' '<option disabled>' '</option>' '<optgroup>' '<optgroup disabled>' '</optgroup>'
			   '<object>' '</object>' '<b>' '</b>' '<div>' '</div>' '<table>' '</table>' '<tr>' '<td>' '<template>' '</template>'
			   '<datalist>' '<select multiple>' 'x' )
]
