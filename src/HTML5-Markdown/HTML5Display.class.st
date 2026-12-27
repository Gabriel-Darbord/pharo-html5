"
I say how a browser shows an element when a page has no style sheet: the value of `display` that the HTML Standard gives it in chapter 15, Rendering.

```smalltalk
| page |
page := HTML5Parser parse: '<p>One <b>two</b><p hidden>three'.
HTML5Display of: (page firstElementNamed: 'p'). ""#block""
HTML5Display of: (page firstElementNamed: 'b'). ""#inline""
HTML5Display of: (page elementsNamed: 'p') last. ""#none""
```

My answers are `#none`, `#inline`, `#block`, `#inlineBlock`, `#replaced` for an element that shows something else than its content, such as an image, `#break`, `#select`, `#table`, `#caption`, `#rowGroup`, `#row` and `#cell`.

I read no `style` attribute and no style sheet.
"
Class {
	#name : 'HTML5Display',
	#superclass : 'Object',
	#classInstVars : [
		'kinds'
	],
	#category : 'HTML5-Markdown-Text',
	#package : 'HTML5-Markdown',
	#tag : 'Text'
}

{ #category : 'testing' }
HTML5Display class >> isBlock: anElement [
	"Answer whether the element starts on a line of its own, by its name only. The parts of a table do."

	^ anElement isHTML and: [
		  #( #block #table #caption #rowGroup #row #cell ) includes: (self kinds at: anElement name ifAbsent: [ #inline ]) ]
]

{ #category : 'testing' }
HTML5Display class >> isHidden: anElement kind: aSymbol [
	"Answer whether an attribute hides the element, or its place. A hidden row still has its box: see HTML5InnerText."

	| tag |
	aSymbol == #none ifTrue: [ ^ true ].
	((anElement includesAttribute: 'hidden') and: [ aSymbol ~~ #row and: [ aSymbol ~~ #rowGroup ] ]) ifTrue: [ ^ true ].
	tag := anElement name.
	tag == #dialog ifTrue: [ ^ (anElement includesAttribute: 'open') not ].
	(anElement includesAttribute: 'popover') ifTrue: [ ^ true ].
	tag == #input ifTrue: [ ^ (HTML5Characters lowercase: (anElement attributeAt: 'type' ifAbsent: [ '' ])) = 'hidden' ].
	tag == #audio ifTrue: [ ^ (anElement includesAttribute: 'controls') not ].
	tag == #form ifTrue: [ ^ self isTablePart: anElement parent ].
	^ false
]

{ #category : 'testing' }
HTML5Display class >> isNeverShown: anElement [
	"Answer whether no attribute could make a browser show the element, by its name only."

	^ anElement isHTML not or: [ anElement name == #noscript or: [ (self kinds at: anElement name ifAbsent: [ #inline ]) == #none ] ]
]

{ #category : 'testing' }
HTML5Display class >> isPicturePart: aNodeOrNil [
	"Answer whether the node is an element of SVG that shows no HTML inside."

	^ aNodeOrNil isNotNil and: [ aNodeOrNil isElement and: [ aNodeOrNil isSVG and: [ (aNodeOrNil isNamed: 'foreignObject') not ] ] ]
]

{ #category : 'testing' }
HTML5Display class >> isTablePart: aNodeOrNil [

	^ aNodeOrNil isNotNil and: [
		  aNodeOrNil isElement and: [ aNodeOrNil isHTML and: [ #( table thead tbody tfoot tr ) includes: aNodeOrNil name ] ] ]
]

{ #category : 'accessing' }
HTML5Display class >> kinds [

	^ kinds ifNil: [ kinds := self newKinds ]
]

{ #category : 'initialization' }
HTML5Display class >> newKinds [
	"An element with another name is inline."

	| table |
	table := IdentityDictionary new.
	#( #none #( area base basefont datalist head link meta noembed noframes param rp script style template title )
	   #block #( address article aside blockquote body center dd details dialog dir div dl dt fieldset figcaption figure footer
	      form frame frameset h1 h2 h3 h4 h5 h6 header hgroup hr html legend li listing main menu nav ol optgroup option p plaintext
	      pre search section summary ul xmp )
	   #inlineBlock #( button marquee ) #replaced #( audio canvas embed iframe img input meter object progress textarea video )
	   #select #( select ) #break #( br ) #table #( table ) #caption #( caption ) #none #( colgroup col ) #rowGroup #( thead tbody
	      tfoot ) #row #( tr ) #cell #( td th ) ) pairsDo: [ :kind :names | names do: [ :each | table at: each put: kind ] ].
	^ table
]

{ #category : 'accessing' }
HTML5Display class >> numberIn: aString ifNone: aBlock [
	"Answer the number at the start of the value of an attribute, as in the rules for parsing integers of the standard."

	| text sign digits |
	text := aString trimLeft.
	sign := (text beginsWith: '-')
		        ifTrue: [ -1 ]
		        ifFalse: [ 1 ].
	((text beginsWith: '-') or: [ text beginsWith: '+' ]) ifTrue: [ text := text allButFirst ].
	digits := text copyFrom: 1 to: (text findFirst: [ :each | (each between: $0 and: $9) not ]) - 1 \\ (text size + 1).
	^ digits ifEmpty: aBlock ifNotEmpty: [ sign * digits asInteger ]
]

{ #category : 'accessing' }
HTML5Display class >> of: anElement [

	^ self of: anElement scripting: true
]

{ #category : 'accessing' }
HTML5Display class >> of: anElement scripting: aBoolean [
	"In a browser that runs scripts, the element noscript is not shown."

	| kind |
	anElement isHTML ifFalse: [ ^ self ofForeign: anElement ].
	kind := self kinds at: anElement name ifAbsent: [ #inline ].
	(self isPicturePart: anElement parent) ifTrue: [ ^ #none ].
	(anElement name == #noscript and: [ aBoolean ]) ifTrue: [ ^ #none ].
	(self isHidden: anElement kind: kind) ifTrue: [ ^ #none ].
	^ kind
]

{ #category : 'private' }
HTML5Display class >> ofForeign: anElement [
	"The style sheets of SVG and of MathML Core."

	anElement isMathML ifTrue: [
			| parent |
			parent := anElement parent.
			^ (parent isNotNil and: [
				   parent isElement and: [
					   parent isMathML and: [ (parent isNamed: 'semantics') and: [ parent childElements first ~~ anElement ] ] ] ])
				  ifTrue: [ #none ]
				  ifFalse: [ #inline ] ].
	(#( 'defs' 'clipPath' 'mask' 'marker' 'pattern' 'symbol' 'linearGradient' 'radialGradient' 'filter' 'title' 'desc' 'metadata'
	    'style' 'script' 'use' ) includes: anElement name) ifTrue: [ ^ #none ].
	^ (#( 'text' 'foreignObject' ) includes: anElement name)
		  ifTrue: [ #block ]
		  ifFalse: [ #inline ]
]

{ #category : 'testing' }
HTML5Display class >> preservesSpace: anElement [
	"Answer whether white space in the element stays as it is."

	^ anElement isHTML and: [ #( pre listing xmp plaintext ) includes: anElement name ]
]

{ #category : 'class initialization' }
HTML5Display class >> reset [

	<script>
	kinds := nil
]
