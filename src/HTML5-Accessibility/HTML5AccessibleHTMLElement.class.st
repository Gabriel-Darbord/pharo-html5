"
I know what the elements of HTML mean to a screen reader, as the HTML Accessibility API Mappings say: https://www.w3.org/TR/2026/WD-html-aam-1.0-20261216/

The role of most elements depends on nothing but their name: see the method data of my class. For the others I have a method for each name.
"
Class {
	#name : 'HTML5AccessibleHTMLElement',
	#superclass : 'HTML5AccessibleElement',
	#classInstVars : [
		'roles'
	],
	#category : 'HTML5-Accessibility-Tree',
	#package : 'HTML5-Accessibility',
	#tag : 'Tree'
}

{ #category : 'data' }
HTML5AccessibleHTMLElement class >> data [
	"In each line there is a role, and the elements that have it."

	^ 'article article
blockquote blockquote
button button
caption caption figcaption
code code
definition dd
deletion del s
dialog dialog
emphasis em
figure figure
form form
generic b bdi bdo body data div html i pre q samp small span u
group address details fieldset hgroup optgroup
heading h1 h2 h3 h4 h5 h6
insertion ins
list dir dl menu ol ul
listbox datalist
listitem li
main main
meter meter
navigation nav
option option
paragraph p
progressbar progress
row tr
rowgroup tbody tfoot thead
search search
separator hr
status output
strong strong
subscript sub
superscript sup
table table
term dfn dt
textbox textarea
time time'
]

{ #category : 'accessing' }
HTML5AccessibleHTMLElement class >> plainNames [
	"Answer the elements that the standard has and that no role of WAI-ARIA fits."

	^ #( 'abbr' 'audio' 'base' 'br' 'canvas' 'cite' 'col' 'colgroup' 'embed' 'head' 'iframe' 'kbd' 'label' 'legend' 'link' 'map'
	     'mark' 'meta' 'noscript' 'object' 'param' 'picture' 'rp' 'rt' 'ruby' 'script' 'slot' 'source' 'style' 'summary' 'template'
	     'title' 'track' 'var' 'video' 'wbr' )
]

{ #category : 'private' }
HTML5AccessibleHTMLElement class >> readData [

	| all |
	all := Dictionary new.
	self data linesDo: [ :line |
			| words |
			words := line substrings.
			words allButFirstDo: [ :each | all at: each put: words first ] ].
	^ all
]

{ #category : 'class initialization' }
HTML5AccessibleHTMLElement class >> reset [
	"After a change of the data."

	roles := nil
]

{ #category : 'accessing' }
HTML5AccessibleHTMLElement class >> roles [
	"Answer the role for each name of an element whose role depends on nothing else."

	^ roles ifNil: [ roles := self readData ]
]

{ #category : 'roles' }
HTML5AccessibleHTMLElement >> cellRole [

	| table cell |
	table := self table.
	table ifNil: [ ^ 'generic' ].
	cell := (tree gridOf: table element) cellOf: element.
	(cell isNotNil and: [ cell isHeader ]) ifTrue: [
			(cell isColumnHeader or: [ cell isColumnGroupHeader ]) ifTrue: [ ^ 'columnheader' ].
			(cell isRowHeader or: [ cell isRowGroupHeader ]) ifTrue: [ ^ 'rowheader' ] ].
	^ (#( 'grid' 'treegrid' ) includes: table explicitRole)
		  ifTrue: [ 'gridcell' ]
		  ifFalse: [ 'cell' ]
]

{ #category : 'names' }
HTML5AccessibleHTMLElement >> chosenOptions [

	(element isNamed: 'select') ifFalse: [ ^ super chosenOptions ].
	^ ((element includesAttribute: 'multiple')
		   ifTrue: [ (self controls optionsOf: element) select: [ :each | self controls isSelected: each ] ]
		   ifFalse: [ (self controls selectedOptionOf: element) ifNil: [ #(  ) ] ifNotNil: [ :option | { option } ] ]) collect: [ :each |
		  tree at: each ]
]

{ #category : 'names' }
HTML5AccessibleHTMLElement >> chosenTextIn: aSearch [

	^ self isInput
		  ifTrue: [ self fieldValueIn: aSearch ]
		  ifFalse: [ super chosenTextIn: aSearch ]
]

{ #category : 'accessing - attributes' }
HTML5AccessibleHTMLElement >> extraAttributes [
	"ARIA in HTML says it."

	self isSummary ifTrue: [ ^ #( 'aria-disabled' 'aria-expanded' 'aria-haspopup' ) ].
	self isInput ifFalse: [ ^ #(  ) ].
	self inputType = 'color' ifTrue: [ ^ #( 'aria-disabled' ) ].
	^ self inputType = 'file'
		  ifTrue: [ #( 'aria-disabled' 'aria-invalid' 'aria-required' ) ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'names' }
HTML5AccessibleHTMLElement >> fieldRole [

	^ self explicitRole ifNil: [
		  (#( 'input' 'select' 'textarea' 'meter' 'progress' ) includes: element name) ifTrue: [ self implicitRole ] ]
]

{ #category : 'names' }
HTML5AccessibleHTMLElement >> fieldValueIn: aSearch [

	^ (self isInput or: [ element isNamed: 'textarea' ])
		  ifTrue: [ self controls valueOf: element ]
		  ifFalse: [ super fieldValueIn: aSearch ]
]

{ #category : 'private - names' }
HTML5AccessibleHTMLElement >> figureTextIn: aSearch [
	"The caption is the name of a picture that is alone in its figure, when the picture has no alt."

	| figure caption |
	(element includesAttribute: 'alt') ifTrue: [ ^ '' ].
	figure := tree flat ancestorOf: element detect: [ :each | each isHTMLNamed: 'figure' ].
	figure ifNil: [ ^ '' ].
	caption := figure childElements detect: [ :each | each isHTMLNamed: 'figcaption' ] ifNone: [ ^ '' ].
	(self isAloneIn: figure besides: caption) ifFalse: [ ^ '' ].
	aSearch source: #host.
	^ aSearch textOfLabels: { caption }
]

{ #category : 'roles' }
HTML5AccessibleHTMLElement >> findImplicitRole [
	"An element that the standard does not have means nothing, like a div."

	| name |
	name := element name.
	self class roles at: name ifPresent: [ :role | ^ role ].
	name = 'input' ifTrue: [ ^ self inputRole ].
	name = 'select' ifTrue: [ ^ self selectRole ].
	(name = 'td' or: [ name = 'th' ]) ifTrue: [ ^ self cellRole ].
	(name = 'a' or: [ name = 'area' ]) ifTrue: [
			^ self isLink
				  ifTrue: [ 'link' ]
				  ifFalse: [ 'generic' ] ].
	name = 'img' ifTrue: [ ^ 'img' ].
	name = 'section' ifTrue: [
			^ self hasAuthorName
				  ifTrue: [ 'region' ]
				  ifFalse: [ 'generic' ] ].
	name = 'aside' ifTrue: [
			^ (self isInSection not or: [ self hasAuthorName ])
				  ifTrue: [ 'complementary' ]
				  ifFalse: [ 'generic' ] ].
	name = 'header' ifTrue: [
			^ self isOfPage
				  ifTrue: [ 'banner' ]
				  ifFalse: [ 'generic' ] ].
	name = 'footer' ifTrue: [
			^ self isOfPage
				  ifTrue: [ 'contentinfo' ]
				  ifFalse: [ 'generic' ] ].
	^ (self class plainNames includes: name) ifFalse: [ 'generic' ]
]

{ #category : 'names' }
HTML5AccessibleHTMLElement >> hasAuthorName [
	"I cannot ask for my name, because the name asks for my role."

	^ (HTML5AccessibleName authorNameOf: self) text isNotEmpty
]

{ #category : 'testing' }
HTML5AccessibleHTMLElement >> hasSuggestions [
	"Does the attribute list name a datalist?"

	| id |
	id := self attributeAt: 'list'.
	^ id isNotEmpty and: [ (self controls elementWithId: id) in: [ :found | found isNotNil and: [ found isHTMLNamed: 'datalist' ] ] ]
]

{ #category : 'names' }
HTML5AccessibleHTMLElement >> hostDescriptionIn: aSearch [
	"What is my name already is no description."

	| text |
	text := (element isNamed: 'table')
		        ifTrue: [ self textOfChild: 'caption' in: aSearch ]
		        ifFalse: [
				        self isSummary
					        ifTrue: [ aSearch contentOf: self ]
					        ifFalse: [
							        (self isInput and: [ #( 'button' 'reset' 'submit' ) includes: self inputType ])
								        ifTrue: [ self attributeAt: 'value' ]
								        ifFalse: [ '' ] ] ].
	^ (aSearch flat: text) = self name
		  ifTrue: [ '' ]
		  ifFalse: [ text ]
]

{ #category : 'names' }
HTML5AccessibleHTMLElement >> hostRangeText [

	^ (self isInput and: [ self inputType = 'range' or: [ self inputType = 'number' ] ])
		  ifTrue: [ self controls valueOf: element ]
		  ifFalse: [ self attributeAt: 'value' ]
]

{ #category : 'names' }
HTML5AccessibleHTMLElement >> hostTextIn: aSearch [
	"A label with only white space says nothing, so what is on the button counts."

	| name text |
	name := element name.
	text := aSearch textOfLabels: (tree labelsOf: element).
	(aSearch isBlank: text) ifFalse: [ ^ text ].
	name = 'input' ifTrue: [ ^ self inputText ].
	(name = 'img' or: [ name = 'area' ]) ifTrue: [ ^ self attributeAt: 'alt' ].
	(name = 'option' or: [ name = 'optgroup' ]) ifTrue: [ ^ self attributeAt: 'label' ].
	name = 'fieldset' ifTrue: [ ^ self textOfChild: 'legend' in: aSearch ].
	name = 'table' ifTrue: [ ^ self textOfChild: 'caption' in: aSearch ].
	^ ''
]

{ #category : 'roles' }
HTML5AccessibleHTMLElement >> inputRole [

	| type |
	type := self inputType.
	(#( 'button' 'image' 'reset' 'submit' ) includes: type) ifTrue: [ ^ 'button' ].
	(#( 'checkbox' 'radio' ) includes: type) ifTrue: [ ^ type ].
	type = 'number' ifTrue: [ ^ 'spinbutton' ].
	type = 'range' ifTrue: [ ^ 'slider' ].
	(#( 'text' 'search' 'tel' 'url' 'email' ) includes: type) ifFalse: [ ^ nil ].
	self hasSuggestions ifTrue: [ ^ 'combobox' ].
	^ type = 'search'
		  ifTrue: [ 'searchbox' ]
		  ifFalse: [ 'textbox' ]
]

{ #category : 'private - names' }
HTML5AccessibleHTMLElement >> inputText [
	"Answer what is on a button."

	| type |
	type := self inputType.
	type = 'image' ifTrue: [ ^ self attributeAt: 'alt' ].
	(#( 'button' 'reset' 'submit' ) includes: type) ifFalse: [ ^ '' ].
	^ element attributeAt: 'value' ifAbsent: [
			  type = 'button'
				  ifTrue: [ '' ]
				  ifFalse: [ type capitalized ] ]
]

{ #category : 'accessing' }
HTML5AccessibleHTMLElement >> inputType [
	"Answer the state of the attribute type. I am an input element."

	^ self controls typeOf: element
]

{ #category : 'private - names' }
HTML5AccessibleHTMLElement >> isAloneIn: aFigure besides: aCaption [

	aFigure descendantsDo: [ :each |
			(each == element or: [
					 each == aCaption or: [
						 (each isElement and: [ tree is: each above: element ]) or: [ (tree is: aCaption above: each) or: [ self isBlank: each ] ] ] ])
				ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'private - names' }
HTML5AccessibleHTMLElement >> isBlank: aNode [

	aNode isElement ifTrue: [ ^ aNode isHTMLNamed: 'source' ].
	^ aNode isText not or: [ aNode text allSatisfy: [ :each | HTML5Characters whitespace includes: each ] ]
]

{ #category : 'testing' }
HTML5AccessibleHTMLElement >> isDisabled [

	^ self controls isDisabled: element
]

{ #category : 'testing' }
HTML5AccessibleHTMLElement >> isEditingHost [

	^ (element includesAttribute: 'contenteditable') and: [ (tree statesFor: element) isEditable: element ]
]

{ #category : 'testing' }
HTML5AccessibleHTMLElement >> isField [
	"For some fields of HTML there is no role."

	^ super isField or: [
		  self role isNil and: [
			  self isInput and: [ #( 'color' 'date' 'datetime-local' 'file' 'month' 'password' 'time' 'week' ) includes: self inputType ] ] ]
]

{ #category : 'testing' }
HTML5AccessibleHTMLElement >> isHTMLList [

	^ #( 'ul' 'ol' 'menu' 'dir' ) includes: element name
]

{ #category : 'testing' }
HTML5AccessibleHTMLElement >> isImageButton [
	^ self isInput and: [ self inputType = 'image' ]
]

{ #category : 'private' }
HTML5AccessibleHTMLElement >> isInOneOf: someNames [

	^ (tree flat ancestorOf: element detect: [ :each | each isHTML and: [ someNames includes: each name ] ]) isNotNil
]

{ #category : 'testing' }
HTML5AccessibleHTMLElement >> isInSection [

	^ self isInOneOf: #( 'article' 'aside' 'nav' 'section' )
]

{ #category : 'testing' }
HTML5AccessibleHTMLElement >> isInput [

	^ element isNamed: 'input'
]

{ #category : 'testing' }
HTML5AccessibleHTMLElement >> isLink [

	^ element includesAttribute: 'href'
]

{ #category : 'roles' }
HTML5AccessibleHTMLElement >> isMarkedDecorative [
	"The attribute alt must be empty. A space in it is an error of the author, and not a sign."

	^ super isMarkedDecorative or: [
		  self explicitRole isNil and: [ (element isNamed: 'img') and: [ (element attributeAt: 'alt' ifAbsent: [ nil ]) = '' ] ] ]
]

{ #category : 'focus' }
HTML5AccessibleHTMLElement >> isNativelyFocusable [

	| name |
	name := element name.
	(name = 'a' or: [ name = 'area' ]) ifTrue: [ ^ self isLink ].
	(#( 'button' 'iframe' 'select' 'textarea' ) includes: name) ifTrue: [ ^ true ].
	name = 'input' ifTrue: [ ^ self inputType ~= 'hidden' ].
	name = 'summary' ifTrue: [ ^ self isSummary ].
	(name = 'audio' or: [ name = 'video' ]) ifTrue: [ ^ element includesAttribute: 'controls' ].
	^ self isEditingHost
]

{ #category : 'testing' }
HTML5AccessibleHTMLElement >> isOfPage [

	^ (self isInOneOf: #( 'article' 'aside' 'main' 'nav' 'section' )) not
]

{ #category : 'roles' }
HTML5AccessibleHTMLElement >> isPartOfPresentational [
	"What must be in a table or in a list has no meaning without it."

	| parent |
	(#( 'tr' 'td' 'th' 'thead' 'tbody' 'tfoot' ) includes: element name) ifTrue: [
		^ self table ifNil: [ false ] ifNotNil: [ :table | table isPresentational ] ].
	(element isNamed: 'li') ifFalse: [ ^ false ].
	parent := self parent.
	^ parent isNotNil and: [ parent isHTMLList and: [ parent isPresentational ] ]
]

{ #category : 'testing' }
HTML5AccessibleHTMLElement >> isPicture [

	^ element isNamed: 'img'
]

{ #category : 'testing' }
HTML5AccessibleHTMLElement >> isSummary [
	"Am I the one that opens the details element around me?"

	| parent |
	(element isNamed: 'summary') ifFalse: [ ^ false ].
	parent := element parent.
	^ parent isNotNil and: [
			  parent isElement and: [
				  (parent isHTMLNamed: 'details') and: [ (parent childElements detect: [ :each | each isHTMLNamed: 'summary' ]) == element ] ] ]
]

{ #category : 'testing' }
HTML5AccessibleHTMLElement >> isTextField [
	"Does the attribute placeholder show in me?"

	^ (element isNamed: 'textarea') or: [
		  self isInput and: [ #( 'text' 'password' 'number' 'search' 'tel' 'email' 'url' ) includes: self inputType ] ]
]

{ #category : 'names' }
HTML5AccessibleHTMLElement >> lastTextIn: aSearch [

	| text |
	(self isPicture and: [ element includesAttribute: 'alt' ]) ifTrue: [ ^ '' ].
	text := super lastTextIn: aSearch.
	(aSearch isBlank: text) ifFalse: [ ^ text ].
	self isTextField ifTrue: [
			aSearch source: #placeholder.
			text := self attributeAt: 'placeholder'.
			^ (aSearch isBlank: text)
				  ifTrue: [ self attributeAt: 'aria-placeholder' ]
				  ifFalse: [ text ] ].
	(self isInput and: [ self inputType = 'image' ]) ifTrue: [
			aSearch source: #host.
			^ 'Submit Query' ].
	^ self isPicture
		  ifTrue: [ self figureTextIn: aSearch ]
		  ifFalse: [ '' ]
]

{ #category : 'accessing - attributes' }
HTML5AccessibleHTMLElement >> roleForAttributes [

	(#( 'audio' 'video' ) includes: element name) ifTrue: [ ^ 'application' ].
	^ (self isInput and: [ #( 'date' 'datetime-local' 'month' 'password' 'time' 'week' ) includes: self inputType ]) ifTrue: [
		  'textbox' ]
]

{ #category : 'roles' }
HTML5AccessibleHTMLElement >> selectRole [
	"One that shows a single option is closed until a person opens it."

	^ ((element includesAttribute: 'multiple') or: [ (self controls displaySizeOf: element) > 1 ])
		  ifTrue: [ 'listbox' ]
		  ifFalse: [ 'combobox' ]
]

{ #category : 'accessing - tree' }
HTML5AccessibleHTMLElement >> table [
	"Answer the table that I am a part of, or nil."

	| node |
	node := element parent.
	[ node isNotNil and: [ node isElement ] ] whileTrue: [
			(node isHTMLNamed: 'table') ifTrue: [ ^ tree at: node ].
			(#( 'tr' 'tbody' 'thead' 'tfoot' ) anySatisfy: [ :each | node isHTMLNamed: each ]) ifFalse: [ ^ nil ].
			node := node parent ].
	^ nil
]

{ #category : 'names' }
HTML5AccessibleHTMLElement >> takesNameFromContent [

	^ super takesNameFromContent or: [ self explicitRole isNil and: [ self isSummary ] ]
]

{ #category : 'private - names' }
HTML5AccessibleHTMLElement >> textOfChild: aName in: aSearch [

	^ element childElements
		  detect: [ :each | each isHTMLNamed: aName ]
		  ifFound: [ :child | aSearch textOfLabels: { child } ]
		  ifNone: [ '' ]
]
