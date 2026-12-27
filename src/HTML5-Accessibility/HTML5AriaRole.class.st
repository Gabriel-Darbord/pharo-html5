"
I am a role of WAI-ARIA 1.2, of Graphics ARIA 1.0 or of Digital Publishing ARIA, such as `button` or `doc-chapter`. I know what the specification says in the table of the role: which attributes an element of the role may have, must have and must not have, which roles it owns, in which roles it must be, and where its name comes from.

```smalltalk
(HTML5AriaRole named: 'checkbox') requiredAttributes. ""#('aria-checked')""
(HTML5AriaRole named: 'checkbox') takesNameFromContent. ""true""
(HTML5AriaRole named: 'option') contextRoles. ""#('group' 'listbox')""
(HTML5AriaRole named: 'gridcell') isA: 'cell'. ""true""
HTML5AriaRole named: 'buton'. ""nil""
```

The method `data` of my class side has the tables. HTML5AriaGenerator writes it from the specifications.
"
Class {
	#name : 'HTML5AriaRole',
	#superclass : 'Object',
	#instVars : [
		'name',
		'parentNames',
		'isAbstract',
		'ownAttributes',
		'requiredAttributes',
		'prohibitedAttributes',
		'defaults',
		'ownedRoles',
		'contextRoles',
		'nameSources',
		'needsName',
		'hidesChildren',
		'attributes'
	],
	#classInstVars : [
		'roles'
	],
	#category : 'HTML5-Accessibility-Aria',
	#package : 'HTML5-Accessibility',
	#tag : 'Aria'
}

{ #category : 'data' }
HTML5AriaRole class >> data [
	"Each role: its parents, whether it is abstract, needs a name or has flat children, the attributes of its own, those that it must have, must not have, and has a value for, the roles that it owns, those that it must be in, and where its name comes from. HTML5AriaGenerator writes me."

	^ 'alert|section|||||aria-live aria-atomic|||author
alertdialog|alert dialog|named|||||||author
application|structure|named|aria-activedescendant aria-disabled aria-errormessage aria-expanded aria-haspopup aria-invalid||||||author
article|document||aria-posinset aria-setsize||||||author
banner|landmark||||||||author
blockquote|section||||||||author
button|command|named flat|aria-disabled aria-haspopup aria-expanded aria-pressed||||||contents author
caption|section||||aria-label aria-labelledby|||figure grid table treegrid|prohibited
cell|section||aria-colindex aria-colspan aria-rowindex aria-rowspan|||||row|contents author
checkbox|input|named flat|aria-errormessage aria-expanded aria-invalid aria-readonly aria-required|aria-checked|||||contents author
code|section||||aria-label aria-labelledby||||prohibited
columnheader|cell gridcell sectionhead|named|aria-sort|||||row|contents author
combobox|input|named|aria-activedescendant aria-autocomplete aria-errormessage aria-haspopup aria-invalid aria-readonly aria-required|aria-controls aria-expanded||aria-haspopup|||author
command|widget|abstract|||||||author
complementary|landmark||||||||author
composite|widget|abstract|aria-activedescendant aria-disabled||||||author
contentinfo|landmark||||||||author
definition|section||||||||author
deletion|section||||aria-label aria-labelledby||||prohibited
dialog|window|named|||||||author
directory|list||||||||author
document|structure||||||||author
emphasis|section||||aria-label aria-labelledby||||prohibited
feed|list||||||article||author
figure|section||||||||author
form|landmark|named|||||||author
generic|structure||||aria-label aria-labelledby aria-roledescription||||prohibited
grid|composite table|named|aria-multiselectable aria-readonly||||row rowgroup||author
gridcell|cell widget||aria-disabled aria-errormessage aria-expanded aria-haspopup aria-invalid aria-readonly aria-required aria-selected|||||row|contents author
group|section||aria-activedescendant aria-disabled||||||author
heading|sectionhead|named||aria-level|||||contents author
img|section|named flat|||||||author
input|widget|abstract|aria-disabled||||||author
insertion|section||||aria-label aria-labelledby||||prohibited
landmark|section|abstract|||||||author
link|command|named|aria-disabled aria-expanded aria-haspopup||||||contents author
list|section||||||listitem||author
listbox|select|named|aria-errormessage aria-expanded aria-invalid aria-multiselectable aria-readonly aria-required|||aria-orientation|group option||author
listitem|section||aria-level aria-posinset aria-setsize|||||directory list|author
log|section|||||aria-live|||author
main|landmark||||||||author
marquee|section|named|||||||author
math|section||||||||author
meter|range|named flat||aria-valuenow||aria-valuemin aria-valuemax|||author
menu|select|||||aria-orientation|group menuitem menuitemcheckbox menuitemradio||author
menubar|menu|||||aria-orientation|group menuitem menuitemcheckbox menuitemradio||author
menuitem|command|named|aria-disabled aria-expanded aria-haspopup aria-posinset aria-setsize|||||group menu menubar|contents author
menuitemcheckbox|menuitem|named flat||aria-checked||||group menu menubar|contents author
menuitemradio|menuitemcheckbox|named flat||||||group menu menubar|contents author
navigation|landmark||||||||author
none|structure||||aria-label aria-labelledby||||prohibited
note|section||||||||author
option|input|named flat|aria-checked aria-posinset aria-setsize|aria-selected||aria-selected||group listbox|contents author
paragraph|section||||aria-label aria-labelledby||||prohibited
presentation|structure||||aria-label aria-labelledby||||prohibited
progressbar|range widget|named flat||||aria-valuemin aria-valuemax|||author
radio|input|named flat|aria-posinset aria-setsize|aria-checked|||||contents author
radiogroup|select|named|aria-errormessage aria-invalid aria-readonly aria-required||||radio||author
range|structure|abstract|aria-valuemax aria-valuemin aria-valuenow aria-valuetext||||||author
region|landmark|named|||||||author
roletype||abstract|aria-atomic aria-busy aria-controls aria-current aria-describedby aria-details aria-disabled aria-dropeffect aria-errormessage aria-flowto aria-grabbed aria-haspopup aria-hidden aria-invalid aria-keyshortcuts aria-label aria-labelledby aria-live aria-owns aria-relevant aria-roledescription||||||n/a
row|group widget||aria-colindex aria-expanded aria-level aria-posinset aria-rowindex aria-setsize aria-selected||||cell columnheader gridcell rowheader|grid rowgroup table treegrid|contents author
rowgroup|structure||||||row|grid table treegrid|author
rowheader|cell gridcell sectionhead|named|aria-expanded aria-sort|||||row|contents author
scrollbar|range widget|flat|aria-disabled aria-orientation aria-valuemax aria-valuemin|aria-controls aria-valuenow||aria-orientation aria-valuemin aria-valuemax|||author
search|landmark||||||||author
searchbox|textbox|named|||||||author
section|structure|abstract|||||||n/a
sectionhead|structure|abstract|||||||contents author
select|composite group|abstract|aria-orientation||||||author
separator|structure widget|flat|aria-disabled aria-orientation aria-valuemax aria-valuemin aria-valuetext|aria-valuenow||aria-orientation aria-valuemin aria-valuemax|||author
slider|input range|named flat|aria-errormessage aria-haspopup aria-invalid aria-orientation aria-readonly aria-valuemax aria-valuemin|aria-valuenow||aria-orientation aria-valuemin aria-valuemax|||author
spinbutton|composite input range|named|aria-errormessage aria-invalid aria-readonly aria-required aria-valuemax aria-valuemin aria-valuenow aria-valuetext|||aria-valuemin aria-valuemax aria-valuenow|||author
status|section|||||aria-live aria-atomic|||author
strong|section||||aria-label aria-labelledby||||prohibited
structure|roletype|abstract|||||||n/a
subscript|section||||aria-label aria-labelledby||||prohibited
superscript|section||||aria-label aria-labelledby||||prohibited
switch|checkbox|named flat||aria-checked|||||contents author
tab|sectionhead widget|flat|aria-disabled aria-expanded aria-haspopup aria-posinset aria-selected aria-setsize|||aria-selected||tablist|contents author
table|section|named|aria-colcount aria-rowcount||||row rowgroup||author
tablist|composite||aria-multiselectable aria-orientation|||aria-orientation|tab||author
tabpanel|section|named|||||||author
term|section||||||||author
textbox|input|named|aria-activedescendant aria-autocomplete aria-errormessage aria-haspopup aria-invalid aria-multiline aria-placeholder aria-readonly aria-required||||||author
time|section||||||||author
timer|status||||||||author
toolbar|group||aria-orientation|||aria-orientation|||author
tooltip|section|named|||||||contents author
tree|select|named|aria-errormessage aria-invalid aria-multiselectable aria-required|||aria-orientation|group treeitem||author
treegrid|grid tree|named|||||row rowgroup||author
treeitem|listitem option|named|aria-expanded aria-haspopup|||||group tree|contents author
widget|roletype|abstract|||||||n/a
window|roletype|abstract|aria-modal||||||author
graphics-document|document|named|||||||author
graphics-object|group||||||||author contents
graphics-symbol|img|named flat|||||||author
doc-abstract|section||||||||author
doc-acknowledgments|landmark||||||||author
doc-afterword|landmark||||||||author
doc-appendix|landmark||||||||author
doc-backlink|link|named|||||||contents author
doc-biblioentry|listitem|named|||||||author
doc-bibliography|landmark||||||||author
doc-biblioref|link|named|||||||contents author
doc-chapter|landmark||||||||author
doc-colophon|section||||||||author
doc-conclusion|landmark||||||||author
doc-cover|img||||||||author
doc-credit|section||||||||author
doc-credits|landmark||||||||author
doc-dedication|section||||||||author
doc-endnote|listitem||||||||author
doc-endnotes|landmark||||||||author
doc-epigraph|section||||||||author
doc-epilogue|landmark||||||||author
doc-errata|landmark||||||||author
doc-example|figure||||||||author
doc-footnote|section||||||||author
doc-foreword|landmark||||||||author
doc-glossary|landmark||||||||author
doc-glossref|link|named|||||||contents author
doc-index|navigation||||||||author
doc-introduction|landmark||||||||author
doc-noteref|link|named|||||||contents author
doc-notice|note||||||||author
doc-pagebreak|separator|named flat|||||||contents author
doc-pagelist|navigation||||||||author
doc-part|landmark||||||||author
doc-preface|landmark||||||||author
doc-prologue|landmark||||||||author
doc-pullquote|section||||||||author
doc-qna|section||||||||author
doc-subtitle|sectionhead||||||||contents author
doc-tip|note||||||||author
doc-toc|navigation||||||||author
doc-pagefooter|section||||||||prohibited
doc-pageheader|section||||||||prohibited'
]

{ #category : 'accessing' }
HTML5AriaRole class >> draftNames [
	"Answer the roles that only the draft of WAI-ARIA 1.3 has: https://www.w3.org/TR/wai-aria-1.3/"

	^ #( 'comment' 'image' 'mark' 'sectionfooter' 'sectionheader' 'suggestion' )
]

{ #category : 'testing' }
HTML5AriaRole class >> isForPages: aString [
	"Is there a role with this name that a page may use?"

	^ (self named: aString) in: [ :role | role isNotNil and: [ role isAbstract not ] ]
]

{ #category : 'accessing' }
HTML5AriaRole class >> named: aString [
	"Answer nil when no specification has the role. The names are in lowercase."

	^ self roles at: aString ifAbsent: [ nil ]
]

{ #category : 'private' }
HTML5AriaRole class >> readData [

	| all |
	all := Dictionary new.
	self data linesDo: [ :line |
			| role |
			role := self new fields: ($| split: line).
			all at: role name put: role ].
	^ all
]

{ #category : 'class initialization' }
HTML5AriaRole class >> reset [
	"After a change of the data."

	roles := nil
]

{ #category : 'accessing' }
HTML5AriaRole class >> roles [

	^ roles ifNil: [ roles := self readData ]
]

{ #category : 'private' }
HTML5AriaRole >> allAttributes [

	^ self parents inject: (Set withAll: ownAttributes) , requiredAttributes into: [ :all :each |
			  all
				  addAll: each allAttributes;
				  yourself ]
]

{ #category : 'private' }
HTML5AriaRole >> allRequiredAttributes [

	^ self parents
		  inject: requiredAttributes
		  into: [ :all :each | all , (each allRequiredAttributes reject: [ :one | all includes: one ]) ]
]

{ #category : 'testing' }
HTML5AriaRole >> allowsAttribute: aString [

	^ self attributes includes: aString
]

{ #category : 'accessing' }
HTML5AriaRole >> attributes [
	"Answer the names of all attributes that an element of this role can have, with those of my parents."

	^ attributes ifNil: [ attributes := self allAttributes reject: [ :each | prohibitedAttributes includes: each ] ]
]

{ #category : 'accessing' }
HTML5AriaRole >> contextRoles [
	"Answer the names of the roles that I must be in, or an empty array."

	^ contextRoles
]

{ #category : 'initialization' }
HTML5AriaRole >> fields: anArray [
	"See the method data of my class."

	| words |
	words := anArray collect: [ :each | each substrings asArray ].
	name := anArray first.
	parentNames := words second.
	isAbstract := words third includes: 'abstract'.
	needsName := words third includes: 'named'.
	hidesChildren := words third includes: 'flat'.
	ownAttributes := words fourth.
	requiredAttributes := words fifth.
	prohibitedAttributes := words sixth.
	defaults := words seventh.
	ownedRoles := words eighth.
	contextRoles := words at: 9.
	nameSources := words at: 10
]

{ #category : 'testing' }
HTML5AriaRole >> hidesChildren [
	"Are the children of an element with this role presentational, so that a screen reader gets only their text?"

	^ hidesChildren
]

{ #category : 'testing' }
HTML5AriaRole >> isA: aString [
	"Is this my name, or that of a role above me?"

	^ name = aString or: [ self parents anySatisfy: [ :each | each isA: aString ] ]
]

{ #category : 'testing' }
HTML5AriaRole >> isAbstract [
	"No page may use me: I am there only for what other roles inherit."

	^ isAbstract
]

{ #category : 'testing' }
HTML5AriaRole >> isNameProhibited [

	^ nameSources includes: 'prohibited'
]

{ #category : 'testing' }
HTML5AriaRole >> isOfCore [
	"Am I a role of WAI-ARIA itself, and not one of its modules for books and for pictures?"

	^ ((name beginsWith: 'doc-') or: [ name beginsWith: 'graphics-' ]) not
]

{ #category : 'testing' }
HTML5AriaRole >> isPresentational [

	^ name = 'none' or: [ name = 'presentation' ]
]

{ #category : 'testing' }
HTML5AriaRole >> isWidget [

	^ self isA: 'widget'
]

{ #category : 'testing' }
HTML5AriaRole >> mayOwn: anotherRole [
	"The specification says of a role what it must own, and of others where they must be. A table must own rows, and a caption must be in a table."

	^ (self ownedRoles includes: anotherRole name) or: [ anotherRole contextRoles includes: name ]
]

{ #category : 'accessing' }
HTML5AriaRole >> name [

	^ name
]

{ #category : 'testing' }
HTML5AriaRole >> needsName [

	^ needsName
]

{ #category : 'accessing' }
HTML5AriaRole >> ownedRoles [
	"Answer the names of the roles of my children, or an empty array when they can have any."

	^ ownedRoles
]

{ #category : 'accessing' }
HTML5AriaRole >> parents [

	^ parentNames collect: [ :each | self class named: each ]
]

{ #category : 'printing' }
HTML5AriaRole >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		nextPutAll: name
]

{ #category : 'accessing' }
HTML5AriaRole >> prohibitedAttributes [
	"Answer those that an element of this role must not have. Children of mine do not inherit them."

	^ prohibitedAttributes
]

{ #category : 'accessing' }
HTML5AriaRole >> requiredAttributes [
	"Answer those that an element must have, with those that a parent asks for, but without those that have a value anyway."

	^ self allRequiredAttributes reject: [ :each | defaults includes: each ]
]

{ #category : 'testing' }
HTML5AriaRole >> takesNameFromContent [

	^ nameSources includes: 'contents'
]
