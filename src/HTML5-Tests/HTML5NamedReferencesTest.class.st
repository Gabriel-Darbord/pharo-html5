Class {
	#name : 'HTML5NamedReferencesTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Tests-Tests',
	#package : 'HTML5-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
HTML5NamedReferencesTest >> matchIn: aString [
	"Answer the size of the longest name at the start of the string, with its characters, or nil."

	HTML5NamedReferences default
		match: aString
		from: 1
		to: aString size
		do: [ :length :characters | ^ length -> characters ].
	^ nil
]

{ #category : 'tests' }
HTML5NamedReferencesTest >> testDataIsThatOfTheStandard [

	| generator |
	generator := HTML5NamedReferencesGenerator on: (HTML5Repository fileAt: 'data/entities.json').
	self assert: (HTML5NamedReferences class >> #data) sourceCode equals: generator source
]

{ #category : 'tests' }
HTML5NamedReferencesTest >> testEveryNameIsFound [

	| entities count |
	entities := (HTML5NamedReferencesGenerator on: (HTML5Repository fileAt: 'data/entities.json')) entities.
	self assert: entities size equals: 2231.
	self assert: HTML5NamedReferences default size equals: 2231.
	count := 0.
	entities keysAndValuesDo: [ :name :value |
			count := count + 1.
			self
				assert: name -> (self matchIn: name allButFirst , '-')
				equals: name -> (name size - 1 -> ((value at: 'codepoints') collect: [ :code | code asCharacter ] as: String)) ].
	self assert: count equals: 2231
]

{ #category : 'tests' }
HTML5NamedReferencesTest >> testLongestNameWins [

	self assert: (self matchIn: 'notin;') equals: 6 -> (String with: 16r2209 asCharacter).
	self assert: (self matchIn: 'notit;') equals: 3 -> '¬'.
	self assert: (self matchIn: 'not') equals: 3 -> '¬'
]

{ #category : 'tests' }
HTML5NamedReferencesTest >> testNoName [

	self assert: (self matchIn: 'zz;') isNil.
	self assert: (self matchIn: 'no') isNil.
	self assert: (self matchIn: 'NOT') isNil.
	self assert: (self matchIn: '') isNil
]
