"
I test the templates with the attribute `for`, which put their content at a place that the page has marked with a processing instruction, and the templates that declare a shadow root.
"
Class {
	#name : 'HTML5PatchTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Tests-Parsing',
	#package : 'HTML5-Tests',
	#tag : 'Parsing'
}

{ #category : 'tests' }
HTML5PatchTest >> assert: aString becomes: anotherString [
	"Of the body."

	self assert: (HTML5Parser parse: aString) body innerHTML equals: anotherString
]

{ #category : 'tests' }
HTML5PatchTest >> testElementsWithoutShadowRoot [
	"Some elements cannot have one, and no element has two. The template is then an ordinary one."

	| parser |
	parser := HTML5Parser new
		          allowDeclarativeShadowRoots: true;
		          yourself.
	self
		assert: (parser parse: '<a><template shadowrootmode=open>1</template></a>') body innerHTML
		equals: '<a><template shadowrootmode="open">1</template></a>'.
	self
		assert: (parser parse: '<p><template shadowrootmode=open>1</template><template shadowrootmode=open>2</template>') body innerHTML
		equals: '<p><template shadowrootmode="open">2</template></p>'.
	self
		assert: (parser parse: '<my-box><template shadowrootmode=closed>1</template></my-box>') body innerHTML
		equals: '<my-box></my-box>'.
	self
		assert: (parser parse: '<p><template shadowrootmode=x>1</template>') body innerHTML
		equals: '<p><template shadowrootmode="x">1</template></p>'
]

{ #category : 'tests' }
HTML5PatchTest >> testFirstPlaceInTheDocument [

	self
		assert: '<p><?marker name="x"?></p><p><?marker name="x"?></p><template for=x>1</template>'
		becomes: '<p>1</p><p><?marker name="x"?></p>'
]

{ #category : 'tests' }
HTML5PatchTest >> testMarker [

	self
		assert: '<ul>1<?marker name="x"?>2</ul><template for=x><li>a</li><li>b</li></template>'
		becomes: '<ul>1<li>a</li><li>b</li>2</ul>'.
	self
		assert: '<ul><?marker name="x"?></ul><template for=x>a</template><template for=x>b</template>'
		becomes: '<ul>a</ul><template for="x">b</template>'
]

{ #category : 'tests' }
HTML5PatchTest >> testPatchThatTakesTheEndOfAnother [
	"13.2.6.1: If the end marker has been removed or moved to another node, nodes are instead appended. That is so for foster parented nodes too."

	self
		assert: '<div>A<?start name="x"?>B<?end?>C</div><template for=x><template for=x>1</template>oops</template>tail'
		becomes: '<div>A1Coops</div>tail'.
	self
		assert: '<div>A<?start name="x"?>B<?end?>C</div><template for=x><template for=x>1</template><tr>oops</template>tail'
		becomes: '<div>A1C<tr></tr>oops</div>tail'.
	self
		assert: '<div>A<?marker name="x"?>C</div><template for=x><template for=x>1</template><tr>oops</template>tail'
		becomes: '<div>A1C<tr></tr>oops</div>tail'
]

{ #category : 'tests' }
HTML5PatchTest >> testRange [

	self assert: '<p>1<?start name="x"?>2<b>3</b><?end?>4</p><template for=x>new</template>' becomes: '<p>1new4</p>'.
	self assert: '<p>1<?start name="x"?>2<?start name="y"?>3<?end?>4<?end?>5</p><template for=x>new</template>' becomes: '<p>1new5</p>'.
	self assert: '<p>1<?start name="x"?>2</p><template for=x>new</template>' becomes: '<p>1new</p>'
]

{ #category : 'tests' }
HTML5PatchTest >> testScope [
	"The place must be inside the parent of the template. For a template in the body, the head counts too."

	self
		assert: '<p><?marker name="x"?></p><div><template for=x>1</template></div>'
		becomes: '<p><?marker name="x"?></p><div><template for="x">1</template></div>'.
	self
		assert: (HTML5Parser parse: '<title>t</title><?marker name="x"?><body><template for=x><meta></template>') html
		equals: '<html><head><title>t</title><meta></head><body></body></html>'
]

{ #category : 'tests' }
HTML5PatchTest >> testShadowRoot [

	| parser host |
	parser := HTML5Parser new.
	self
		assert: (parser parse: '<div><template shadowrootmode=open>1</template>2</div>') body innerHTML
		equals: '<div><template shadowrootmode="open">1</template>2</div>'.
	parser allowDeclarativeShadowRoots: true.
	host := (parser parse: '<div><template shadowrootmode=OPEN><b>1</b></template>2</div>') firstElementNamed: 'div'.
	self assert: host innerHTML equals: '2'.
	self assert: host shadowRoot innerHTML equals: '<b>1</b>'.
	self assert: host shadowRoot mode equals: #open.
	self assert: host shadowRoot host identicalTo: host.
	self assert: (host shadowRoot firstElementNamed: 'b') root identicalTo: host shadowRoot
]

{ #category : 'tests' }
HTML5PatchTest >> testWithoutPlace [
	"The value of an attribute in an instruction needs quotes. Without them there is no name."

	self
		assert: '<body><template for=x>1</template><p><?marker name="x"?></p>'
		becomes: '<template for="x">1</template><p><?marker name="x"?></p>'.
	self assert: '<body><?marker name=""?><template for="">1</template>' becomes: '<?marker name=""?><template for="">1</template>'.
	#( 'name=x' 'name="x" y' 'name="x' 'name = "y"' 'x' ) do: [ :each |
			self
				assert: '<body><?marker ' , each , '?><template for=x>1</template>'
				becomes: '<?marker ' , each , '?><template for="x">1</template>' ]
]
