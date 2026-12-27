Extension { #name : 'HTML5Node' }

{ #category : '*HTML5-Inspector' }
HTML5Node >> inspectorChildren [
	"Answer the roots of the inner trees, and then my children."

	| inner |
	inner := OrderedCollection new.
	self innerTreesDo: [ :each | inner add: each ].
	^ inner asArray , self children
]

{ #category : '*HTML5-Inspector' }
HTML5Node >> inspectorHTML: aBuilder [

	<inspectorPresentationOrder: 1 title: 'HTML'>
	^ aBuilder newText
		  text: self html;
		  beNotEditable;
		  yourself
]

{ #category : '*HTML5-Inspector' }
HTML5Node >> inspectorLabel [

	^ self printString contractTo: 200
]

{ #category : '*HTML5-Inspector' }
HTML5Node >> inspectorMarkdown: aBuilder [

	<inspectorPresentationOrder: 5 title: 'Markdown'>
	^ aBuilder newText
		  text: self markdown;
		  beNotEditable;
		  yourself
]

{ #category : '*HTML5-Inspector' }
HTML5Node >> inspectorText: aBuilder [

	<inspectorPresentationOrder: 4 title: 'Text'>
	^ aBuilder newText
		  text: self readableText;
		  beNotEditable;
		  yourself
]

{ #category : '*HTML5-Inspector' }
HTML5Node >> inspectorTree: aBuilder [
	"My tree, with the content of templates and the shadow roots in their places. A double click opens a node."

	<inspectorPresentationOrder: 0 title: 'Tree'>
	^ aBuilder newTree
		  roots: { self };
		  display: [ :each | each inspectorLabel ];
		  children: [ :each | each inspectorChildren ];
		  whenActivatedDo: [ :selection | selection selectedItem inspect ];
		  expandRoots;
		  yourself
]
