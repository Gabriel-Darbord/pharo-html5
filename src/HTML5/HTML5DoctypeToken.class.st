"
I am a DOCTYPE token of the HTML Standard. The name and the two identifiers are nil when the page does not have them, which is not the same as empty. I also know which mode I put a document in: quirks, limited quirks or neither.
"
Class {
	#name : 'HTML5DoctypeToken',
	#superclass : 'Object',
	#instVars : [
		'name',
		'publicIdentifier',
		'systemIdentifier',
		'forceQuirks'
	],
	#category : 'HTML5-Tokenizer',
	#package : 'HTML5',
	#tag : 'Tokenizer'
}

{ #category : 'data' }
HTML5DoctypeToken class >> quirksPrefixes [
	"The public identifiers that start with one of these put the document in quirks mode, whatever the system identifier is. In lowercase."

	^ #(
		'+//silmaril//dtd html pro v0r11 19970101//'
		'-//as//dtd html 3.0 aswedit + extensions//'
		'-//advasoft ltd//dtd html 3.0 aswedit + extensions//'
		'-//ietf//dtd html 2.0 level 1//'
		'-//ietf//dtd html 2.0 level 2//'
		'-//ietf//dtd html 2.0 strict level 1//'
		'-//ietf//dtd html 2.0 strict level 2//'
		'-//ietf//dtd html 2.0 strict//'
		'-//ietf//dtd html 2.0//'
		'-//ietf//dtd html 2.1e//'
		'-//ietf//dtd html 3.0//'
		'-//ietf//dtd html 3.2 final//'
		'-//ietf//dtd html 3.2//'
		'-//ietf//dtd html 3//'
		'-//ietf//dtd html level 0//'
		'-//ietf//dtd html level 1//'
		'-//ietf//dtd html level 2//'
		'-//ietf//dtd html level 3//'
		'-//ietf//dtd html strict level 0//'
		'-//ietf//dtd html strict level 1//'
		'-//ietf//dtd html strict level 2//'
		'-//ietf//dtd html strict level 3//'
		'-//ietf//dtd html strict//'
		'-//ietf//dtd html//'
		'-//metrius//dtd metrius presentational//'
		'-//microsoft//dtd internet explorer 2.0 html strict//'
		'-//microsoft//dtd internet explorer 2.0 html//'
		'-//microsoft//dtd internet explorer 2.0 tables//'
		'-//microsoft//dtd internet explorer 3.0 html strict//'
		'-//microsoft//dtd internet explorer 3.0 html//'
		'-//microsoft//dtd internet explorer 3.0 tables//'
		'-//netscape comm. corp.//dtd html//'
		'-//netscape comm. corp.//dtd strict html//'
		'-//o''reilly and associates//dtd html 2.0//'
		'-//o''reilly and associates//dtd html extended 1.0//'
		'-//o''reilly and associates//dtd html extended relaxed 1.0//'
		'-//sq//dtd html 2.0 hotmetal + extensions//'
		'-//softquad software//dtd hotmetal pro 6.0::19990601::extensions to html 4.0//'
		'-//softquad//dtd hotmetal pro 4.0::19971010::extensions to html 4.0//'
		'-//spyglass//dtd html 2.0 extended//'
		'-//sun microsystems corp.//dtd hotjava html//'
		'-//sun microsystems corp.//dtd hotjava strict html//'
		'-//w3c//dtd html 3 1995-03-24//'
		'-//w3c//dtd html 3.2 draft//'
		'-//w3c//dtd html 3.2 final//'
		'-//w3c//dtd html 3.2//'
		'-//w3c//dtd html 3.2s draft//'
		'-//w3c//dtd html 4.0 frameset//'
		'-//w3c//dtd html 4.0 transitional//'
		'-//w3c//dtd html experimental 19960712//'
		'-//w3c//dtd html experimental 970421//'
		'-//w3c//dtd w3 html//'
		'-//w3o//dtd w3 html 3.0//'
		'-//webtechs//dtd mozilla html 2.0//'
		'-//webtechs//dtd mozilla html//' )
]

{ #category : 'accessing' }
HTML5DoctypeToken >> forceQuirks [

	^ forceQuirks
]

{ #category : 'accessing' }
HTML5DoctypeToken >> forceQuirks: aBoolean [

	forceQuirks := aBoolean
]

{ #category : 'initialization' }
HTML5DoctypeToken >> initialize [

	super initialize.
	forceQuirks := false
]

{ #category : 'testing' }
HTML5DoctypeToken >> isConforming [
	"The standard has one doctype, and lets old tools add an identifier that says nothing."

	^ name = 'html' and: [ publicIdentifier isNil and: [ systemIdentifier isNil or: [ systemIdentifier = 'about:legacy-compat' ] ] ]
]

{ #category : 'testing' }
HTML5DoctypeToken >> isLimitedQuirks [
	"13.2.6.4.1 The 'initial' insertion mode: the second list of conditions, for a doctype that is not quirks."

	| public |
	publicIdentifier ifNil: [ ^ false ].
	public := HTML5Characters lowercase: publicIdentifier.
	^ (#( '-//w3c//dtd xhtml 1.0 frameset//' '-//w3c//dtd xhtml 1.0 transitional//' ) anySatisfy: [ :each | public beginsWith: each ])
		  or: [ self isTransitionalHTML4: public ]
]

{ #category : 'testing' }
HTML5DoctypeToken >> isQuirks [
	"13.2.6.4.1 The 'initial' insertion mode: the first list of conditions."

	| public system |
	(forceQuirks or: [ name ~= 'html' ]) ifTrue: [ ^ true ].
	public := publicIdentifier ifNil: [ '' ] ifNotNil: [ :each | HTML5Characters lowercase: each ].
	system := systemIdentifier ifNil: [ '' ] ifNotNil: [ :each | HTML5Characters lowercase: each ].
	system = 'http://www.ibm.com/data/dtd/v11/ibmxhtml1-transitional.dtd' ifTrue: [ ^ true ].
	public isEmpty ifTrue: [ ^ false ].
	(#( '-//w3o//dtd w3 html strict 3.0//en//' '-/w3c/dtd html 4.0 transitional/en' 'html' ) includes: public) ifTrue: [ ^ true ].
	(self class quirksPrefixes anySatisfy: [ :each | public beginsWith: each ]) ifTrue: [ ^ true ].
	^ system isEmpty and: [ self isTransitionalHTML4: public ]
]

{ #category : 'private' }
HTML5DoctypeToken >> isTransitionalHTML4: aLowercaseString [

	^ #( '-//w3c//dtd html 4.01 frameset//' '-//w3c//dtd html 4.01 transitional//' ) anySatisfy: [ :each |
		  aLowercaseString beginsWith: each ]
]

{ #category : 'accessing' }
HTML5DoctypeToken >> name [

	^ name
]

{ #category : 'accessing' }
HTML5DoctypeToken >> name: aString [

	name := aString
]

{ #category : 'accessing' }
HTML5DoctypeToken >> publicIdentifier [

	^ publicIdentifier
]

{ #category : 'accessing' }
HTML5DoctypeToken >> publicIdentifier: aString [

	publicIdentifier := aString
]

{ #category : 'accessing' }
HTML5DoctypeToken >> systemIdentifier [

	^ systemIdentifier
]

{ #category : 'accessing' }
HTML5DoctypeToken >> systemIdentifier: aString [

	systemIdentifier := aString
]
