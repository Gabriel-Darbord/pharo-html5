Extension { #name : 'HTML5Document' }

{ #category : '*HTML5-Inspector' }
HTML5Document >> inspectorArticle: aBuilder [
	"The large parts of the page. Those of the article are green, and the others have the reason why they were left."

	<inspectorPresentationOrder: 4 title: 'Article'>
	| body |
	body := (HTML5ArticleReader new explain: self) body.
	^ aBuilder newTreeTable
		  addColumn: ((SpStringTableColumn title: 'Part' evaluated: [ :each | each element inspectorLabel ])
				   displayColor: [ :each | each inspectorColor ];
				   yourself);
		  addColumn: ((SpStringTableColumn title: 'State' evaluated: [ :each | each state ])
				   width: 60;
				   yourself);
		  addColumn: (SpStringTableColumn title: 'Reason' evaluated: [ :each | each reason ifNil: [ '' ] ]);
		  addColumn: (SpStringTableColumn title: 'Text' evaluated: [ :each | each start ]);
		  roots: (body ifNil: [ #(  ) ] ifNotNil: [ { body } ]);
		  children: [ :each | each parts ];
		  whenActivatedDo: [ :selection | selection selectedItem element inspect ];
		  expandAll;
		  yourself
]

{ #category : '*HTML5-Inspector' }
HTML5Document >> inspectorErrors: aBuilder [

	<inspectorPresentationOrder: 2 title: 'Parse errors'>
	^ HTML5ParseError inspectorTableOf: self parseErrors with: aBuilder
]
