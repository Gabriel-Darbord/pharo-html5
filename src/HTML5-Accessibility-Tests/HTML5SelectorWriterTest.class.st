"
I check that the selector which a report writes for an element finds that element, and no other one.
"
Class {
	#name : 'HTML5SelectorWriterTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Accessibility-Tests-Checking',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Checking'
}

{ #category : 'private' }
HTML5SelectorWriterTest >> assertFinds: aNode [
	"The selector of each element finds this one only."

	| writer |
	writer := HTML5SelectorWriter new.
	aNode elementsDo: [ :each |
			| selector |
			selector := writer selectorOf: each.
			self assert: selector -> (aNode querySelectorAll: selector) asArray equals: selector -> { each } ]
]

{ #category : 'tests' }
HTML5SelectorWriterTest >> testDocument [

	self assertFinds: (HTML5Parser parse:
			 '<title>a</title><ul id=a><li>1<li>2<ul><li>3<li>4</ul></ul><ul><li>5</ul><p id=a>b<svg><linearGradient/><a/><a/></svg>')
]

{ #category : 'tests' }
HTML5SelectorWriterTest >> testFragment [
	"The same steps are there deeper in the tree."

	self assertFinds: (HTML5Parser parseFragment: '<div><div><div></div><p></p></div><p></p></div><p></p><div></div>' in: 'body')
]

{ #category : 'tests' }
HTML5SelectorWriterTest >> testOddNames [

	self assertFinds: (HTML5Parser parse: '<p id="a b">1<p id=1>2<p id="">3<p id="x:y">4<o:p>5</o:p><o:p>6</o:p><p id=X>7<p id=x>8')
]

{ #category : 'tests' }
HTML5SelectorWriterTest >> testShadowTree [
	"The selector counts in the shadow tree only."

	| page button |
	page := HTML5Parser new
		        allowDeclarativeShadowRoots: true;
		        parse: '<button>a</button><div><template shadowrootmode=open><p>b</p><button>c</button></template></div>'.
	button := (page firstElementNamed: 'div') shadowRoot lastChild.
	self assert: (HTML5SelectorWriter new selectorOf: button) equals: 'button'
]
