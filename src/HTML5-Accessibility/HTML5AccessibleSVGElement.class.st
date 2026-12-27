"
I know what the elements of SVG mean to a screen reader, as the SVG Accessibility API Mappings say: https://www.w3.org/TR/2026/WD-svg-aam-1.0-20261216/

A screen reader leaves out most shapes. It gets those for which the author wrote a title, a description, a role or another ARIA attribute.
"
Class {
	#name : 'HTML5AccessibleSVGElement',
	#superclass : 'HTML5AccessibleElement',
	#category : 'HTML5-Accessibility-Tree',
	#package : 'HTML5-Accessibility',
	#tag : 'Tree'
}

{ #category : 'roles' }
HTML5AccessibleSVGElement >> findImplicitRole [
	"Answer none for a shape that the author says nothing about."

	| name role |
	name := element name.
	name = 'svg' ifTrue: [ ^ 'graphics-document' ].
	name = 'text' ifTrue: [ ^ 'group' ].
	name = 'a' ifTrue: [
			^ (self isLink or: [ self isDescribed ])
				  ifTrue: [
						  self isLink
							  ifTrue: [ 'link' ]
							  ifFalse: [ 'group' ] ]
				  ifFalse: [ 'none' ] ].
	role := self roleOfShape.
	role ifNil: [ ^ nil ].
	^ self isDescribed
		  ifTrue: [ role ]
		  ifFalse: [ 'none' ]
]

{ #category : 'names' }
HTML5AccessibleSVGElement >> hostDescriptionIn: aSearch [

	^ element childElements
		  detect: [ :each | each isSVG and: [ each isNamed: 'desc' ] ]
		  ifFound: [ :desc | desc text ]
		  ifNone: [ '' ]
]

{ #category : 'names' }
HTML5AccessibleSVGElement >> hostTextIn: aSearch [

	| title |
	title := element childElements detect: [ :each | each isSVG and: [ each isNamed: 'title' ] ] ifNone: [ nil ].
	(title isNotNil and: [ title text trimBoth isNotEmpty ]) ifTrue: [ ^ title text ].
	^ self isLink
		  ifTrue: [ self attributeAt: 'xlink:title' ]
		  ifFalse: [ '' ]
]

{ #category : 'testing' }
HTML5AccessibleSVGElement >> isDescribed [

	^ self hasPresentationConflict or: [
			  element childElements anySatisfy: [ :each |
				  each isSVG and: [ ((each isNamed: 'title') or: [ each isNamed: 'desc' ]) and: [ each text trimBoth isNotEmpty ] ] ] ]
]

{ #category : 'testing' }
HTML5AccessibleSVGElement >> isLink [

	^ (tree statesFor: element) isLink: element
]

{ #category : 'focus' }
HTML5AccessibleSVGElement >> isNativelyFocusable [

	^ self isLink
]

{ #category : 'roles' }
HTML5AccessibleSVGElement >> isPresentational [

	^ super isPresentational or: [ self explicitRole isNil and: [ self implicitRole = 'none' ] ]
]

{ #category : 'names' }
HTML5AccessibleSVGElement >> lastTextIn: aSearch [
	"SVG has no attribute title."

	^ ''
]

{ #category : 'roles' }
HTML5AccessibleSVGElement >> roleOfShape [

	| name |
	name := element name.
	(#( 'circle' 'ellipse' 'line' 'path' 'polygon' 'polyline' 'rect' ) includes: name) ifTrue: [ ^ 'graphics-symbol' ].
	(#( 'g' 'foreignObject' 'textPath' 'tspan' ) includes: name) ifTrue: [ ^ 'group' ].
	(#( 'symbol' 'use' ) includes: name) ifTrue: [ ^ 'graphics-object' ].
	^ name = 'image' ifTrue: [ 'img' ]
]

{ #category : 'names' }
HTML5AccessibleSVGElement >> takesNameFromContent [

	^ super takesNameFromContent or: [ self explicitRole isNil and: [ #( 'text' 'tspan' 'textPath' ) includes: element name ] ]
]
