"
I know which lines start a block of HTML in Markdown. All that follows such a line is HTML, up to an empty line, so a paragraph must not start with one by chance.

```smalltalk
HTML5MarkupStart is: '<iframe src=""a""></iframe> and more' afterText: false. ""true""
HTML5MarkupStart is: '<sub>1</sub> and more' afterText: false. ""false""
HTML5MarkupStart is: '<sub>' afterText: false. ""true""
```

These are the seven conditions of the section ""HTML blocks"" of CommonMark. The last one, a single tag in the whole line, does not count inside a paragraph.
"
Class {
	#name : 'HTML5MarkupStart',
	#superclass : 'Object',
	#classInstVars : [
		'names'
	],
	#category : 'HTML5-Markdown-Spelling',
	#package : 'HTML5-Markdown',
	#tag : 'Spelling'
}

{ #category : 'private' }
HTML5MarkupStart class >> endOfNameIn: aLine from: start [
	"Answer the index after the name of the tag, or the same index when there is none."

	| index |
	(start <= aLine size and: [ HTML5BaseAddress isASCIILetter: (aLine at: start) ]) ifFalse: [ ^ start ].
	index := start.
	[ index <= aLine size and: [ (HTML5CharacterKind of: (aLine at: index)) == #letter or: [ (aLine at: index) == $- ] ] ]
		whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : 'private' }
HTML5MarkupStart class >> endOfTagIn: aLine from: anInteger [
	"Answer the index of the sign > that ends the tag, or 0."

	| quote |
	anInteger to: aLine size do: [ :index |
			| character |
			character := aLine at: index.
			quote
				ifNil: [
						character == $> ifTrue: [ ^ index ].
						(character == $" or: [ character == $' ]) ifTrue: [ quote := character ] ]
				ifNotNil: [ character == quote ifTrue: [ quote := nil ] ] ].
	^ 0
]

{ #category : 'testing' }
HTML5MarkupStart class >> endsAtEndTag: aName [
	"Answer whether a block that starts with this tag goes on over empty lines. It ends with the first line that has the end tag of any of these four."

	^ #( 'pre' 'script' 'style' 'textarea' ) includes: aName
]

{ #category : 'private' }
HTML5MarkupStart class >> endsName: aLine at: anInteger [

	anInteger > aLine size ifTrue: [ ^ true ].
	^ (aLine at: anInteger) == $> or: [
		  (aLine at: anInteger) == Character space or: [ (aLine allButFirst: anInteger - 1) beginsWith: '/>' ] ]
]

{ #category : 'testing' }
HTML5MarkupStart class >> hasEndTagIn: aString [
	"Answer whether the string has an end tag that ends such a block."

	| text |
	text := HTML5Characters lowercase: aString.
	^ #( '</pre>' '</script>' '</style>' '</textarea>' ) anySatisfy: [ :each | text includesSubstring: each ]
]

{ #category : 'testing' }
HTML5MarkupStart class >> is: aLine afterText: aBoolean [
	"The line starts with the character <. An address between < and > is no tag."

	| start stop |
	aLine size < 2 ifTrue: [ ^ false ].
	start := (aLine at: 2) == $/
		         ifTrue: [ 3 ]
		         ifFalse: [ 2 ].
	(start = 2 and: [ self isDeclaration: aLine ]) ifTrue: [ ^ true ].
	stop := self endOfNameIn: aLine from: start.
	(stop > start and: [ self endsName: aLine at: stop ]) ifFalse: [ ^ false ].
	(self isBlockName: (aLine copyFrom: start to: stop - 1) isStart: start = 2) ifTrue: [ ^ true ].
	^ aBoolean not and: [ (self endOfTagIn: aLine from: stop) = aLine trimRight size ]
]

{ #category : 'testing' }
HTML5MarkupStart class >> isBlockName: aString isStart: aBoolean [
	"Answer whether an element with this name starts a block, whatever follows in the line. The end tags of the first four do not."

	| tag |
	tag := HTML5Characters lowercase: aString.
	^ (self names includes: tag) or: [ aBoolean and: [ #( 'pre' 'script' 'style' 'textarea' ) includes: tag ] ]
]

{ #category : 'private' }
HTML5MarkupStart class >> isDeclaration: aLine [
	"A comment, an instruction or a declaration."

	(aLine at: 2) == $? ifTrue: [ ^ true ].
	^ (aLine at: 2) == $! and: [
			  aLine size > 2 and: [
				  (HTML5BaseAddress isASCIILetter: (aLine at: 3)) or: [ (aLine beginsWith: '<!--') or: [ aLine beginsWith: '<![CDATA[' ] ] ] ]
]

{ #category : 'accessing' }
HTML5MarkupStart class >> names [

	^ names ifNil: [ names := self newNames ]
]

{ #category : 'private' }
HTML5MarkupStart class >> newNames [
	"The names in the sixth condition."

	^ #( address article aside base basefont blockquote body caption center col colgroup dd details dialog dir div dl dt fieldset
	     figcaption figure footer form frame frameset h1 h2 h3 h4 h5 h6 head header hr html iframe legend li link main menu menuitem
	     nav noframes ol optgroup option p param search section summary table tbody td tfoot th thead title tr track ul )
		  collect: [ :each | each asString ]
		  as: Set
]

{ #category : 'class initialization' }
HTML5MarkupStart class >> reset [

	<script>
	names := nil
]
