"
I give the names of SVG and MathML their capitals back, and put some attributes in their namespace. The tokenizer makes all names lowercase, which is right for HTML only. The tables are those of parts 13.2.6.1 and 13.2.6.5 of the HTML Standard.

```smalltalk
HTML5ForeignNames default elementFor: 'lineargradient'. ""#linearGradient""
HTML5ForeignNames default elementFor: 'circle'. ""'circle'""
```
"
Class {
	#name : 'HTML5ForeignNames',
	#superclass : 'Object',
	#instVars : [
		'elements',
		'attributes',
		'namespaces'
	],
	#classInstVars : [
		'default'
	],
	#category : 'HTML5-Tree Construction',
	#package : 'HTML5',
	#tag : 'Tree Construction'
}

{ #category : 'accessing' }
HTML5ForeignNames class >> default [

	^ default ifNil: [ default := self new ]
]

{ #category : 'tables' }
HTML5ForeignNames class >> namespacedAttributes [
	"13.2.6.1 Creating and inserting nodes: adjust foreign attributes"

	^ #( #( 'xlink:actuate' xlink ) #( 'xlink:arcrole' xlink ) #( 'xlink:href' xlink ) #( 'xlink:role' xlink )
	     #( 'xlink:show' xlink ) #( 'xlink:title' xlink ) #( 'xlink:type' xlink ) #( 'xml:lang' xml ) #( 'xml:space' xml )
	     #( xmlns xmlns ) #( 'xmlns:xlink' xmlns ) )
]

{ #category : 'class initialization' }
HTML5ForeignNames class >> reset [
	"After a change of the tables."

	default := nil
]

{ #category : 'tables' }
HTML5ForeignNames class >> svgAttributes [
	"13.2.6.1 Creating and inserting nodes: adjust SVG attributes"

	^ #( attributeName attributeType baseFrequency baseProfile calcMode clipPathUnits diffuseConstant edgeMode filterUnits
	     glyphRef gradientTransform gradientUnits kernelMatrix kernelUnitLength keyPoints keySplines keyTimes lengthAdjust
	     limitingConeAngle markerHeight markerUnits markerWidth maskContentUnits maskUnits numOctaves pathLength patternContentUnits
	     patternTransform patternUnits pointsAtX pointsAtY pointsAtZ preserveAlpha preserveAspectRatio primitiveUnits refX refY repeatCount
	     repeatDur requiredExtensions requiredFeatures specularConstant specularExponent spreadMethod startOffset stdDeviation
	     stitchTiles surfaceScale systemLanguage tableValues targetX targetY textLength viewBox viewTarget xChannelSelector
	     yChannelSelector zoomAndPan )
]

{ #category : 'tables' }
HTML5ForeignNames class >> svgElements [
	"13.2.6.5 The rules for parsing tokens in foreign content: any other start tag"

	^ #( altGlyph altGlyphDef altGlyphItem animateColor animateMotion animateTransform clipPath feBlend feColorMatrix feComponentTransfer
	     feComposite feConvolveMatrix feDiffuseLighting feDisplacementMap feDistantLight feDropShadow feFlood feFuncA feFuncB feFuncG
	     feFuncR feGaussianBlur feImage feMerge feMergeNode feMorphology feOffset fePointLight feSpecularLighting feSpotLight
	     feTile feTurbulence foreignObject glyphRef linearGradient radialGradient textPath )
]

{ #category : 'adjusting' }
HTML5ForeignNames >> adjust: aTag namespace: aSymbol [
	"Adjust SVG attributes or MathML attributes, and then foreign attributes, for the tag."

	aTag attributes ifNil: [ ^ self ].
	aTag attributes: (aTag attributes collect: [ :each | self adjusted: each namespace: aSymbol ])
]

{ #category : 'private' }
HTML5ForeignNames >> adjusted: anAttribute namespace: aSymbol [

	| name namespace |
	name := aSymbol == #svg
		        ifTrue: [ attributes at: anAttribute name ifAbsent: [ anAttribute name ] ]
		        ifFalse: [
				        anAttribute name = 'definitionurl'
					        ifTrue: [ 'definitionURL' ]
					        ifFalse: [ anAttribute name ] ].
	namespace := namespaces at: name ifAbsent: [ nil ].
	(name == anAttribute name and: [ namespace isNil ]) ifTrue: [ ^ anAttribute ].
	^ HTML5Attribute new
		  name: name value: anAttribute value namespace: namespace;
		  yourself
]

{ #category : 'accessing' }
HTML5ForeignNames >> elementFor: aString [
	"Answer the name of the element of SVG for the name in a tag."

	^ elements at: aString ifAbsent: [ aString ]
]

{ #category : 'initialization' }
HTML5ForeignNames >> initialize [

	super initialize.
	elements := self lowercaseTableOf: self class svgElements.
	attributes := self lowercaseTableOf: self class svgAttributes.
	namespaces := Dictionary new.
	self class namespacedAttributes do: [ :each | namespaces at: each first put: each second ]
]

{ #category : 'private' }
HTML5ForeignNames >> lowercaseTableOf: anArray [

	| table |
	table := Dictionary new.
	anArray do: [ :each | table at: each asString asLowercase put: each ].
	^ table
]
