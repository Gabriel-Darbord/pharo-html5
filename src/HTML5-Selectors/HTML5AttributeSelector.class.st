"
I ask for an attribute, as `[href]`, or also for its value.

```smalltalk
| link |
link := (HTML5Parser parse: '<a href=""/Map.html"" rel=""next nofollow"" hreflang=en-GB>') querySelector: 'a'.
link matches: '[href=""/Map.html""]'. ""true""
link matches: '[href^=""/map""]'. ""false""
link matches: '[href^=""/map"" i]'. ""true""
link matches: '[href$="".html""]'. ""true""
link matches: '[href*=ap]'. ""true""
link matches: '[rel~=nofollow]'. ""true""
link matches: '[hreflang|=en]'. ""true""
```

The flag `i` makes capital and small letters the same, and `s` makes them different. Without a flag, HTML decides for each attribute: see `foldedNames` on my class side.
"
Class {
	#name : 'HTML5AttributeSelector',
	#superclass : 'HTML5SelectorPart',
	#instVars : [
		'prefix',
		'namespace',
		'name',
		'lowercaseName',
		'operator',
		'value',
		'flag',
		'lowercaseValue'
	],
	#classInstVars : [
		'foldedNames'
	],
	#category : 'HTML5-Selectors-Syntax',
	#package : 'HTML5-Selectors',
	#tag : 'Syntax'
}

{ #category : 'accessing' }
HTML5AttributeSelector class >> foldedNames [
	"The attributes whose values HTML compares without a difference between capital and small letters. This is the list of the standard: https://html.spec.whatwg.org/multipage/semantics-other.html#case-sensitivity-of-selectors"

	^ foldedNames ifNil: [
			  foldedNames := #( 'accept' 'accept-charset' 'align' 'alink' 'axis' 'bgcolor' 'charset' 'checked' 'clear' 'codetype'
			                    'color' 'compact' 'declare' 'defer' 'dir' 'direction' 'disabled' 'enctype' 'face' 'frame' 'hreflang'
			                    'http-equiv' 'lang' 'language' 'link' 'media' 'method' 'multiple' 'nohref' 'noresize' 'noshade' 'nowrap'
			                    'readonly' 'rel' 'rev' 'rules' 'scope' 'scrolling' 'selected' 'shape' 'target' 'text' 'type' 'valign'
			                    'valuetype' 'vlink' ) asSet ]
]

{ #category : 'class initialization' }
HTML5AttributeSelector class >> reset [
	"After a change of the names."

	foldedNames := nil
]

{ #category : 'private - matching' }
HTML5AttributeSelector >> compare: actual with: wanted [

	operator == #= ifTrue: [ ^ actual = wanted ].
	operator == #'|=' ifTrue: [
		^ (actual beginsWith: wanted) and: [ actual size = wanted size or: [ (actual at: wanted size + 1) = $- ] ] ].
	wanted ifEmpty: [ ^ false ].
	operator == #'^=' ifTrue: [ ^ actual beginsWith: wanted ].
	operator == #'$=' ifTrue: [ ^ actual endsWith: wanted ].
	operator == #'*=' ifTrue: [ ^ actual includesSubstring: wanted ].
	^ self class is: wanted aWordOf: actual
]

{ #category : 'private - matching' }
HTML5AttributeSelector >> foldsCaseFor: anElement [
	"Without a flag, HTML decides for each attribute."

	flag ifNotNil: [ ^ flag = 'i' ].
	^ namespace isNil and: [ anElement isHTML and: [ self class foldedNames includes: lowercaseName ] ]
]

{ #category : 'private - matching' }
HTML5AttributeSelector >> isNamed: aString attribute: anAttribute [
	"Only an attribute with a namespace can have a prefix in its name."

	anAttribute namespace ifNil: [
		^ (namespace isNil or: [ namespace == #any ]) and: [ anAttribute name == aString or: [ anAttribute name = aString ] ] ].
	^ (namespace == #any or: [ anAttribute namespace == namespace ]) and: [ anAttribute localName = aString ]
]

{ #category : 'private - matching' }
HTML5AttributeSelector >> matches: anElement in: aSearch [

	| wanted |
	wanted := anElement isHTML
		          ifTrue: [ lowercaseName ]
		          ifFalse: [ name ].
	anElement attributesDo: [ :each |
			((self isNamed: wanted attribute: each) and: [ operator isNil or: [ self matchesValue: each value of: anElement ] ]) ifTrue: [
				^ true ] ].
	^ false
]

{ #category : 'private - matching' }
HTML5AttributeSelector >> matchesValue: aString of: anElement [

	^ (self foldsCaseFor: anElement)
		  ifTrue: [ self compare: (HTML5Characters lowercase: aString) with: lowercaseValue ]
		  ifFalse: [ self compare: aString with: value ]
]

{ #category : 'initialization' }
HTML5AttributeSelector >> name: aString prefix: aPrefix namespace: aSymbol [

	name := aString.
	lowercaseName := HTML5NameTable default nameFor: (HTML5Characters lowercase: aString).
	prefix := aPrefix.
	namespace := aSymbol
]

{ #category : 'initialization' }
HTML5AttributeSelector >> operator: aSymbol [

	operator := aSymbol
]

{ #category : 'printing' }
HTML5AttributeSelector >> printOn: aStream [

	aStream nextPut: $[.
	prefix ifNotNil: [
			prefix = '*'
				ifTrue: [ aStream nextPut: $* ]
				ifFalse: [ self class printIdentifier: prefix on: aStream ].
			aStream nextPut: $| ].
	self class printIdentifier: name on: aStream.
	operator ifNotNil: [
			aStream nextPutAll: operator.
			self class printString: value on: aStream.
			flag ifNotNil: [
					aStream
						space;
						nextPutAll: flag ] ].
	aStream nextPut: $]
]

{ #category : 'initialization' }
HTML5AttributeSelector >> value: aString flag: anotherString [
	"The flag is 'i', 's' or nil."

	value := aString.
	lowercaseValue := HTML5Characters lowercase: aString.
	flag := anotherString
]

{ #category : 'private' }
HTML5AttributeSelector >> weight [

	^ self classWeight
]
