"
I tell what the tree construction must know of all elements with one name and one namespace, for instance whether a `p` can be closed through them. The lists come from parts 13.2.4.2 and 13.2.6.3 of the HTML Standard.

There is one of me for each name that has a rule. All other elements of a namespace share a kind without a number.

```smalltalk
(HTML5ElementKind html: #table) isTableScopeBoundary. ""true""
(HTML5ElementKind html: 'my-element') isSpecial. ""false""
```
"
Class {
	#name : 'HTML5ElementKind',
	#superclass : 'Object',
	#instVars : [
		'name',
		'namespace',
		'number',
		'isSpecial',
		'isScopeBoundary',
		'isListScopeBoundary',
		'isButtonScopeBoundary',
		'isTableScopeBoundary',
		'isItemBoundary',
		'mayStayOpen',
		'hasImpliedEndTag',
		'hasThoroughlyImpliedEndTag',
		'insertionMode'
	],
	#classInstVars : [
		'kinds'
	],
	#category : 'HTML5-Tree Construction',
	#package : 'HTML5',
	#tag : 'Tree Construction'
}

{ #category : 'accessing' }
HTML5ElementKind class >> html: aString [
	"The names of the parser are in HTML5NameTable: one that has a rule is always the same symbol."

	^ self kinds first at: aString ifAbsent: [ self kinds first at: nil ]
]

{ #category : 'lists' }
HTML5ElementKind class >> impliedEndTagNames [
	"13.2.6.3 Closing elements that have implied end tags"

	^ #( dd dt li optgroup option p rb rp rt rtc )
]

{ #category : 'lists' }
HTML5ElementKind class >> insertionModes [
	"13.2.4.1 The insertion mode: the mode that an open element of each name gives when the insertion mode is reset. That of html and template depends on more."

	^ #( #( td inCell ) #( th inCell ) #( tr inRow ) #( tbody inTableBody ) #( thead inTableBody ) #( tfoot inTableBody )
	     #( caption inCaption ) #( colgroup inColumnGroup ) #( table inTable ) #( template inTemplate ) #( head inHead )
	     #( body inBody ) #( frameset inFrameset ) #( html afterHead ) )
]

{ #category : 'accessing' }
HTML5ElementKind class >> kinds [
	"Answer three dictionaries, for HTML, SVG and MathML. Each has the kind of the other names under nil."

	^ kinds ifNil: [
			  kinds := {
				           (self kindsOf: #html named: HTML5NameTable elementNames).
				           (self kindsOf: #svg named: #( foreignObject desc title )).
				           (self kindsOf: #mathml named: #( mi mo mn ms mtext #'annotation-xml' )) } ]
]

{ #category : 'private' }
HTML5ElementKind class >> kindsOf: aNamespace named: aCollection [

	| result |
	result := IdentityDictionary new.
	result at: nil put: (self new name: nil namespace: aNamespace number: nil).
	aCollection doWithIndex: [ :name :index | result at: name put: (self new name: name namespace: aNamespace number: index) ].
	^ result
]

{ #category : 'accessing' }
HTML5ElementKind class >> mathml: aString [

	^ self kinds third at: aString ifAbsent: [ self kinds third at: nil ]
]

{ #category : 'lists' }
HTML5ElementKind class >> namesThatMayStayOpen [
	"13.2.6.4.7 The 'in body' insertion mode: the elements that are no parse error when they are open at the end"

	^ self impliedEndTagNames , #( tbody td tfoot th thead tr body html )
]

{ #category : 'accessing' }
HTML5ElementKind class >> numberOfHTMLKinds [

	^ self kinds first size - 1
]

{ #category : 'class initialization' }
HTML5ElementKind class >> reset [
	"After a change of the lists."

	kinds := nil
]

{ #category : 'lists' }
HTML5ElementKind class >> scopeNames [
	"13.2.4.2 The stack of open elements: has a particular element in scope"

	^ #( applet caption html table td th marquee object select template )
]

{ #category : 'lists' }
HTML5ElementKind class >> specialNames [
	"13.2.4.2 The stack of open elements: Special"

	^ #( address applet area article aside base basefont bgsound blockquote body br button caption center col colgroup dd details
	     dir div dl dt embed fieldset figcaption figure footer form frame frameset h1 h2 h3 h4 h5 h6 head header hgroup hr html iframe
	     img input keygen li link listing main marquee menu meta nav noembed noframes noscript object ol p param plaintext pre script
	     search section select source style summary table tbody td template textarea tfoot th thead title tr track ul wbr xmp )
]

{ #category : 'accessing' }
HTML5ElementKind class >> svg: aString [

	^ self kinds second at: aString ifAbsent: [ self kinds second at: nil ]
]

{ #category : 'lists' }
HTML5ElementKind class >> thoroughlyImpliedEndTagNames [
	"13.2.6.3 Closing elements that have implied end tags: generate all implied end tags thoroughly"

	^ self impliedEndTagNames , #( caption colgroup tbody td tfoot th thead tr )
]

{ #category : 'testing' }
HTML5ElementKind >> hasImpliedEndTag [

	^ hasImpliedEndTag
]

{ #category : 'testing' }
HTML5ElementKind >> hasThoroughlyImpliedEndTag [

	^ hasThoroughlyImpliedEndTag
]

{ #category : 'initialization' }
HTML5ElementKind >> initializeForForeign [
	"The elements of SVG and MathML that have a name here are special, and end all scopes but that of tables."

	isSpecial := name isNotNil.
	isScopeBoundary := isSpecial.
	isListScopeBoundary := isSpecial.
	isButtonScopeBoundary := isSpecial.
	isTableScopeBoundary := false.
	isItemBoundary := isSpecial.
	mayStayOpen := false.
	hasImpliedEndTag := false.
	hasThoroughlyImpliedEndTag := false
]

{ #category : 'initialization' }
HTML5ElementKind >> initializeForHTML [

	isSpecial := self class specialNames includes: name.
	isScopeBoundary := self class scopeNames includes: name.
	isListScopeBoundary := isScopeBoundary or: [ #( ol ul ) includes: name ].
	isButtonScopeBoundary := isScopeBoundary or: [ name == #button ].
	isTableScopeBoundary := #( html table template ) includes: name.
	isItemBoundary := isSpecial and: [ (#( address div p ) includes: name) not ].
	insertionMode := self class insertionModes
		                 detect: [ :each | each first == name ]
		                 ifFound: [ :each | each second ]
		                 ifNone: [ nil ].
	mayStayOpen := self class namesThatMayStayOpen includes: name.
	hasImpliedEndTag := self class impliedEndTagNames includes: name.
	hasThoroughlyImpliedEndTag := self class thoroughlyImpliedEndTagNames includes: name
]

{ #category : 'accessing' }
HTML5ElementKind >> insertionMode [
	"Answer the name of the mode for the inside of such an element, or nil."

	^ insertionMode
]

{ #category : 'testing' }
HTML5ElementKind >> isAnnotation [

	^ namespace == #mathml and: [ name == #'annotation-xml' ]
]

{ #category : 'testing' }
HTML5ElementKind >> isButtonScopeBoundary [

	^ isButtonScopeBoundary
]

{ #category : 'testing' }
HTML5ElementKind >> isHTML [

	^ namespace == #html
]

{ #category : 'testing' }
HTML5ElementKind >> isItemBoundary [

	^ isItemBoundary
]

{ #category : 'testing' }
HTML5ElementKind >> isListScopeBoundary [

	^ isListScopeBoundary
]

{ #category : 'testing' }
HTML5ElementKind >> isMathMLTextIntegrationPoint [
	"13.2.6 Tree construction"

	^ namespace == #mathml and: [ #( mi mo mn ms mtext ) includes: name ]
]

{ #category : 'testing' }
HTML5ElementKind >> isModeAnchor [
	"13.2.4.1: is one of the elements that reset the insertion mode appropriately looks for"

	^ insertionMode isNotNil
]

{ #category : 'testing' }
HTML5ElementKind >> isSVGIntegrationPoint [
	"13.2.6 Tree construction: the elements of SVG that are an HTML integration point. For annotation-xml of MathML it depends on an attribute."

	^ namespace == #svg and: [ name isNotNil ]
]

{ #category : 'testing' }
HTML5ElementKind >> isScopeBoundary [

	^ isScopeBoundary
]

{ #category : 'testing' }
HTML5ElementKind >> isSpecial [

	^ isSpecial
]

{ #category : 'testing' }
HTML5ElementKind >> isTableScopeBoundary [

	^ isTableScopeBoundary
]

{ #category : 'testing' }
HTML5ElementKind >> mayStayOpen [

	^ mayStayOpen
]

{ #category : 'accessing' }
HTML5ElementKind >> name [

	^ name
]

{ #category : 'initialization' }
HTML5ElementKind >> name: aSymbol namespace: aNamespace number: anInteger [

	name := aSymbol.
	namespace := aNamespace.
	number := anInteger.
	self isHTML
		ifTrue: [ self initializeForHTML ]
		ifFalse: [ self initializeForForeign ]
]

{ #category : 'accessing' }
HTML5ElementKind >> namespace [

	^ namespace
]

{ #category : 'accessing' }
HTML5ElementKind >> number [

	^ number
]

{ #category : 'printing' }
HTML5ElementKind >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: namespace;
		space;
		print: name;
		nextPut: $)
]
