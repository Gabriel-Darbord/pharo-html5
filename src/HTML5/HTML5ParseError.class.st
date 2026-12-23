"
I am a parse error of the HTML Standard: a fact about a page, not an exception. The parser goes on after me, as a browser does.

- `code` is a Symbol. The errors of the tokenizer have the codes of the standard, such as `#'eof-in-tag'`. The standard gives no code to the errors of the tree construction: HTML5TreeBuilder has names of its own for them.
- `line` and `column` start at 1. They count characters after the line ends are one character each, so a CR LF pair counts for one. A line starts after a line end.

```smalltalk
(HTML5Parser parse: '<!DOCTYPE html><p id=a id=b>') parseErrors first printString. ""'duplicate-attribute (1:27)'""
```
"
Class {
	#name : 'HTML5ParseError',
	#superclass : 'Object',
	#instVars : [
		'code',
		'line',
		'column'
	],
	#category : 'HTML5-Parsing',
	#package : 'HTML5',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
HTML5ParseError >> code [

	^ code
]

{ #category : 'initialization' }
HTML5ParseError >> code: aSymbol line: aLine column: aColumn [

	code := aSymbol.
	line := aLine.
	column := aColumn
]

{ #category : 'accessing' }
HTML5ParseError >> column [

	^ column
]

{ #category : 'accessing' }
HTML5ParseError >> line [

	^ line
]

{ #category : 'printing' }
HTML5ParseError >> printOn: aStream [

	aStream
		nextPutAll: code;
		nextPutAll: ' (';
		print: line;
		nextPut: $:;
		print: column;
		nextPut: $)
]
