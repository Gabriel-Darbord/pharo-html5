"
I test the places of the cells of a table, and their headers.
"
Class {
	#name : 'HTML5TableGridTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Accessibility-Tests-Tree',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Tree'
}

{ #category : 'private' }
HTML5TableGridTest >> headersIn: aString [
	"Answer the texts of the headers of the cell with the attribute data-test."

	| page grid |
	page := HTML5Parser parse: aString.
	grid := HTML5TableGrid on: (page firstElementNamed: 'table').
	^ (grid headersOf: (grid cellOf: (page firstElementSelect: [ :each | each includesAttribute: 'data-test' ]))) collect: [ :each |
		  each element text trimBoth ]
]

{ #category : 'tests' }
HTML5TableGridTest >> testHeaders [
	"In the third page the first row has a data cell, even if it is empty. So its header is one only with a scope: this is what the standard says."

	#( '<table><tr><th>a<th>b<tr><td>1<td data-test>2</table>' #( 'b' ) '<table><tr><td><th scope=col>b<tr><th scope=row>r<td data-test>2</table>'
	   #( 'r' 'b' ) '<table><tr><td><th>b<tr><th>r<td data-test>2</table>' #(  ) '<table><tr><th scope=row>r<th scope=col>c<td data-test>1</table>'
	   #( 'r' ) '<table><tr><th>old<tr><td>1<tr><th>new<tr><td data-test>2</table>'
	   #( 'new' ) '<table><tr><th colspan=2>all<tr><th>a<th>b<tr><td>1<td data-test>2</table>'
	   #( 'b' 'all' ) '<table><tr><th id=x>a<th>b<tr><td>1<td data-test headers="x y">2</table>'
	   #( 'a' ) '<table><tr><th><th>b<tr><td data-test>1<td>2</table>' #(  ) '<table><tr><th scope=colgroup colspan=2>g<tr><td>1<td data-test>2</table>'
	   #( 'g' ) ) pairsDo: [ :page :expected | self assert: page -> (self headersIn: page) equals: page -> expected ]
]

{ #category : 'tests' }
HTML5TableGridTest >> testPlaces [

	| page grid |
	page := HTML5Parser parse: '<table><tr><td rowspan=2>a<td colspan=2>b<tr><td>c<td>d<td>e</table>'.
	grid := HTML5TableGrid on: (page firstElementNamed: 'table').
	self assert: grid width equals: 4.
	self assert: grid height equals: 2.
	self assert: (grid cells collect: [ :each | each element text -> (each x @ each y) ]) equals: {
			('a' -> (1 @ 1)).
			('b' -> (2 @ 1)).
			('c' -> (2 @ 2)).
			('d' -> (3 @ 2)).
			('e' -> (4 @ 2)) }.
	self assert: (grid cellAt: 1 @ 2) element text equals: 'a'.
	self assert: (grid cellAt: 5 @ 1) isNil
]

{ #category : 'tests' }
HTML5TableGridTest >> testSpansStayInTheTable [

	| page grid |
	page := HTML5Parser parse:
		        '<table><thead><tr><td rowspan=99>a<tbody><tr><td rowspan=0 colspan=0>b<tr><td>c<td colspan=99999>d</table>'.
	grid := HTML5TableGrid on: (page firstElementNamed: 'table').
	self assert: (grid cells collect: [ :each | each height ]) equals: #( 1 2 1 1 ).
	self assert: (grid cells collect: [ :each | each width ]) equals: #( 1 1 1 1000 )
]
