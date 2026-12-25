"
I load the packages of HTML5. None of them needs another project.

- `Core`: the parser, the tree and the writer;
- `Selectors`: Core, and the search with CSS selectors;
- `Markdown`: Selectors, and the writers of plain text and Markdown;
- `Inspector`: Markdown, and the panes of the inspector for a tree;
- `Generator`: Core, and the scripts that write some of its methods from the data of the standard;
- `Tests`: all of it, and the tests;
- `default`: Inspector.

```smalltalk
Metacello new
	baseline: 'HTML5';
	repository: 'github://Gabriel-Darbord/pharo-html5:main/src';
	load
```
"
Class {
	#name : 'BaselineOfHTML5',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfHTML5',
	#package : 'BaselineOfHTML5'
}

{ #category : 'baselines' }
BaselineOfHTML5 >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec
				package: 'HTML5' with: [ spec postLoadDoIt: #resetTables ];
				package: 'HTML5-Selectors' with: [
						spec
							requires: #( 'HTML5' );
							postLoadDoIt: #resetSelectorTables ];
				package: 'HTML5-Markdown' with: [
					spec
						requires: #( 'HTML5-Selectors' );
						postLoadDoIt: #resetMarkdownTables ];
				package: 'HTML5-Inspector' with: [ spec requires: #( 'HTML5-Selectors' 'HTML5-Markdown' ) ];
				package: 'HTML5-Generator' with: [ spec requires: #( 'HTML5' ) ];
				package: 'HTML5-Benchmarks' with: [ spec requires: #( 'HTML5' ) ];
				package: 'HTML5-Tests' with: [ spec requires: #( 'HTML5-Inspector' 'HTML5-Generator' ) ];
				package: 'HTML5-Selectors-Tests' with: [ spec requires: #( 'HTML5-Tests' ) ];
				package: 'HTML5-Markdown-Tests' with: [ spec requires: #( 'HTML5-Tests' ) ].
			spec
				group: 'Core' with: #( 'HTML5' );
				group: 'Selectors' with: #( 'Core' 'HTML5-Selectors' );
				group: 'Markdown' with: #( 'Selectors' 'HTML5-Markdown' );
				group: 'Inspector' with: #( 'Selectors' 'Markdown' 'HTML5-Inspector' );
				group: 'Generator' with: #( 'HTML5-Generator' );
				group: 'Benchmarks' with: #( 'HTML5-Benchmarks' );
				group: 'Tests' with: #( 'HTML5-Tests' 'HTML5-Selectors-Tests' 'HTML5-Markdown-Tests' );
				group: 'default' with: #( 'Inspector' ) ]
]

{ #category : 'actions' }
BaselineOfHTML5 >> resetMarkdownTables [
	"The same for the package HTML5-Markdown."

	#( HTML5Display HTML5MarkupStart HTML5OutlineBuilder ) do: [ :each |
		self class environment at: each ifPresent: [ :class | class reset ] ]
]

{ #category : 'actions' }
BaselineOfHTML5 >> resetSelectorTables [
	"The same for the package HTML5-Selectors."

	#( HTML5SelectorParser HTML5AttributeSelector HTML5ElementState ) do: [ :each |
		self class environment at: each ifPresent: [ :class | class reset ] ]
]

{ #category : 'actions' }
BaselineOfHTML5 >> resetTables [
	"An image that has used an older version keeps the tables made from its names, its rules and its data. Metacello sends this after it loads the package HTML5."

	#( HTML5NameTable HTML5NamedReferences HTML5ElementKind HTML5ForeignNames HTML5InsertionMode HTML5Encoding ) do: [ :each |
		self class environment at: each ifPresent: [ :class | class reset ] ]
]
