"
I am the place where a span ends in a run. I know the place where it starts.
"
Class {
	#name : 'HTML5SpanEnd',
	#superclass : 'HTML5InlineToken',
	#instVars : [
		'start'
	],
	#category : 'HTML5-Markdown-Inlines',
	#package : 'HTML5-Markdown',
	#tag : 'Inlines'
}

{ #category : 'testing' }
HTML5SpanEnd >> isDropped [

	^ start isDropped
]

{ #category : 'testing' }
HTML5SpanEnd >> isSpanEnd [

	^ true
]

{ #category : 'accessing' }
HTML5SpanEnd >> mark [

	^ start mark
]

{ #category : 'writing' }
HTML5SpanEnd >> spellWith: aSpeller [

	aSpeller spellEnd: start
]

{ #category : 'accessing' }
HTML5SpanEnd >> start [

	^ start
]

{ #category : 'accessing' }
HTML5SpanEnd >> start: aSpanStart [

	start := aSpanStart
]
