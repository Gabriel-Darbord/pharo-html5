"
I test which dates are read, and which are not.
"
Class {
	#name : 'HTML5ArticleDateTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Article-Tests-Units',
	#package : 'HTML5-Article-Tests',
	#tag : 'Units'
}

{ #category : 'tests' }
HTML5ArticleDateTest >> testDates [

	#( #( '2015-03-10' '2015-03-10T00:00:00+00:00' ) #( ' 2015-03-10 ' '2015-03-10T00:00:00+00:00' )
	   #( '2015-03-10T08:05' '2015-03-10T08:05:00+00:00' ) #( '2015-03-10 08:05:07' '2015-03-10T08:05:07+00:00' )
	   #( '2015-03-10T08:05:07Z' '2015-03-10T08:05:07+00:00' ) #( '2015-03-10T08:05:07.25+01:00' '2015-03-10T08:05:07.25+01:00' )
	   #( '2015-03-10T08:05:07-0730' '2015-03-10T08:05:07-07:30' ) #( '2015-03-10T08:05+02' '2015-03-10T08:05:00+02:00' )
	   #( '2016-02-29' '2016-02-29T00:00:00+00:00' ) ) do: [ :each |
		self assert: each first -> (HTML5ArticleDate from: each first) printString equals: each first -> each second ]
]

{ #category : 'tests' }
HTML5ArticleDateTest >> testNoDates [

	#( '' 'today' '2015' '2015-03' '2015-3-10' '2015-02-29' '2015-13-01' '2015-00-10' '2015-01-00' '0000-01-01' '03/10/2015'
	   '2015-03-10T' '2015-03-10T24:00' '2015-03-10T08' '2015-03-10T08:60' '2015-03-10T08:05:07.' '2015-03-10T08:05+'
	   '2015-03-10T08:05+1:00' '2015-03-10T08:05Zx' '2015-03-10 and more' '-2015-03-10' '1425974700' ) do: [ :each |
		self assert: each -> (HTML5ArticleDate from: each) equals: each -> nil ]
]
