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
HTML5SelectedContentTest >> assertPatch: aString gives: anotherString [

	self assert: (HTML5Parser parse: aString) body innerHTML equals: anotherString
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
	"The option goes before the table, so the selected one in the table is still the last. It can be in another element that goes there."

	self
		assert: '<select><selectedcontent></selectedcontent><table><tr><td><option selected>1</option></td></tr><option selected>2'
		shows: #( '1' ).
	self
		assert:
		'<select><selectedcontent></selectedcontent><table><tr><td><option selected>1</option></td></tr><optgroup><option selected>2'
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
HTML5SelectedContentTest >> testPatchBeforeTheSelectedOption [
	"The last option with the attribute is selected. The order is that of the page after the patch."

	self
		assert:
		'<select><selectedcontent></selectedcontent><?marker name="x"?><option selected>1</option><?marker name="y"?></select><template for=x><option selected>2</option></template>'
		shows: #( '1' ).
	self
		assert:
		'<select><selectedcontent></selectedcontent><?marker name="x"?><option selected>1</option><?marker name="y"?></select><template for=y><option selected>2</option><option selected>3</option></template>'
		shows: #( '3' ).
	self
		assert:
		'<select><selectedcontent></selectedcontent><?marker name="x"?><option>1</option></select><template for=x><option>2</option></template>'
		shows: #( '1' )
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testPatchInAnOptgroup [
	"An option in two of them does not belong to the select."

	self
		assert:
		'<select><selectedcontent></selectedcontent><optgroup><?marker name="x"?></optgroup></select><template for=x><option>1</option></template>'
		shows: #( '1' ).
	self
		assert:
		'<select><selectedcontent></selectedcontent><optgroup><?marker name="x"?></optgroup></select><template for=x><optgroup><option>1</option></optgroup></template>'
		shows: #( '' ).
	self
		assert:
		'<select><selectedcontent></selectedcontent><optgroup disabled><?marker name="x"?></optgroup></select><template for=x><option>1</option></template>'
		shows: #( '' )
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testPatchInTheContentOfATemplate [

	| template |
	template := (HTML5Parser parse:
		             '<template><select><selectedcontent></selectedcontent><?marker name="x"?></select><template for=x><option>1</option></template></template>')
		            firstElementNamed: 'template'.
	self assertPage: template content shows: #( '1' )
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testPatchInTheElement [
	"An option in a selectedcontent leaves the page with the next copy. The parser then goes on in the element, or in the nodes that the copy took out."

	self
		assertPatch:
		'<select><selectedcontent><?marker name="x"?></selectedcontent><?marker name="y"?></select><template for=y><option selected>1</option></template><template for=x>2</template>'
		gives: '<select><selectedcontent>1</selectedcontent><option selected="">1</option></select><template for="x">2</template>'.
	self
		assertPatch:
		'<select><selectedcontent>0</selectedcontent><option>1<?marker name="x"?></option></select><template for=x><option selected>2</option><template for=x>3</template>4</template>'
		gives: '<select><selectedcontent>134</selectedcontent><option>1<?marker name="x"?></option></select>'.
	self
		assertPatch:
		'<select><selectedcontent></selectedcontent><option>1<?marker name="x"?></option></select><template for=x><option selected>2</option>3</template>'
		gives: '<select><selectedcontent>1<?marker name="x"?>3</selectedcontent><option>1<?marker name="x"?></option></select>'
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testPatchOfTheOptions [
	"The options of a select can come from a template, after the select."

	self
		assert:
		'<select><button><selectedcontent></selectedcontent></button><?start name="x"?><option>Loading</option><?end?></select><template for=x><option>A</option><option selected>B</option></template>'
		shows: #( 'B' ).
	self
		assert:
		'<select><button><selectedcontent></selectedcontent></button><?marker name="x"?></select><template for=x><option>A</option></template>'
		shows: #( 'A' )
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testPatchOfTheTextOfAnOption [
	"The copy is made at the end of the option. It has the mark too and comes first in the page, so the patch goes there."

	self
		assertPatch:
		'<select><selectedcontent></selectedcontent><option>1<?marker name="x"?></option></select><template for=x>2</template>'
		gives: '<select><selectedcontent>12</selectedcontent><option>1<?marker name="x"?></option></select>'.
	self
		assertPatch:
		'<select><option>1<?marker name="x"?></option><selectedcontent></selectedcontent></select><template for=x>2</template>'
		gives: '<select><option>12</option><selectedcontent>1<?marker name="x"?></selectedcontent></select>'.
	self
		assertPatch:
		'<select><selectedcontent></selectedcontent><option>1<?marker name="x"?><template for=x>2</template></option></select>'
		gives: '<select><selectedcontent>12</selectedcontent><option>12</option></select>'
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testPatchThatBringsTheElement [

	self
		assert:
		'<select><button><?marker name="x"?></button><option>1</option></select><template for=x><selectedcontent></selectedcontent></template>'
		shows: #( '1' ).
	self
		assert:
		'<select><button><?marker name="x"?></button><?marker name="y"?><option>1</option></select><template for=y><option>2</option></template><template for=x><selectedcontent></selectedcontent></template>'
		shows: #( '1' ).
	self
		assert:
		'<select><?marker name="x"?></select><template for=x><select><selectedcontent>0</selectedcontent><option>1</option></select></template>'
		shows: #( '0' ).
	self
		assert:
		'<select multiple><?marker name="x"?><option selected>1</option></select><template for=x><selectedcontent>0</selectedcontent></template>'
		shows: #( '0' )
]

{ #category : 'tests' }
HTML5SelectedContentTest >> testPatchThatTakesTheSelectedOption [
	"The first option that is not disabled is then selected. The attribute counts only when an option comes."

	self
		assert:
		'<select><selectedcontent></selectedcontent><option disabled>1</option><option>2</option><option selected>3</option><?start name="x"?><option selected>4</option><?end?></select><template for=x></template>'
		shows: #( '2' ).
	self
		assert:
		'<select><selectedcontent></selectedcontent><option>1</option><?start name="x"?><option selected>2</option><?end?></select><template for=x><option>3</option></template>'
		shows: #( '1' ).
	self
		assert:
		'<select><selectedcontent></selectedcontent><?start name="x"?><option>1</option><?end?></select><template for=x></template>'
		shows: #( '' )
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
