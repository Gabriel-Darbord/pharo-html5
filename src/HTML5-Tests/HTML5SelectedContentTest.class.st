"
I test the copies that the parser puts in selectedcontent elements, for the cases that the tree construction tests do not have.
"
Class {
	#name : 'HTML5SelectedContentTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Tests-Parsing',
	#package : 'HTML5-Tests',
	#tag : 'Parsing'
}

{ #category : 'tests' }
HTML5SelectedContentTest >> assert: aString shows: anArray [
	"The page has these texts in its selectedcontent elements."

	self assertPage: (HTML5Parser parse: aString) shows: anArray
]

{ #category : 'tests' }
HTML5SelectedContentTest >> assertPage: aNode shows: anArray [

	self assert: ((aNode elementsNamed: 'selectedcontent') collect: [ :each | each text ] as: Array) equals: anArray
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testCopiesLeaveOutWhatLoads [

	| content |
	content := (HTML5Parser parse:
		            '<select><selectedcontent></selectedcontent><option><i id=a>1</i><script>s()</script><svg><script></script></svg><iframe></iframe><img src=x>')
		           firstElementNamed: 'selectedcontent'.
	self assert: (HTML5TreeDump of: content) equals: '| <i>
|   id="a"
|   "1"
| <svg svg>
| <img>
|   src="x"' withUnixLineEndings
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testDisplaySize [
	"Only a select that shows one option selects the first by itself."

	self assert: '<select size=2><selectedcontent></selectedcontent><option>1' shows: #( '' ).
	self assert: '<select size=2><selectedcontent></selectedcontent><option selected>1' shows: #( '1' ).
	self assert: '<select size=" +1x"><selectedcontent></selectedcontent><option>1' shows: #( '1' ).
	self assert: '<select size=x><selectedcontent></selectedcontent><option>1' shows: #( '1' ).
	self assert: '<select multiple><selectedcontent></selectedcontent><option selected>1' shows: #( '' )
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testFirstEnabledOption [

	self
		assert:
		'<select><selectedcontent></selectedcontent><option disabled>1<optgroup disabled><option>2</optgroup><optgroup><option>3<option>4'
		shows: #( '3' )
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testFosterParentedOption [
	"The option goes before the table, so the selected one in the table is still the last."

	self
		assert: '<select><selectedcontent></selectedcontent><table><tr><td><option selected>1</option></td></tr><option selected>2'
		shows: #( '1' )
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testLastSelectedOption [

	self
		assert: '<select><selectedcontent></selectedcontent><option>1<option selected>2<option selected disabled>3<option>4'
		shows: #( '3' )
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testNestedSelects [

	self
		assert:
		'<select><selectedcontent></selectedcontent><option>1</option><object><select><selectedcontent></selectedcontent><option>2</select></object>'
		shows: #( '1' '' )
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testOptionInAnElementThatWasTakenOut [
	"The first option takes the open elements out of the select. What the parser puts in them later is not in the page."

	self assert: '<select><selectedcontent><object><option><option>' shows: #( '' ).
	self assert: '<select><button><selectedcontent><object><option>One<option>Two</select>' shows: #( '' ).
	self assert: '<select><selectedcontent><selectedcontent><option selected>U<option>' shows: #( '' ).
	self
		assert: '<select><selectedcontent><object><option>1</option><option selected>2</option></object></selectedcontent><option>3'
		shows: #( '3' )
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testOptionInTheElement [
	"The option is taken out by its own selection, and what the page has in it goes with it."

	self assert: '<select><selectedcontent><option>1</option>2' shows: #( '2' ).
	self assert: '<select><option>0</option><selectedcontent><option selected>1</option>2' shows: #( '02' )
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testOptionsBeforeTheElement [

	self
		assert: '<select><option>1</option><option selected>2</option><button><selectedcontent></selectedcontent></button><option>3'
		shows: #( '2' ).
	self assert: '<select><option>1</option><button><selectedcontent></selectedcontent></button><option selected>2' shows: #( '2' )
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testTemplate [
	"In a template only an option brings the elements up to date."

	| template |
	template := (HTML5Parser parse: '<template><select><option>1</option><button><selectedcontent>') firstElementNamed: 'template'.
	self assertPage: template content shows: #( '' ).
	template := (HTML5Parser parse: '<template><select><button><selectedcontent></button><option>1</option>') firstElementNamed:
		            'template'.
	self assertPage: template content shows: #( '1' ).
	self assert: '<select><template><selectedcontent></selectedcontent></template><option>1' shows: #(  )
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testTheOptionKeepsItsText [

	self
		assert: (HTML5Parser parse: '<select><option>1</option><button><selectedcontent>old</selectedcontent></button>') text
		equals: '11old'
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testWhatThePageHasInTheElement [
	"An option that comes later replaces it. One that was there before is put in front of it, as the element gets its copy when it is inserted."

	self assert: '<select><selectedcontent>old</selectedcontent><option>1' shows: #( '1' ).
	self assert: '<select><option>1</option><button><selectedcontent>old</selectedcontent></button>' shows: #( '1old' ).
	self
		assert: '<select><option>1</option><selectedcontent>old</selectedcontent><selectedcontent>new</selectedcontent>'
		shows: #( '1' '1new' )
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testWhereAnElementStaysEmpty [
	"In the second page the copy of the option has a copy of the first element."

	self assert: '<selectedcontent></selectedcontent><select><option>1' shows: #( '' ).
	self assert: '<select><option>1<selectedcontent></selectedcontent></option><button><selectedcontent>' shows: #( '' '1' '' ).
	self assert: '<select><datalist><option>1</option></datalist><button><selectedcontent>' shows: #( '' )
]
