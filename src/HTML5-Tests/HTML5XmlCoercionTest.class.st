"
I test the changes for XML, also with the file `xmlViolation.test` of html5lib-tests. That file expects them in the tokens; the standard says that they apply after the rules of the parser, so I look at the tree.
"
Class {
	#name : 'HTML5XmlCoercionTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Tests-Parsing',
	#package : 'HTML5-Tests',
	#tag : 'Parsing'
}

{ #category : 'tests' }
HTML5XmlCoercionTest >> assert: aString becomes: anotherString [

	| fragment |
	fragment := HTML5Parser parseFragment: aString in: 'div'.
	HTML5XmlCoercion applyTo: fragment.
	self assert: fragment html equals: anotherString
]

{ #category : 'tests' }
HTML5XmlCoercionTest >> testCharacters [

	self assert: '<p title="&#1;a&#12;b">a&#12;b&#1;c&#xFFFF;</p>' becomes: '<p title="�a b">a b�c�</p>'
]

{ #category : 'tests' }
HTML5XmlCoercionTest >> testComments [

	self assert: '<!--a---b-->' becomes: '<!--a- - -b-->'.
	self assert: '<!--a--->' becomes: '<!--a- -->'.
	self assert: '<!--a-b-->' becomes: '<!--a-b-->'
]

{ #category : 'tests' }
HTML5XmlCoercionTest >> testInnerTrees [

	self assert: '<template><a:b></template>' becomes: '<template><aU00003Ab></aU00003Ab></template>'
]

{ #category : 'tests' }
HTML5XmlCoercionTest >> testNames [

	self assert: '<foo<bar></foo<bar>' becomes: '<fooU00003Cbar></fooU00003Cbar>'.
	self
		assert: '<p xlink:href=1 1a=2 a"=3 ×=4 b-1.=5>'
		becomes: '<p xlinkU00003Ahref="1" U000031a="2" aU000022="3" U0000D7="4" b-1.="5"></p>'.
	self assert: '<svg xlink:href=1></svg>' becomes: '<svg xlink:href="1"></svg>'
]

{ #category : 'tests' }
HTML5XmlCoercionTest >> testNamespaceDeclarations [

	self
		assert: '<p xmlns=a xmlns:b=c d=e></p><svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink"></svg>'
		becomes: '<p d="e"></p><svg></svg>'
]

{ #category : 'tests' }
HTML5XmlCoercionTest >> testXmlViolation [

	| cases |
	cases := (STONJSON fromString: (HTML5Repository contentsAt: 'tests/html5lib-tests/tokenizer/xmlViolation.test')) at:
		         'xmlViolationTests'.
	self assert: cases size equals: 4.
	cases do: [ :each |
			| fragment |
			fragment := HTML5Parser parseFragment: (each at: 'input') in: 'div'.
			HTML5XmlCoercion applyTo: fragment.
			self assert: (fragment children collect: [ :node | self tokenOf: node ]) equals: (each at: 'output') ]
]

{ #category : 'tests' }
HTML5XmlCoercionTest >> tokenOf: aNode [
	"In the shape of the tests."

	aNode isText ifTrue: [
			^ {
				  'Character'.
				  aNode data } ].
	aNode isComment ifTrue: [
			^ {
				  'Comment'.
				  aNode data } ].
	^ {
		  'StartTag'.
		  aNode name asString.
		  ((aNode attributes asArray collect: [ :each | each name -> each value ]) as: Dictionary) }
]
