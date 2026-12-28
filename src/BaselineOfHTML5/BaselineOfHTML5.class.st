"
I load the packages of HTML5. Only the group `EastAsian` needs another project, pharo-encoding, which Metacello then loads at one commit.

- `Core`: the parser, the tree and the writer;
- `EastAsian`: Core, and the decoders for Chinese, Japanese and Korean pages;
- `Selectors`: Core, and the search with CSS selectors;
- `Markdown`: Selectors, and the writers of plain text and Markdown;
- `Article`: Selectors, and the reader that gets the article out of a page;
- `Article-Markdown`: Article and Markdown, and the messages that write an article as Markdown;
- `Inspector`: Markdown and Article, and the panes of the inspector for a tree;
- `Accessibility`: Selectors, and the check of the accessibility of a page;
- `Accessibility-Inspector`: Accessibility, Inspector, and the pane with the faults of a page;
- `Generator`: the scripts that write some of the methods from the data of the standards;
- `Tests`: all of it, and the tests;
- `default`: Article-Markdown and Accessibility-Inspector.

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
			spec baseline: 'Encoding' with: [
					spec
						repository: 'github://Gabriel-Darbord/pharo-encoding:8cf13da696e6ee6ae82cac597e9775de33076dc3/src';
						loads: #( 'Core' ) ].
			spec
				package: 'HTML5' with: [ spec postLoadDoIt: #resetTables ];
				package: 'HTML5-EastAsian' with: [
						spec
							requires: #( 'HTML5' 'Encoding' );
							postLoadDoIt: #resetTables ];
				package: 'HTML5-Selectors' with: [
					spec
						requires: #( 'HTML5' );
						postLoadDoIt: #resetSelectorTables ];
				package: 'HTML5-Markdown' with: [
					spec
						requires: #( 'HTML5-Selectors' );
						postLoadDoIt: #resetMarkdownTables ];
				package: 'HTML5-Article' with: [
					spec
						requires: #( 'HTML5-Selectors' );
						postLoadDoIt: #resetArticleTables ];
				package: 'HTML5-Article-Markdown' with: [ spec requires: #( 'HTML5-Article' 'HTML5-Markdown' ) ];
				package: 'HTML5-Inspector' with: [ spec requires: #( 'HTML5-Selectors' 'HTML5-Markdown' 'HTML5-Article' ) ];
				package: 'HTML5-Accessibility' with: [
					spec
						requires: #( 'HTML5-Selectors' );
						postLoadDoIt: #resetAccessibilityTables ];
				package: 'HTML5-Accessibility-Inspector' with: [ spec requires: #( 'HTML5-Accessibility' 'HTML5-Inspector' ) ];
				package: 'HTML5-Generator' with: [ spec requires: #( 'HTML5' ) ];
				package: 'HTML5-Accessibility-Generator' with: [ spec requires: #( 'HTML5-Accessibility' ) ];
				package: 'HTML5-Benchmarks' with: [ spec requires: #( 'HTML5' ) ];
				package: 'HTML5-Tests' with: [ spec requires: #( 'HTML5-Inspector' 'HTML5-Article-Markdown' 'HTML5-Generator' 'HTML5-EastAsian' ) ];
				package: 'HTML5-Selectors-Tests' with: [ spec requires: #( 'HTML5-Tests' ) ];
				package: 'HTML5-Markdown-Tests' with: [ spec requires: #( 'HTML5-Tests' ) ];
				package: 'HTML5-Article-Tests' with: [ spec requires: #( 'HTML5-Tests' ) ];
				package: 'HTML5-Accessibility-Tests'
				with: [ spec requires: #( 'HTML5-Accessibility-Generator' 'HTML5-Accessibility-Inspector' 'HTML5-Tests' ) ].
			spec
				group: 'Core' with: #( 'HTML5' );
				group: 'EastAsian' with: #( 'Core' 'HTML5-EastAsian' );
				group: 'Selectors' with: #( 'Core' 'HTML5-Selectors' );
				group: 'Markdown' with: #( 'Selectors' 'HTML5-Markdown' );
				group: 'Article' with: #( 'Selectors' 'HTML5-Article' );
				group: 'Article-Markdown' with: #( 'Article' 'Markdown' 'HTML5-Article-Markdown' );
				group: 'Inspector' with: #( 'Markdown' 'Article' 'HTML5-Inspector' );
				group: 'Accessibility' with: #( 'Selectors' 'HTML5-Accessibility' );
				group: 'Accessibility-Inspector' with: #( 'Accessibility' 'Inspector' 'HTML5-Accessibility-Inspector' );
				group: 'Generator' with: #( 'HTML5-Generator' 'HTML5-Accessibility-Generator' );
				group: 'Benchmarks' with: #( 'HTML5-Benchmarks' );
				group: 'Tests'
				with: #( 'HTML5-Tests' 'HTML5-Selectors-Tests' 'HTML5-Markdown-Tests' 'HTML5-Article-Tests' 'HTML5-Accessibility-Tests' );
				group: 'default' with: #( 'Article-Markdown' 'Accessibility-Inspector' ) ]
]

{ #category : 'actions' }
BaselineOfHTML5 >> resetAccessibilityTables [
	"The same for the package HTML5-Accessibility."

	#( HTML5AriaRole HTML5AriaAttribute HTML5LanguageTag HTML5AccessibleHTMLElement HTML5Styles ) do: [ :each |
		self class environment at: each ifPresent: [ :class | class reset ] ]
]

{ #category : 'actions' }
BaselineOfHTML5 >> resetArticleTables [
	"The same for the package HTML5-Article."

	self class environment at: #HTML5ArticleKind ifPresent: [ :class | class reset ]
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
