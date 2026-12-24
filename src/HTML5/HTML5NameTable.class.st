"
I know the usual names of elements and attributes. The tokenizer asks me for the name between two indexes of its input, and I answer the one Symbol that stands for it, without a copy of the characters. The tree construction can then compare such names by identity.

I answer a new String for a name that I do not know. Every name the parsing rules of the standard mention must be in me: a rule never matches a name that is only equal to its own.

```smalltalk
HTML5NameTable default nameIn: '<div class>' from: 2 to: 4. ""#div""
```

I am an open hash table: a name is at the index its hash gives, or at one of the next.
"
Class {
	#name : 'HTML5NameTable',
	#superclass : 'Object',
	#instVars : [
		'names'
	],
	#classInstVars : [
		'default'
	],
	#category : 'HTML5-Tokenizer',
	#package : 'HTML5',
	#tag : 'Tokenizer'
}

{ #category : 'accessing' }
HTML5NameTable class >> attributeNames [
	"The attributes the parsing rules mention, and those that pages have most."

	^ #( accept action align allow alt async autocomplete autofocus bgcolor border cellpadding cellspacing charset checked class
	     color cols colspan content controls crossorigin d datetime decoding defer dir disabled download encoding enctype face fetchpriority
	     fill for frameborder headers height hidden href hreflang 'http-equiv' id integrity is itemid itemprop itemref itemscope
	     itemtype lang language loading maxlength media method min max minlength multiple name novalidate nonce onclick onload pattern
	     placeholder points poster preload property readonly rel required role rows rowspan scope selected shape size sizes span spellcheck
	     src srcdoc srcset start step stroke style tabindex target title transform type usemap valign value viewbox viewBox width
	     wrap x x1 x2 xmlns 'xmlns:xlink' 'xml:lang' 'xml:space' 'xlink:href' y y1 y2 'aria-hidden' 'aria-label' 'aria-labelledby'
	     'aria-expanded' 'aria-controls' 'data-id' 'data-src' cx cy r rx ry 'stroke-width' 'stroke-linecap' 'stroke-linejoin'
	     'fill-rule' 'clip-rule' shadowrootmode definitionurl )
]

{ #category : 'accessing' }
HTML5NameTable class >> default [

	^ default ifNil: [ default := self new ]
]

{ #category : 'accessing' }
HTML5NameTable class >> elementNames [
	"The elements of HTML, those of today and those the parsing rules still mention, then those of MathML and SVG that the rules mention. The names of SVG are as the tokenizer gives them, in lowercase, and then as the tree has them."

	^ #( a abbr acronym address applet area article aside audio b base basefont bdi bdo bgsound big blockquote body br button canvas
	     caption center cite code col colgroup data datalist dd del details dfn dialog dir div dl dt em embed fieldset figcaption
	     figure font footer form frame frameset h1 h2 h3 h4 h5 h6 head header hgroup hr html i iframe image img input ins kbd keygen
	     label legend li link listing main map mark marquee math menu menuitem meta meter nav nobr noembed noframes noscript object
	     ol optgroup option output p param picture plaintext pre progress q rb rp rt rtc ruby s samp script search section select selectedcontent
	     slot small source span strike strong style sub summary sup svg table tbody td template textarea tfoot th thead time title
	     tr track tt u ul var video wbr xmp mi mo mn ms mtext mrow mfrac msup msub mglyph malignmark semantics annotation #'annotation-xml'
	     desc g path rect circle line polyline polygon ellipse defs use text tspan symbol stop mask pattern filter marker foreignobject
	     foreignObject clippath clipPath lineargradient linearGradient radialgradient radialGradient textpath textPath )
]

{ #category : 'class initialization' }
HTML5NameTable class >> reset [
	"After a change of the names."

	default := nil
]

{ #category : 'private' }
HTML5NameTable >> add: aSymbol [

	| index |
	index := self indexOf: aSymbol from: 1 to: aSymbol size.
	names at: index put: aSymbol
]

{ #category : 'private' }
HTML5NameTable >> indexOf: aString from: start to: stop [
	"Answer the index where the name is, or the empty one where it would be."

	| hash mask index |
	hash := 0.
	start to: stop do: [ :each | hash := hash * 31 + (aString at: each) asInteger bitAnd: 16rFFFFFF ].
	mask := names size - 1.
	index := (hash bitAnd: mask) + 1.
	[
		self
			isAt: index
			theNameIn: aString
			from: start
			to: stop ] whileFalse: [ index := (index bitAnd: mask) + 1 ].
	^ index
]

{ #category : 'initialization' }
HTML5NameTable >> initialize [

	super initialize.
	names := Array new: 2048.
	self class elementNames do: [ :each | self add: each ].
	self class attributeNames do: [ :each | self add: each ]
]

{ #category : 'private' }
HTML5NameTable >> isAt: index theNameIn: aString from: start to: stop [
	"An empty index ends the search too."

	| name offset |
	name := names at: index.
	name ifNil: [ ^ true ].
	name size = (stop - start + 1) ifFalse: [ ^ false ].
	offset := start - 1.
	1 to: name size do: [ :each | (name at: each) == (aString at: offset + each) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'accessing' }
HTML5NameTable >> nameFor: aString [

	^ self nameIn: aString from: 1 to: aString size
]

{ #category : 'accessing' }
HTML5NameTable >> nameIn: aString from: start to: stop [

	^ (names at: (self indexOf: aString from: start to: stop)) ifNil: [ HTML5TextBuffer copyOf: aString from: start to: stop ]
]
