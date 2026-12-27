"
I write the tables of HTML5AriaRole, HTML5AriaAttribute and HTML5LanguageTag from the texts of the specifications of the W3C and from the language registry of IANA. The repository does not keep these texts, because they are long: `scripts/accessibility/fetch-specifications.sh` downloads them.

```st
(HTML5AriaGenerator on: 'scripts/accessibility/cache/specifications' asFileReference) generate
```

I read the specifications with HTML5Parser. A test compares the methods that I would write with those that are there, when the texts are there.
"
Class {
	#name : 'HTML5AriaGenerator',
	#superclass : 'Object',
	#instVars : [
		'directory'
	],
	#category : 'HTML5-Accessibility-Generator',
	#package : 'HTML5-Accessibility-Generator'
}

{ #category : 'instance creation' }
HTML5AriaGenerator class >> on: aFileReference [
	"The directory with the texts."

	^ self new
		  directory: aFileReference;
		  yourself
]

{ #category : 'generating' }
HTML5AriaGenerator >> attributesSource [

	^ self
		  source: 'Each attribute, its type, and the words that it can be.'
		  lines:
		  ((self sectionsIn: 'wai-aria-1.2.html' withClasses: #( 'state' 'property' )) collect: [ :each | self lineOfAttribute: each ])
]

{ #category : 'private' }
HTML5AriaGenerator >> cell: aString in: aSection [
	"Answer the cell of the table that has this class, or nil."

	^ aSection firstElementSelect: [ :each | (each isNamed: 'td') and: [ each hasClass: aString ] ]
]

{ #category : 'private' }
HTML5AriaGenerator >> defaultsIn: aSection [
	"The cell has the names and the values of attributes as pieces of code."

	^ (self cell: 'implicit-values' in: aSection) ifNil: [ '' ] ifNotNil: [ :cell |
		  ' ' join:
			  ((cell elementsNamed: 'code') collect: [ :each | each text trimBoth ] thenSelect: [ :each | each beginsWith: 'aria-' ]) ]
]

{ #category : 'initialization' }
HTML5AriaGenerator >> directory: aFileReference [

	directory := aFileReference
]

{ #category : 'generating' }
HTML5AriaGenerator >> generate [

	HTML5AriaRole class compile: self rolesSource classified: 'data'.
	HTML5AriaAttribute class compile: self attributesSource classified: 'data'.
	HTML5LanguageTag class compile: self languagesSource classified: 'data'.
	{
		HTML5AriaRole.
		HTML5AriaAttribute.
		HTML5LanguageTag } do: [ :each | each reset ]
]

{ #category : 'generating' }
HTML5AriaGenerator >> languagesSource [
	"The registry has a record for each subtag, between lines of two percent signs."

	| names type |
	names := OrderedCollection new.
	self registryLines do: [ :line |
			(line beginsWith: 'Type: ') ifTrue: [ type := line allButFirst: 6 ].
			((line beginsWith: 'Subtag: ') and: [ type = 'language' ]) ifTrue: [ names add: (line allButFirst: 8) trimBoth ] ].
	^ self
		  source: ('The languages of the registry of IANA of <1s>.' expandMacrosWith: self registryDate)
		  lines: ((names asArray groupsOf: 20 atATimeCollect: [ :group | group ]) collect: [ :group | ' ' join: group ])
]

{ #category : 'private' }
HTML5AriaGenerator >> lineOfAttribute: aSection [
	"The default has a word behind it. Two words with a plus between them are no word of their own: aria-relevant says so what two words mean together."

	| words type |
	type := (self cell: 'state-value' in: aSection) ifNil: [ self cell: 'property-value' in: aSection ].
	words := (aSection elementsWithClass: 'value-name')
		         collect: [ :each | (each text copyWithout: $:) substrings copyWithout: '(default)' ]
		         thenSelect: [ :each | each size = 1 ].
	^ '|' join: {
			  aSection id.
			  (type text copyWithout: Character space) trimBoth.
			  (' ' join: (words collect: [ :each | each first ])) }
]

{ #category : 'private' }
HTML5AriaGenerator >> lineOfRole: aSection [

	^ '|' join: {
			  aSection id.
			  (self namesAt: 'role-parent' in: aSection).
			  (self wordsAbout: aSection).
			  (self namesAt: 'role-properties' in: aSection).
			  (self namesAt: 'role-required-properties' in: aSection).
			  (self namesAt: 'role-disallowed' in: aSection).
			  (self defaultsIn: aSection).
			  (self namesAt: 'role-mustcontain' in: aSection).
			  (self namesAt: 'role-scope' in: aSection).
			  (self textAt: 'role-namefrom' in: aSection) }
]

{ #category : 'private' }
HTML5AriaGenerator >> namesAt: aString in: aSection [
	"Answer the names that the cell has links to. In a list, the first link of an item counts: the others say what is in it."

	| items |
	items := (self cell: aString in: aSection) ifNil: [ ^ '' ] ifNotNil: [ :cell |
			         (cell elementsNamed: 'li')
				         ifEmpty: [ cell elementsNamed: 'a' ]
				         ifNotEmpty: [ :list | list collect: [ :each | each firstElementNamed: 'a' ] ] ].
	^ ' ' join: (items collect: [ :each | each text substrings first ] as: OrderedCollection) removeDuplicates
]

{ #category : 'accessing' }
HTML5AriaGenerator >> registryDate [
	"The first line of the registry says it."

	^ (self registryLines first copyAfter: $:) trimBoth
]

{ #category : 'private' }
HTML5AriaGenerator >> registryLines [

	^ (directory / 'language-subtag-registry') contents lines
]

{ #category : 'generating' }
HTML5AriaGenerator >> rolesSource [
	"The second version of a role of publishing replaces the first. The specification has no table for none, which is another name of presentation."

	| lines |
	lines := OrderedDictionary new.
	#( 'wai-aria-1.2.html' 'graphics-aria-1.0.html' 'dpub-aria-1.0.html' 'dpub-aria-1.1.html' ) do: [ :file |
		(self sectionsIn: file withClasses: #( 'role' )) do: [ :each | lines at: each id put: (self lineOfRole: each) ] ].
	lines at: 'none' put: 'none' , ((lines at: 'presentation') allButFirst: 'presentation' size).
	^ self
		  source:
		  'Each role: its parents, whether it is abstract, needs a name or has flat children, the attributes of its own, those that it must have, must not have, and has a value for, the roles that it owns, those that it must be in, and where its name comes from.'
		  lines: lines values
]

{ #category : 'private' }
HTML5AriaGenerator >> sectionsIn: aString withClasses: aCollection [

	^ (HTML5Parser parseFile: directory / aString) elementsSelect: [ :each |
		  (each isNamed: 'section') and: [ each id isNotNil and: [ each classes includesAny: aCollection ] ] ]
]

{ #category : 'private' }
HTML5AriaGenerator >> source: aString lines: aCollection [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'data';
				  cr;
				  tab;
				  nextPut: $";
				  nextPutAll: aString;
				  nextPutAll: ' HTML5AriaGenerator writes me."';
				  cr;
				  cr;
				  tab;
				  nextPutAll: '^ '''.
			  aCollection do: [ :line | stream nextPutAll: line ] separatedBy: [ stream cr ].
			  stream nextPut: $' ]
]

{ #category : 'private' }
HTML5AriaGenerator >> textAt: aString in: aSection [

	^ (self cell: aString in: aSection) ifNil: [ '' ] ifNotNil: [ :cell | (' ' join: cell text substrings) asLowercase ]
]

{ #category : 'private' }
HTML5AriaGenerator >> wordsAbout: aSection [
	"abstract, named when it needs a name, flat when its children are presentational."

	^ ' ' join: (#( #( 'role-abstract' 'abstract' ) #( 'role-namerequired' 'named' ) #( 'role-childpresentational'
		         'flat' ) )
			   select: [ :each | (self textAt: each first in: aSection) beginsWith: 'true' ]
			   thenCollect: [ :each | each last ])
]
