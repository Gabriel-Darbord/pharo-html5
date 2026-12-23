"
I hold the rules of one insertion mode of the HTML Standard (13.2.6.4): what the parser does with each token while it is in that mode. Each of my subclasses is a mode, and its comment names the part of the standard.

A rule for start tags is a method with the names of the tags in a pragma, and a rule for end tags likewise:

```smalltalk
startBody: aTag

	<startTags: #( body )>
	builder insert: aTag.
	builder framesetNotOk.
	builder switchTo: #inBody
```

The other tokens each have a message, which a subclass overrides: `whitespaceIn:from:to:`, `textIn:from:to:`, `nullCharacter`, `comment:`, `processingInstruction:data:`, `doctype:`, `anyOtherStartTag:`, `anyOtherEndTag:` and `endOfFile`. What most of the modes do is written here.

In many modes one paragraph of the standard, `Anything else`, is for all tokens that have no rule: it changes the mode and processes the token again. That is `anythingElse:`, whose argument is the block that processes the token.
"
Class {
	#name : 'HTML5InsertionMode',
	#superclass : 'Object',
	#instVars : [
		'builder',
		'startTagRules',
		'endTagRules'
	],
	#pools : [
		'HTML5Characters'
	],
	#classInstVars : [
		'startTagRules',
		'endTagRules',
		'modeClasses'
	],
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5InsertionMode class >> endTagRules [

	^ endTagRules ifNil: [ endTagRules := self rulesWithPragma: #endTags: ]
]

{ #category : 'accessing' }
HTML5InsertionMode class >> modeClasses [

	^ modeClasses ifNil: [
			  modeClasses := IdentityDictionary new.
			  self allSubclassesDo: [ :each | each modeName ifNotNil: [ :name | modeClasses at: name put: each ] ].
			  modeClasses ]
]

{ #category : 'accessing' }
HTML5InsertionMode class >> modeName [
	"Answer the name of the mode, as a rule writes it to switch there, or nil when I am not one mode."

	^ nil
]

{ #category : 'class initialization' }
HTML5InsertionMode class >> reset [
	"After a change of the rules."

	self withAllSubclassesDo: [ :each | each resetRules ]
]

{ #category : 'class initialization' }
HTML5InsertionMode class >> resetRules [

	startTagRules := endTagRules := modeClasses := nil
]

{ #category : 'private' }
HTML5InsertionMode class >> rulesWithPragma: aSelector [
	"The rules of a subclass come before those of its superclass."

	| rules |
	rules := self == HTML5InsertionMode
		         ifTrue: [ IdentityDictionary new ]
		         ifFalse: [ (self superclass rulesWithPragma: aSelector) copy ].
	self methods do: [ :method |
			method pragmas
				select: [ :pragma | pragma selector == aSelector ]
				thenDo: [ :pragma |
				pragma arguments first do: [ :name | rules at: (HTML5NameTable default nameFor: name) put: method selector ] ] ].
	^ rules
]

{ #category : 'accessing' }
HTML5InsertionMode class >> startTagRules [
	"Answer the selector of the rule for each name of a start tag that has one."

	^ startTagRules ifNil: [ startTagRules := self rulesWithPragma: #startTags: ]
]

{ #category : 'tokens' }
HTML5InsertionMode >> anyOtherEndTag: aTag [

	self anythingElse: [ builder mode endTag: aTag ]
]

{ #category : 'tokens' }
HTML5InsertionMode >> anyOtherStartTag: aTag [

	self anythingElse: [ builder mode startTag: aTag ]
]

{ #category : 'tokens' }
HTML5InsertionMode >> anythingElse: aBlock [

	self subclassResponsibility
]

{ #category : 'initialization' }
HTML5InsertionMode >> builder: aTreeBuilder [

	builder := aTreeBuilder.
	startTagRules := self class startTagRules.
	endTagRules := self class endTagRules
]

{ #category : 'tokens' }
HTML5InsertionMode >> charactersIn: aString from: start to: stop [
	"Split the run in whitespace and other characters."

	| index end |
	index := start.
	[ index <= stop ] whileTrue: [
			end := self endOfWhitespaceIn: aString from: index to: stop.
			end >= index ifTrue: [ self whitespaceIn: aString from: index to: end ].
			index := end + 1.
			index <= stop ifTrue: [ index := self textIn: aString from: index to: stop ] ]
]

{ #category : 'tokens' }
HTML5InsertionMode >> comment: aString [

	builder insertComment: aString
]

{ #category : 'accessing' }
HTML5InsertionMode >> current [
	"Answer the entry of the current node."

	^ builder stack last
]

{ #category : 'tokens' }
HTML5InsertionMode >> doctype: aToken [

	builder error: #'unexpected-doctype'
]

{ #category : 'tokens' }
HTML5InsertionMode >> endOfFile [

	self anythingElse: [ builder mode endOfFile ]
]

{ #category : 'private' }
HTML5InsertionMode >> endOfTextIn: aString from: start to: stop [
	"Answer the index of the last character before the next whitespace."

	start to: stop do: [ :index | (self isWhitespace: (aString at: index)) ifTrue: [ ^ index - 1 ] ].
	^ stop
]

{ #category : 'private' }
HTML5InsertionMode >> endOfWhitespaceIn: aString from: start to: stop [
	"Answer the index of the last character of the whitespace at the start, or the one before the start."

	start to: stop do: [ :index | (self isWhitespace: (aString at: index)) ifFalse: [ ^ index - 1 ] ].
	^ stop
]

{ #category : 'tokens' }
HTML5InsertionMode >> endTag: aTag [

	| rule |
	rule := endTagRules at: aTag name ifAbsent: [ ^ self anyOtherEndTag: aTag ].
	self perform: rule with: aTag
]

{ #category : 'rules' }
HTML5InsertionMode >> ignoreEnd: aTag [

	builder error: #'unexpected-end-tag'
]

{ #category : 'rules' }
HTML5InsertionMode >> ignoreStart: aTag [

	builder error: #'unexpected-start-tag'
]

{ #category : 'private' }
HTML5InsertionMode >> isWhitespace: aCharacter [

	^ aCharacter == Space or: [
		  aCharacter == LineFeed or: [ aCharacter == Tab or: [ aCharacter == FormFeed or: [ aCharacter == CarriageReturn ] ] ] ]
]

{ #category : 'tokens' }
HTML5InsertionMode >> nullCharacter [

	self anythingElse: [ builder mode nullCharacter ]
]

{ #category : 'tokens' }
HTML5InsertionMode >> processingInstruction: aTarget data: aString [

	builder insertProcessingInstruction: aTarget data: aString
]

{ #category : 'accessing' }
HTML5InsertionMode >> stack [

	^ builder stack
]

{ #category : 'rules' }
HTML5InsertionMode >> startHtml: aTag [

	<startTags: #( html )>
	(builder modeNamed: #inBody) startTag: aTag
]

{ #category : 'tokens' }
HTML5InsertionMode >> startTag: aTag [

	| rule |
	rule := startTagRules at: aTag name ifAbsent: [ ^ self anyOtherStartTag: aTag ].
	self perform: rule with: aTag
]

{ #category : 'tokens' }
HTML5InsertionMode >> textIn: aString from: start to: stop [
	"The first character is not whitespace. Answer the index of the first character that is not processed."

	self anythingElse: [ builder mode charactersIn: aString from: start to: stop ].
	^ stop + 1
]

{ #category : 'tokens' }
HTML5InsertionMode >> whitespaceIn: aString from: start to: stop [

	builder insertCharactersIn: aString from: start to: stop
]
