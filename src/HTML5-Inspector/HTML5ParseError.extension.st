Extension { #name : 'HTML5ParseError' }

{ #category : '*HTML5-Inspector' }
HTML5ParseError class >> inspectorTableOf: aCollection with: aBuilder [

	^ aBuilder newTable
		  addColumn: (SpStringTableColumn title: 'Line' evaluated: [ :each | each line printString ]) beNotExpandable;
		  addColumn: (SpStringTableColumn title: 'Column' evaluated: [ :each | each column printString ]) beNotExpandable;
		  addColumn: (SpStringTableColumn title: 'Error' evaluated: [ :each | each code ]);
		  items: aCollection;
		  yourself
]
