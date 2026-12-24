"
I am a `template` element of HTML. What a page has inside me is not among my children: it is in a fragment of its own, my content, as a browser has it.

```smalltalk
| template |
template := (HTML5Parser parse: '<template><tr><td>1</template>') firstElementNamed: 'template'.
template children size. ""0""
template content firstChild name. ""#tr""
```
"
Class {
	#name : 'HTML5TemplateElement',
	#superclass : 'HTML5Element',
	#instVars : [
		'content'
	],
	#category : 'HTML5-Nodes',
	#package : 'HTML5',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
HTML5TemplateElement >> content [
	"Answer the fragment with what the page has between my tags."

	^ content ifNil: [ content := HTML5DocumentFragment new ]
]

{ #category : 'accessing' }
HTML5TemplateElement >> contentNode [

	^ self content
]

{ #category : 'private - copying' }
HTML5TemplateElement >> copyPartsTo: aNode waiting: anOrderedCollection [

	super copyPartsTo: aNode waiting: anOrderedCollection.
	content ifNotNil: [ anOrderedCollection addLast: content -> aNode content ]
]

{ #category : 'enumerating' }
HTML5TemplateElement >> innerTreesDo: aBlock [

	super innerTreesDo: aBlock.
	content ifNotNil: aBlock
]

{ #category : 'testing' }
HTML5TemplateElement >> isTemplate [

	^ true
]

{ #category : 'copying' }
HTML5TemplateElement >> postCopy [

	super postCopy.
	content := nil
]
