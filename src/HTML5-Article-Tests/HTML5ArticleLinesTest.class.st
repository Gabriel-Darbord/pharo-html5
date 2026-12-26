"
I test the plain text of an article.
"
Class {
	#name : 'HTML5ArticleLinesTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Article-Tests-Units',
	#package : 'HTML5-Article-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5ArticleLinesTest >> assert: aString gives: anArray [

	self assert: (HTML5ArticleLines of: (HTML5Parser parseFragment: aString in: 'div')) equals: (String lf join: anArray)
]

{ #category : 'tests' }
HTML5ArticleLinesTest >> testLines [

	self
		assert: '<h2>One</h2><p>Two <b>and</b> a half<p>Three' gives: #( 'One' 'Two and a half' 'Three' );
		assert: '<div><div><p>One</p></div></div>Two' gives: #( 'One' 'Two' );
		assert: '<ul><li>One<ul><li>Two</ul><li>Three</ul>' gives: #( 'One' 'Two' 'Three' );
		assert: 'One<br>Two' gives: #( 'One' 'Two' );
		assert: '<blockquote>One</blockquote><figure><img alt=x><figcaption>Two</figcaption></figure>' gives: #( 'One' 'Two' );
		assert: '' gives: #(  );
		assert: '<p> </p><p></p>' gives: #(  )
]

{ #category : 'tests' }
HTML5ArticleLinesTest >> testPreformatted [

	self
		assert: '<p>One<pre>a := 1.
  b  := 2.</pre>Two'
		gives: #( 'One' 'a := 1.' '  b  := 2.' 'Two' )
]

{ #category : 'tests' }
HTML5ArticleLinesTest >> testSpace [

	self
		assert: '<p>
	One   <i> two</i>
</p>'
		gives: #( 'One two' );
		assert: '<p>One</p> <p>Two</p>' gives: #( 'One' 'Two' )
]

{ #category : 'tests' }
HTML5ArticleLinesTest >> testTable [

	self assert: '<table><caption>Cats<tr><th>Name<th>Legs<tr><td>Tom<td>4</table>' gives: {
			'Cats'.
			('Name' , String tab , 'Legs').
			('Tom' , String tab , '4') }
]
