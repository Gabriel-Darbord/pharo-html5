"
I test how a program walks and changes the tree.
"
Class {
	#name : 'HTML5NodeTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Tests-Parsing',
	#package : 'HTML5-Tests',
	#tag : 'Parsing'
}

{ #category : 'tests' }
HTML5NodeTest >> parse: aString [

	^ HTML5Parser parseFragment: aString in: 'div'
]

{ #category : 'tests' }
HTML5NodeTest >> testAttributes [

	| element |
	element := (self parse: '<p Title="a&amp;b" id=x title=second>') firstChild.
	self assert: element attributes size equals: 2.
	self assert: (element attributeAt: 'title') equals: 'a&b'.
	self assert: (element attributeAt: 'lang') isNil.
	self assert: (element attributeAt: 'lang' ifAbsent: [ 'none' ]) equals: 'none'.
	self assert: element id equals: 'x'.
	element attributeAt: 'lang' put: 'fr'.
	element attributeAt: 'id' put: 'y'.
	self assert: (element attributes asArray collect: [ :each | each name ]) equals: #( 'title' 'id' 'lang' ).
	self assert: element id equals: 'y'.
	self assert: (element removeAttribute: 'title') equals: 'a&b'.
	self assert: (element removeAttribute: 'title') isNil.
	self deny: (element includesAttribute: 'title')
]

{ #category : 'tests' }
HTML5NodeTest >> testChange [

	| fragment paragraph |
	fragment := self parse: '<p>1</p><p>2</p><p>3</p>'.
	paragraph := fragment children second.
	paragraph remove.
	self assert: fragment text equals: '13'.
	self assert: paragraph parent isNil.
	self assert: paragraph nextSibling isNil.
	fragment insert: paragraph before: fragment firstChild.
	self assert: fragment text equals: '213'.
	fragment addChild: paragraph.
	self assert: fragment text equals: '132'.
	paragraph addChild: (self parse: '<b>x</b>y').
	self assert: fragment text equals: '132xy'.
	self
		should: [ paragraph addChild: paragraph ]
		raise: Error
		whoseDescriptionIncludes: 'into itself'
		description: 'a node in itself'.
	self
		should: [ paragraph insert: (self parse: 'z') before: fragment firstChild ]
		raise: Error
		whoseDescriptionIncludes: 'not my child'
		description: 'a wrong place'.
	fragment removeChildren.
	self deny: fragment hasChildren
]

{ #category : 'tests' }
HTML5NodeTest >> testCopyTree [

	| fragment copy |
	fragment := self parse: '<div id=a><p>1<!--c--></p><template><i>t</i></template><svg viewbox=x></svg></div>'.
	copy := fragment copyTree.
	self assert: (HTML5TreeDump of: copy) equals: (HTML5TreeDump of: fragment).
	copy firstChild attributeAt: 'id' put: 'b'.
	(copy firstElementNamed: 'template') content removeChildren.
	(copy firstElementNamed: 'p') remove.
	self
		assert: (HTML5TreeDump of: fragment)
		equals: (HTML5TreeDump of: (self parse: '<div id=a><p>1<!--c--></p><template><i>t</i></template><svg viewbox=x></svg></div>')).
	self assert: fragment firstChild copyTree parent isNil
]

{ #category : 'tests' }
HTML5NodeTest >> testDeepTree [

	| depth document divisions |
	depth := 100000.
	document := HTML5Parser parse: (String streamContents: [ :stream |
				             depth timesRepeat: [ stream nextPutAll: '<div>' ].
				             stream nextPutAll: 'x' ]).
	divisions := document elementsNamed: 'div'.
	self assert: divisions size equals: depth.
	self assert: document text equals: 'x'.
	self assert: (document copyTree elementsNamed: 'div') size equals: depth.
	self assert: divisions last firstChild ancestors size equals: depth + 3
]

{ #category : 'tests' }
HTML5NodeTest >> testDescendantsAreInTheOrderOfThePage [

	| names |
	names := OrderedCollection new.
	(self parse: '<a><b></b><i><u></u></i></a><s></s>') elementsDo: [ :each | names add: each name ].
	self assert: names asArray equals: #( a b i u s )
]

{ #category : 'tests' }
HTML5NodeTest >> testDescendantsStopAtTheReceiver [

	| fragment |
	fragment := self parse: '<div><p></p></div><p></p>'.
	self assert: (fragment firstChild elementsNamed: 'p') size equals: 1.
	self assert: (fragment elementsNamed: 'p') size equals: 2.
	self assert: (fragment elementsNamed: 'div') asArray equals: { fragment firstChild }.
	self assertEmpty: (fragment firstChild elementsNamed: 'div')
]

{ #category : 'tests' }
HTML5NodeTest >> testFind [

	| fragment |
	fragment := self parse: '<p id=one class="a b" title>1</p><P id=two class="b" title=x>2</P><p id=two>3</p>'.
	self assert: (fragment elementById: 'two') text equals: '2'.
	self assert: (fragment elementById: 'three') isNil.
	self assert: ((fragment elementsWithClass: 'b') collect: [ :each | each text ] as: Array) equals: #( '1' '2' ).
	self assertEmpty: (fragment elementsWithClass: 'a b').
	self assert: (fragment firstElementWithClass: 'b') text equals: '1'.
	self assert: (fragment elementsWithAttribute: 'title') size equals: 2.
	self assert: (fragment elementsWithAttribute: 'title' value: 'x') size equals: 1.
	self assert: (fragment firstElementNamed: 'p') text equals: '1'.
	self assert: (fragment firstElementNamed: 'q') isNil.
	self assert: (fragment elementsSelect: [ :each | each text > '1' ]) size equals: 2.
	self assert: (fragment firstElementSelect: [ :each | each text > '1' ]) text equals: '2'
]

{ #category : 'tests' }
HTML5NodeTest >> testManyAttributes [
	"Many attributes have an index, which has to follow each change."

	| element |
	element := (self parse: (String streamContents: [ :stream |
				             stream nextPutAll: '<p'.
				             1 to: 100 do: [ :each | stream << ' a' << each asString << '=' << each asString ].
				             stream nextPut: $> ])) firstChild.
	self assert: element attributes size equals: 100.
	element removeAttribute: 'a50'.
	self assert: (element attributeAt: 'a50') isNil.
	self assert: (element attributeAt: 'a51') equals: '51'.
	element attributeAt: 'new' put: 'n'.
	self assert: (element attributeAt: 'new') equals: 'n'.
	self assert: (element copyTree attributeAt: 'a100') equals: '100'
]

{ #category : 'tests' }
HTML5NodeTest >> testOrder [

	| page other nodes |
	page := HTML5Parser parse: '<p>1<b>2<i>3</i></b>4</p><p></p>5<ul><li>6</li></ul>'.
	nodes := OrderedCollection new.
	page descendantsDo: [ :each | nodes add: each ].
	nodes withIndexDo: [ :one :i | nodes withIndexDo: [ :another :j | self assert: (one comesBefore: another) equals: i < j ] ].
	other := (HTML5Parser parse: '1') body.
	self deny: (page body comesBefore: other).
	self deny: (other comesBefore: page body)
]

{ #category : 'tests' }
HTML5NodeTest >> testTemplateContentIsAnotherTree [

	| template |
	template := (self parse: '<template><p>in</p></template>') firstChild.
	self assert: template isTemplate.
	self deny: template hasChildren.
	self assert: template text equals: ''.
	self assert: template content text equals: 'in'.
	self assertEmpty: (template root elementsNamed: 'p').
	self assert: (template content elementsNamed: 'p') size equals: 1.
	self assert: template content firstChild root identicalTo: template content
]

{ #category : 'tests' }
HTML5NodeTest >> testWalk [

	| fragment list one two |
	fragment := self parse: '<ul><li>one</li><!--between--><li>two</li></ul>'.
	list := fragment firstChild.
	one := list firstChild.
	two := list lastChild.
	self assert: one nextSibling isComment.
	self assert: one nextSibling nextSibling identicalTo: two.
	self assert: two previousSibling previousSibling identicalTo: one.
	self assert: one previousSibling isNil.
	self assert: two nextSibling isNil.
	self assert: two firstChild parent identicalTo: two.
	self assert: two firstChild root identicalTo: fragment.
	self assert: two firstChild ancestors equals: {
			two.
			list.
			fragment }.
	self assert: (two isInside: list).
	self deny: (two isInside: one).
	self assert: list children size equals: 3.
	self assert: list childElements equals: {
			one.
			two }.
	self assert: list text equals: 'onetwo'.
	self assert: one document isNil
]
