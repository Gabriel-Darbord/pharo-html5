"
I read a date in the form of ISO 8601, which most pages use: a day, and after it a time and an offset when the page gives them. Without an offset the time is taken as that of UTC. Of every other form I make nil, because a date such as 05/06/2020 does not say which number is the month.

```smalltalk
HTML5ArticleDate from: '2015-03-10T08:05-07:00'. ""2015-03-10T08:05:00-07:00""
HTML5ArticleDate from: '2015-02-30'. ""nil""
```
"
Class {
	#name : 'HTML5ArticleDate',
	#superclass : 'Object',
	#instVars : [
		'stream'
	],
	#category : 'HTML5-Article-Facts',
	#package : 'HTML5-Article',
	#tag : 'Facts'
}

{ #category : 'reading' }
HTML5ArticleDate class >> from: aString [
	"Answer nil when the string has another form."

	^ self new read: aString
]

{ #category : 'private' }
HTML5ArticleDate >> fail [
	"There is nothing to read any more. What comes after a fault reads zeros."

	stream := nil.
	^ 0
]

{ #category : 'private' }
HTML5ArticleDate >> number: aSize from: aMinimum to: aMaximum [
	"Read so many digits."

	| digits number |
	stream ifNil: [ ^ 0 ].
	digits := stream next: aSize.
	(digits size = aSize and: [ digits allSatisfy: [ :each | each between: $0 and: $9 ] ]) ifFalse: [ ^ self fail ].
	number := digits asInteger.
	^ (number between: aMinimum and: aMaximum)
		  ifTrue: [ number ]
		  ifFalse: [ self fail ]
]

{ #category : 'private' }
HTML5ArticleDate >> peeks: aString [

	^ stream isNotNil and: [ stream atEnd not and: [ aString includes: stream peek ] ]
]

{ #category : 'reading' }
HTML5ArticleDate >> read: aString [

	| year month day hour minute second nanosecond offset |
	stream := aString trimBoth readStream.
	year := self number: 4 from: 1 to: 9999.
	self skip: '-'.
	month := self number: 2 from: 1 to: 12.
	self skip: '-'.
	day := self number: 2 from: 1 to: 31.
	hour := minute := second := nanosecond := 0.
	offset := Duration zero.
	(stream isNotNil and: [ stream atEnd not ]) ifTrue: [
			self skip: 'Tt '.
			hour := self number: 2 from: 0 to: 23.
			self skip: ':'.
			minute := self number: 2 from: 0 to: 59.
			(self peeks: ':') ifTrue: [
					self skip: ':'.
					second := self number: 2 from: 0 to: 59.
					nanosecond := self readFraction ].
			offset := self readOffset ].
	(stream isNil or: [ stream atEnd not or: [ day > (Month year: year month: month) daysInMonth ] ]) ifTrue: [ ^ nil ].
	^ DateAndTime
		  year: year
		  month: month
		  day: day
		  hour: hour
		  minute: minute
		  second: second
		  nanoSecond: nanosecond
		  offset: offset
]

{ #category : 'private' }
HTML5ArticleDate >> readFraction [

	| digits |
	(self peeks: '.,') ifFalse: [ ^ 0 ].
	stream next.
	digits := String streamContents: [ :out | [ self peeks: '0123456789' ] whileTrue: [ out nextPut: stream next ] ].
	digits isEmpty ifTrue: [ ^ self fail ].
	^ (digits , '000000000' first: 9) asInteger
]

{ #category : 'private' }
HTML5ArticleDate >> readOffset [
	"The offset is Z, or hours and minutes with a sign. The colon between them can be missing."

	| isNegative hours minutes offset |
	(self peeks: ' ') ifTrue: [ stream next ].
	(self peeks: '+-Zz') ifFalse: [ ^ Duration zero ].
	(self peeks: 'Zz') ifTrue: [
			stream next.
			^ Duration zero ].
	isNegative := stream next == $-.
	hours := self number: 2 from: 0 to: 23.
	(self peeks: ':') ifTrue: [ stream next ].
	minutes := (stream isNil or: [ stream atEnd ])
		           ifTrue: [ 0 ]
		           ifFalse: [ self number: 2 from: 0 to: 59 ].
	offset := Duration
		          days: 0
		          hours: hours
		          minutes: minutes
		          seconds: 0.
	^ isNegative
		  ifTrue: [ offset negated ]
		  ifFalse: [ offset ]
]

{ #category : 'private' }
HTML5ArticleDate >> skip: aString [
	"Read one of the characters of the string."

	(self peeks: aString) ifFalse: [ ^ self fail ].
	stream next
]
