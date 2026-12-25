"
I look at a page before a builder does, for what an element can only know from the elements deep in it: whether a cell of a table goes over several columns, or has a list in it, and whether an inline element has a block in it. I also find the elements that have a rule.

```smalltalk
| page survey |
page := HTML5Parser parse: '<table id=""a""><tr><td><ul><li>x</ul></table><table id=""b""><tr><td>y</table>'.
survey := HTML5OutlineSurvey of: page rules: #().
survey isComplex: (page elementById: 'a'). ""true""
survey isComplex: (page elementById: 'b'). ""false""
```

Without me, each table would search its own tree, and tables in tables would take a time that grows with the square of their depth.
"
Class {
	#name : 'HTML5OutlineSurvey',
	#superclass : 'Object',
	#instVars : [
		'ruled',
		'spannedTables',
		'complexTables',
		'mixedElements',
		'nodes',
		'tables'
	],
	#category : 'HTML5-Markdown-Building',
	#package : 'HTML5-Markdown',
	#tag : 'Building'
}

{ #category : 'instance creation' }
HTML5OutlineSurvey class >> of: aNode rules: someRules [

	^ self new
		  read: aNode rules: someRules;
		  yourself
]

{ #category : 'testing' }
HTML5OutlineSurvey >> hasBlocks: anElement [
	"Answer whether this inline element has a block in it, at any depth."

	^ mixedElements includes: anElement
]

{ #category : 'initialization' }
HTML5OutlineSurvey >> initialize [

	super initialize.
	ruled := IdentityDictionary new.
	spannedTables := IdentitySet new.
	complexTables := IdentitySet new.
	mixedElements := IdentitySet new.
	nodes := OrderedCollection new.
	tables := OrderedCollection new
]

{ #category : 'testing' }
HTML5OutlineSurvey >> isComplex: aTable [
	"Answer whether a cell of the table has more in it than a line of text."

	^ complexTables includes: aTable
]

{ #category : 'testing' }
HTML5OutlineSurvey >> isComplexPart: aName [

	^ #( table ul ol menu dir li dl pre listing xmp plaintext blockquote hr details h1 h2 h3 h4 h5 h6 ) includes: aName
]

{ #category : 'testing' }
HTML5OutlineSurvey >> isSpanned: aTable [
	"Answer whether a cell goes over several columns or rows."

	^ spannedTables includes: aTable
]

{ #category : 'reading' }
HTML5OutlineSurvey >> read: aNode rules: someRules [

	someRules do: [ :rule | (rule elementsIn: aNode) do: [ :each | ruled at: each put: rule ] ].
	nodes addLast: aNode.
	self readNode: aNode.
	[ nodes isEmpty ] whileFalse: [ self readNext ]
]

{ #category : 'reading' }
HTML5OutlineSurvey >> readElement: anElement [
	"The options of a select element are blocks only inside it."

	| name |
	name := anElement name.
	(tables isNotEmpty and: [ self isComplexPart: name ]) ifTrue: [ complexTables add: tables last ].
	name == #table ifTrue: [ tables addLast: anElement ].
	((name == #td or: [ name == #th ]) and: [
		 tables isNotEmpty and: [ #( 'colspan' 'rowspan' ) anySatisfy: [ :each | self spans: anElement by: each ] ] ]) ifTrue: [
		spannedTables add: tables last ].
	(name == #option or: [ name == #optgroup ]) ifTrue: [ ^ self ].
	(HTML5Display isBlock: anElement) ifTrue: [ self readParentsOf: anElement ]
]

{ #category : 'reading' }
HTML5OutlineSurvey >> readNext [
	"The last of the nodes is one whose children are read. It is replaced by the next node to read."

	| node next |
	node := nodes last.
	next := node firstChild.
	next ifNotNil: [
			nodes addLast: next.
			^ self readNode: next ].
	[ nodes isEmpty ] whileFalse: [
			node := nodes removeLast.
			(tables isNotEmpty and: [ tables last == node ]) ifTrue: [ tables removeLast ].
			(nodes isNotEmpty and: [ node nextSibling isNotNil ]) ifTrue: [
					nodes addLast: node nextSibling.
					^ self readNode: node nextSibling ] ]
]

{ #category : 'reading' }
HTML5OutlineSurvey >> readNode: aNode [

	(aNode isElement and: [ aNode isHTML ]) ifTrue: [ self readElement: aNode ]
]

{ #category : 'reading' }
HTML5OutlineSurvey >> readParentsOf: anElement [
	"Mark the inline elements around the block. Above one that is marked, all are."

	| node |
	node := anElement parent.
	[ node isNil or: [ node isElement not or: [ (HTML5Display isBlock: node) or: [ mixedElements includes: node ] ] ] ] whileFalse: [
			mixedElements add: node.
			node := node parent ]
]

{ #category : 'accessing' }
HTML5OutlineSurvey >> ruleFor: anElement [
	"Answer the last rule for the element, or nil."

	^ ruled at: anElement ifAbsent: [ nil ]
]

{ #category : 'accessing' }
HTML5OutlineSurvey >> spanOf: aCell by: aName [

	| count |
	count := HTML5Display numberIn: (aCell attributeAt: aName ifAbsent: [ '1' ]) ifNone: [ 1 ].
	aName = 'colspan' ifTrue: [
			^ (count between: 1 and: 1000)
				  ifTrue: [ count ]
				  ifFalse: [ 1 ] ].
	^ count < 0
		  ifTrue: [ 1 ]
		  ifFalse: [ count min: 65534 ]
]

{ #category : 'testing' }
HTML5OutlineSurvey >> spans: aCell by: aName [
	"A cell with a rowspan of 0 goes to the end of its part of the table."

	^ (aCell includesAttribute: aName) and: [ (self spanOf: aCell by: aName) ~= 1 ]
]
