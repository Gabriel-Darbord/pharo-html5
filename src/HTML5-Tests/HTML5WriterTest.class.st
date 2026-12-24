"
I test what the parser's tree is as HTML.
"
Class {
	#name : 'HTML5WriterTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Tests-Parsing',
	#package : 'HTML5-Tests',
	#tag : 'Parsing'
}

{ #category : 'tests' }
HTML5WriterTest >> assert: aString writes: anotherString [

	self assert: (HTML5Parser parseFragment: aString in: 'div') html equals: anotherString
]

{ #category : 'tests' }
HTML5WriterTest >> testDeepTree [

	| depth source |
	depth := 100000.
	source := String streamContents: [ :stream |
			          depth timesRepeat: [ stream nextPutAll: '<div>' ].
			          depth timesRepeat: [ stream nextPutAll: '</div>' ] ].
	self assert: (HTML5Parser parseFragment: source) html = source
]

{ #category : 'tests' }
HTML5WriterTest >> testDocument [

	| document |
	document := HTML5Parser parse: '<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01//EN" "x"><title>a</title><p>b'.
	self assert: document html equals: '<!DOCTYPE html><html><head><title>a</title></head><body><p>b</p></body></html>'.
	self assert: document innerHTML equals: document html.
	self assert: document body html equals: '<body><p>b</p></body>'.
	self assert: document body innerHTML equals: '<p>b</p>'
]

{ #category : 'tests' }
HTML5WriterTest >> testEscape [

	self
		assert: '<p title="&quot;&amp;&lt;&gt;&nbsp;''">&quot;&amp;&lt;&gt;&nbsp;''</p>'
		writes: '<p title="&quot;&amp;&lt;&gt;&nbsp;''">"&amp;&lt;&gt;&nbsp;''</p>'.
	self assert: '&amp;a&lt;' writes: '&amp;a&lt;'.
	self assert: 'a€&amp;' writes: 'a€&amp;'
]

{ #category : 'tests' }
HTML5WriterTest >> testNewNodes [

	| list |
	list := HTML5Element named: 'UL'.
	list attributeAt: 'class' put: 'a"b'.
	list addChild: (HTML5Element named: 'li').
	list firstChild addChild: (HTML5Text with: '1<2').
	list addChild: (HTML5Comment with: 'end').
	self assert: list html equals: '<ul class="a&quot;b"><li>1&lt;2</li><!--end--></ul>'.
	self assert: (HTML5Element named: 'template') html equals: '<template></template>'
]

{ #category : 'tests' }
HTML5WriterTest >> testNoscript [

	self assert: '<noscript><b>&amp;</noscript>' writes: '<noscript><b>&amp;</noscript>'.
	self
		assert: (HTML5Parser new
				 isScripting: false;
				 parseFragment: '<noscript>&amp;<b></noscript>' in: 'div') html
		equals: '<noscript>&amp;<b></b></noscript>'
]

{ #category : 'tests' }
HTML5WriterTest >> testOtherNodes [

	self assert: '<!--a--><?target data?><?x?>' writes: '<!--a--><?target data?><?x ?>'.
	self assert: '<template><td>1</td></template>' writes: '<template><td>1</td></template>'.
	self
		assert: '<svg viewbox=1 xlink:href=a xml:lang=b xmlns:xlink="http://www.w3.org/1999/xlink"></svg>'
		writes: '<svg viewBox="1" xlink:href="a" xml:lang="b" xmlns:xlink="http://www.w3.org/1999/xlink"></svg>'
]

{ #category : 'tests' }
HTML5WriterTest >> testRawText [

	self
		assert: '<script>a<b&c</script><style>a>b</style><xmp><&</xmp><iframe><&</iframe><noembed><&</noembed>'
		writes: '<script>a<b&c</script><style>a>b</style><xmp><&</xmp><iframe><&</iframe><noembed><&</noembed>'.
	self
		assert: '<svg><style>&lt;</style></svg><textarea>&lt;</textarea><title>&lt;</title>'
		writes: '<svg><style>&lt;</style></svg><textarea>&lt;</textarea><title>&lt;</title>'.
	self assert: (HTML5Parser parseFragment: '<script>a<b</script>') firstChild firstChild html equals: 'a<b'
]

{ #category : 'tests' }
HTML5WriterTest >> testShadowRoot [

	| document source |
	source := '<div><template shadowrootmode="closed" shadowrootdelegatesfocus="" shadowrootserializable="" shadowrootslotassignment="manual" shadowrootclonable="" shadowrootcustomelementregistry=""><b>in</b></template><i>out</i></div>'.
	document := HTML5Parser new
		            allowDeclarativeShadowRoots: true;
		            parse: source.
	self assert: document body innerHTML equals: '<div><i>out</i></div>'.
	self
		assert: (String streamContents: [ :stream |
					 (HTML5Writer on: stream)
						 writesShadowRoots: true;
						 writeContentOf: document body ])
		equals: source.
	self assert: document body copyTree firstChild shadowRoot innerHTML equals: '<b>in</b>'
]

{ #category : 'tests' }
HTML5WriterTest >> testTheExamplesOfTheStandard [
	"13.3: trees that change when they are written and parsed again."

	self
		assert: '<form id="outer"><div></form><form id="inner"><input>'
		writes: '<form id="outer"><div><form id="inner"><input></form></div></form>'.
	self assert: '<a><table><a>' writes: '<a><a></a><table></table></a>'.
	self
		assert: '<pre>

Hello.</pre>' withUnixLineEndings
		writes: '<pre>
Hello.</pre>' withUnixLineEndings
]

{ #category : 'tests' }
HTML5WriterTest >> testVoid [

	self assert: '<br><hr/><img src=x><param><keygen><wbr></br>' writes: '<br><hr><img src="x"><param><keygen><wbr><br>'.
	self assert: '<svg><path/><br/></svg>' writes: '<svg><path></path></svg><br>'.
	self assert: (HTML5Parser parseFragment: '<br>') firstChild innerHTML equals: ''
]
