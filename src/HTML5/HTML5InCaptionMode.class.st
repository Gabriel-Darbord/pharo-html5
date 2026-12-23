"
I hold the rules for 13.2.6.4.11 The ""in caption"" insertion mode. A token without a rule here follows those of the ""in body"" mode, which I inherit.
"
Class {
	#name : 'HTML5InCaptionMode',
	#superclass : 'HTML5InBodyMode',
	#category : 'HTML5-Insertion Modes',
	#package : 'HTML5',
	#tag : 'Insertion Modes'
}

{ #category : 'accessing' }
HTML5InCaptionMode class >> modeName [

	^ #inCaption
]

{ #category : 'private' }
HTML5InCaptionMode >> closeCaption [
	"Answer whether a caption was open."

	^ (self stack inTableScope: #caption) ifNil: [ false ] ifNotNil: [ :entry |
			  builder close: entry.
			  builder clearToMarker.
			  builder switchTo: #inTable.
			  true ]
]

{ #category : 'rules' }
HTML5InCaptionMode >> endCaption: aTag [

	<endTags: #( caption )>
	self closeCaption ifFalse: [ self ignoreEnd: aTag ]
]

{ #category : 'rules' }
HTML5InCaptionMode >> endIgnored: aTag [

	<endTags: #( body col colgroup html tbody td tfoot th thead tr )>
	self ignoreEnd: aTag
]

{ #category : 'rules' }
HTML5InCaptionMode >> endTable: aTag [

	<endTags: #( table )>
	self closeCaption
		ifTrue: [ builder mode endTag: aTag ]
		ifFalse: [ self ignoreEnd: aTag ]
]

{ #category : 'rules' }
HTML5InCaptionMode >> startTablePart: aTag [

	<startTags: #( caption col colgroup tbody td tfoot th thead tr )>
	self closeCaption
		ifTrue: [ builder mode startTag: aTag ]
		ifFalse: [ self ignoreStart: aTag ]
]
