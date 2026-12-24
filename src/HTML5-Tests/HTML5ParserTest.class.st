"
I test what the tree construction tests do not see: the parse errors, the settings, and what comes from the context of a fragment.
"
Class {
	#name : 'HTML5ParserTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Tests-Parsing',
	#package : 'HTML5-Tests',
	#tag : 'Parsing'
}

{ #category : 'tests' }
HTML5ParserTest >> assert: aString hasErrors: anArray [
	"Each error as its code and its place."

	self assert: ((HTML5Parser parse: aString) parseErrors collect: [ :each | each printString ] as: Array) equals: anArray
]

{ #category : 'tests' }
HTML5ParserTest >> testBrokenTags [

	self assert: (HTML5Parser parse: '<b>1<p>2</b>3</p>') body innerHTML equals: '<b>1</b><p><b>2</b>3</p>'.
	self
		assert: (HTML5Parser parse: '<table><b>x</b><tr><td>y</table>') body innerHTML
		equals: '<b>x</b><table><tbody><tr><td>y</td></tr></tbody></table>'.
	self assert: (HTML5Parser parse: '&notit; &#x80;') body text equals: '¬it; €'
]

{ #category : 'tests' }
HTML5ParserTest >> testDocumentParts [

	| document |
	document := HTML5Parser parse: '<!--a--><!DOCTYPE html PUBLIC "p" "s"><html lang=en><title> A
 b </title><frameset>' withUnixLineEndings.
	self assert: document doctype name equals: 'html'.
	self assert: document doctype publicIdentifier equals: 'p'.
	self assert: document doctype systemIdentifier equals: 's'.
	self assert: (document rootElement attributeAt: 'lang') equals: 'en'.
	self assert: document title equals: 'A b'.
	self assert: document body name equals: 'frameset'.
	self assert: document head parent identicalTo: document rootElement.
	self assert: document encoding isNil.
	self assert: (HTML5Parser parse: '') title equals: ''.
	self assert: (HTML5Parser parse: '') doctype isNil
]

{ #category : 'tests' }
HTML5ParserTest >> testErrorsHavePlaces [

	self assert: '<p>a' hasErrors: #( 'missing-doctype (1:1)' ).
	self
		assert: '<!DOCTYPE html>
<p id=a id=b>
</div>&#x80;<div>' withUnixLineEndings
		hasErrors: #( 'duplicate-attribute (2:11)' 'unexpected-end-tag (3:1)' 'control-character-reference (3:13)'
			   'unclosed-element-at-end-of-file (3:18)' )
]

{ #category : 'tests' }
HTML5ParserTest >> testErrorsOfTheTree [

	{
		('a<!DOCTYPE html>' -> 'unexpected-doctype').
		('<!DOCTYPE html SYSTEM "x">' -> 'non-conforming-doctype').
		('' -> 'missing-doctype').
		('<!DOCTYPE html><body><head>' -> 'unexpected-start-tag').
		('<!DOCTYPE html></b>' -> 'unexpected-end-tag').
		('<!DOCTYPE html><div><b></div>' -> 'end-tag-with-unclosed-elements').
		('<!DOCTYPE html><div>' -> 'unclosed-element-at-end-of-file').
		('<!DOCTYPE html><table>a</table>' -> 'unexpected-token-in-table').
		('<!DOCTYPE html></body>a' -> 'unexpected-token-after-body').
		('<!DOCTYPE html><frameset>a</frameset>' -> 'unexpected-token-in-frameset').
		('<!DOCTYPE html><frameset></frameset>a' -> 'unexpected-token-after-frameset').
		('<!DOCTYPE html><div/></div>' -> 'non-void-html-element-start-tag-with-trailing-solidus').
		
		('<!DOCTYPE html><select><option><b>1<hr></select>' -> 'unclosed-option') } do: [ :each |
			| codes |
			codes := (HTML5Parser parse: each key) parseErrors collect: [ :error | error code ].
			self assertCollection: codes includesAny: { each value asSymbol } ]
]

{ #category : 'tests' }
HTML5ParserTest >> testFragmentContext [

	self assert: (HTML5Parser parseFragment: '<td>1' in: 'TR') html equals: '<td>1</td>'.
	self assert: (HTML5Parser parseFragment: '<td>1' in: 'div') html equals: '1'.
	self assert: (HTML5Parser parseFragment: '<td>1') html equals: '<td>1</td>'.
	self assert: (HTML5Parser parseFragment: '<b>&lt;' in: 'title') html equals: '&lt;b&gt;&lt;'.
	self assert: (HTML5Parser parseFragment: '<b>&lt;' in: 'script') firstChild data equals: '<b>&lt;'.
	self
		assert: (HTML5Parser parseFragment: '<head><title>a</title><body><p>b' in: 'html') html
		equals: '<head><title>a</title></head><body><p>b</p></body>'
]

{ #category : 'tests' }
HTML5ParserTest >> testFragmentErrors [

	self
		assert: ((HTML5Parser parseFragment: '<p></b>' in: 'div') parseErrors collect: [ :each | each printString ] as: Array)
		equals: #( 'unexpected-end-tag (1:4)' ).
	self assert: (HTML5Parser parseFragment: 'a' in: 'colgroup') parseErrors first code equals: #'unexpected-token-in-column-group'
]

{ #category : 'tests' }
HTML5ParserTest >> testFragmentInAnElement [
	"The element gives its namespace, the form around it and the quirks mode of its document."

	| document |
	document := HTML5Parser parse: '<form><svg><g></g></svg><p></p></form>'.
	self
		assert: (HTML5Parser parseFragment: '<circle/><p>' in: (document firstElementNamed: 'g')) html
		equals: '<circle></circle><p></p>'.
	self assert: (HTML5Parser parseFragment: '<circle/>' in: (document firstElementNamed: 'g')) firstChild isSVG.
	self assert: (HTML5Parser parseFragment: '<form>1' in: (document firstElementNamed: 'p')) html equals: '1'.
	self assert: (HTML5Parser parseFragment: '<p><table>' in: document body) html equals: '<p><table></table></p>'.
	self
		assert: (HTML5Parser parseFragment: '<p><table>' in: (HTML5Parser parse: '<!DOCTYPE html>') body) html
		equals: '<p></p><table></table>'.
	self assert: document html equals: '<html><head></head><body><form><svg><g></g></svg><p></p></form></body></html>'
]

{ #category : 'tests' }
HTML5ParserTest >> testNoErrors [

	self
		assert: '<!DOCTYPE html><html><head><title>a</title></head><body><p>b<p>c<br><svg><path/></svg></body></html>'
		hasErrors: #(  )
]

{ #category : 'tests' }
HTML5ParserTest >> testNoStringIsAnError [
	"All characters, one by one, and in places that matter."

	| characters |
	characters := (0 to: 255) , #( 16rD800 16rDFFF 16rFDD0 16rFEFF 16rFFFE 16rFFFF 16r10FFFF ) collect: [ :each | each asCharacter ].
	#( '{1}' '<{1}' '</{1}' '<!{1}' '<?{1}' '<a {1}' '<a b={1}' '<a b="{1}' '&{1}' '&#{1}' '<!--{1}' '<!DOCTYPE {1}' '<svg><![CDATA[{1}'
	   '<script>{1}' '<table>{1}' ) do: [ :each |
			characters do: [ :character |
				self assert: (HTML5Parser parse: (each copyReplaceAll: '{1}' with: character asString)) rootElement isNotNil ] ]
]

{ #category : 'tests' }
HTML5ParserTest >> testNoscript [

	| source parser |
	source := '<head><noscript><link></noscript><body><noscript><b>x</b></noscript>'.
	self assert: (HTML5Parser parse: source) body firstChild firstChild isText.
	parser := HTML5Parser new
		          isScripting: false;
		          yourself.
	self assert: (parser parse: source) body firstChild firstChild isElement.
	self assert: (parser parse: '<head><noscript>a') parseErrors second code equals: #'unexpected-token-in-head-noscript'
]

{ #category : 'tests' }
HTML5ParserTest >> testQuirksMode [

	| mode |
	mode := [ :source | (HTML5Parser parse: source) quirksMode ].
	self assert: (mode value: '<!DOCTYPE html>') equals: #noQuirks.
	self assert: (mode value: '') equals: #quirks.
	self assert: (mode value: '<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 3.2 Final//EN">') equals: #quirks.
	self assert: (mode value: '<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">') equals: #quirks.
	self assert: (mode value: '<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "">') equals: #quirks.
	self assert: (mode value: '<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "x">') equals: #limitedQuirks.
	self assert: (mode value: '<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "x">') equals: #limitedQuirks.
	self assert: (mode value: '<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Strict//EN" "x">') equals: #noQuirks.
	self assert: (mode value: '<!DOCTYPE html SYSTEM "http://www.ibm.com/data/dtd/v11/ibmxhtml1-transitional.dtd">') equals: #quirks.
	self assert: (mode value: '<!DOCTYPE x>') equals: #quirks.
	self assert: (mode value: '<!DOCTYPE html PUBLIC>') equals: #quirks
]

{ #category : 'tests' }
HTML5ParserTest >> testTextAfterColumnInTemplate [
	"13.2.6.4.12: each character is a token, so the whitespace after an ignored letter stays."

	self
		assert: (HTML5Parser parse: '<template><col> a b<col></template>') head innerHTML
		equals: '<template><col>  <col></template>'
]
