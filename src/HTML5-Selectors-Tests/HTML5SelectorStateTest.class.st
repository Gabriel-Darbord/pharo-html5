"
I test the pseudo-classes about forms, links, languages, directions and headings, as the source of a page decides them.
"
Class {
	#name : 'HTML5SelectorStateTest',
	#superclass : 'TestCase',
	#category : 'HTML5-Selectors-Tests-Units',
	#package : 'HTML5-Selectors-Tests',
	#tag : 'Units'
}

{ #category : 'private' }
HTML5SelectorStateTest >> assert: aSelector in: aString finds: aText [
	"The text has the ids of the elements."

	| page |
	page := HTML5Parser parse: '<!DOCTYPE html>' , aString.
	self
		assert: aSelector -> (' ' join: ((page querySelectorAll: aSelector) collect: [ :each | each id ifNil: [ each name asString ] ]))
		equals: aSelector -> aText
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testChecked [

	self assert: ':checked' in: '<input id=a type=checkbox checked><input id=b type=checkbox><input id=c checked>' finds: 'a'.
	self
		assert: ':checked'
		in: '<input id=a type=radio name=x checked><input id=b type=radio name=x checked><input id=c type=radio checked>'
		finds: 'b c'.
	self assert: ':checked' in: '<select><option id=a disabled><option id=b><option id=c></select>' finds: 'b'.
	self assert: ':checked' in: '<select><option id=a selected><option id=b selected></select>' finds: 'b'.
	self assert: ':checked' in: '<select multiple><option id=a selected><option id=b selected><option id=c></select>' finds: 'a b'.
	self assert: ':unchecked' in: '<input id=a type=checkbox checked><input id=b type=checkbox>' finds: 'b'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testDefault [

	self
		assert: ':default'
		in:
		'<form><button id=a type=button></button><button id=b></button><button id=c></button><input type=checkbox id=d checked></form>'
		finds: 'b d'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testDirection [

	self assert: 'p:dir(rtl)' in: '<div dir=rtl><p id=a><p id=b dir=ltr><p id=c dir=nothing></div><p id=d>' finds: 'a c'.
	self
		assert: 'p:dir(rtl)'
		in: '<p id=a dir=auto>123 ' , (String with: (Character value: 16r5D0)) , ' a<p id=b dir=auto>a<p id=c dir=auto>1'
		finds: 'a'.
	self assert: ':dir(sideways)' in: '<p>' finds: ''
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testDisabled [

	self
		assert: ':disabled'
		in:
		'<input id=a disabled><input id=b><p id=c disabled><fieldset id=d disabled><legend><input id=e></legend><legend><input id=f></legend><input id=g></fieldset>'
		finds: 'a d f g'.
	self
		assert: ':disabled'
		in: '<select><optgroup id=a disabled><option id=b></optgroup><option id=c></select><select id=d disabled><option id=e></select>'
		finds: 'a b d e'.
	self assert: 'body :enabled' in: '<input id=a><input id=b disabled><a id=c href=x></a><button id=d></button>' finds: 'a d'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testEmpty [
	"White space is content, as in all browsers."

	self assert: 'p:empty' in: '<p id=a></p><p id=b> </p><p id=c><!-- x --></p><p id=d><b></b></p>' finds: 'a c'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testHeading [

	self assert: ':heading' in: '<h1 id=a></h1><h6 id=b></h6><p id=c>' finds: 'a b'.
	self assert: ':heading(1, 6)' in: '<h1 id=a></h1><h2 id=b></h2><h6 id=c></h6>' finds: 'a c'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testIndeterminate [

	self
		assert: ':indeterminate'
		in:
		'<input id=a type=radio name=x><input id=b type=radio name=y checked><input id=c type=radio name=y><progress id=d></progress><progress id=e value=1></progress>'
		finds: 'a d'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testLanguage [

	self
		assert: 'p:lang(en)'
		in: '<html lang=en><p id=a><p id=b lang=en-GB><p id=c lang=fr><p id=d lang=EN><p id=e lang="">'
		finds: 'a b d'.
	self assert: 'p:lang("*-CH")' in: '<p id=a lang=de-CH><p id=b lang=de-Latn-CH><p id=c lang=de>' finds: 'a b'.
	self assert: 'p:lang(de-DE)' in: '<p id=a lang=de-Latn-DE><p id=b lang=de-x-DE><p id=c lang=de>' finds: 'a'.
	self assert: 'p:lang("")' in: '<p id=a lang=""><p id=b lang=de><p id=c>' finds: 'a c'.
	self assert: 'p:lang(fr)' in: '<p id=a lang=fr-ninechars><p id=b lang=fr-><p id=c lang=fr>' finds: 'c'.
	self assert: 'p:lang(fr, de)' in: '<p id=a lang=fr><p id=b lang=en><p id=c lang=de>' finds: 'a c'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testLanguageOfTheMetaElement [

	self assert: 'p:lang(fr)' in: '<meta http-equiv=content-language content=fr><p id=a><p id=b lang=en>' finds: 'a'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testLimitText [
	"A limit and a step can have more signs than a value."

	#( '+5' ' 5' '5.' '5px' '.5e1' '5.e0' '05' '50e-1' ) do: [ :each |
			self
				assert: ':out-of-range'
				in: '<input id=a type=number value=4 min="' , each , '"><input id=b type=number value=5 min="' , each , '">'
				finds: 'a' ].
	#( '' 'x' '+-5' '.' '- 5' 'e5' ) do: [ :each |
		self assert: ':in-range, :out-of-range' in: '<input type=number value=4 min="' , each , '">' finds: '' ].
	self
		assert: ':invalid'
		in: '<input id=a type=number step="+2." value=3><input id=b type=number step="+2." min=1 value=3>'
		finds: ''.
	self assert: ':invalid' in: '<input id=a type=number step="+2." min=0 value=3>' finds: 'a'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testLink [

	self assert: ':any-link' in: '<link id=l href=x><a id=a href=x></a><a id=b></a><area id=c href>' finds: 'a c'.
	self assert: 'a:link:not(:visited)' in: '<a id=a href=x></a><a id=b></a>' finds: 'a'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testOpen [

	self
		assert: ':open'
		in: '<details id=a open></details><details id=b></details><dialog id=c open></dialog><p id=d open>'
		finds: 'a c'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testPattern [

	self
		assert: 'input:invalid'
		in:
		'<input id=a value="12:30:00" pattern="[0-9]{2}:[0-9]{2}:[0-9]{2}"><input id=b value="12:30" pattern="[0-9]{2}:[0-9]{2}:[0-9]{2}"><input id=c value=a pattern="a{100000}"><input id=d value=a pattern="(b"><input id=e pattern=b>'
		finds: 'b c'.
	self
		assert: 'input:invalid'
		in:
		'<input id=a type=email multiple value="a@x.y, b@x.y" pattern=".+@x\.y"><input id=b type=email multiple value="a@x.y, b@x.z" pattern=".+@x\.y">'
		finds: 'b'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testPlaceholder [

	self
		assert: ':placeholder-shown'
		in:
		'<input id=a placeholder=x><input id=b placeholder=x value=y><input id=c><textarea id=d placeholder=x></textarea><input id=e type=checkbox placeholder=x>'
		finds: 'a d'.
	self
		assert: ':placeholder-shown'
		in:
		'<input id=a type=number placeholder=x value=y><input id=b type=number placeholder=x value=1><input id=c type=number placeholder=x value="+1">'
		finds: 'a c'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testRange [

	self
		assert: ':in-range'
		in: '<input id=a type=number min=1 max=5 value=3><input id=b type=number min=1 value=0><input id=c type=number value=3>'
		finds: 'a'.
	self
		assert: ':out-of-range'
		in: '<input id=a type=date min=2026-01-01 value=2025-12-31><input id=b type=date max=2026-01-01 value=2025-12-31>'
		finds: 'a'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testReadOnly [

	self
		assert: 'body :read-write'
		in:
		'<input id=a><input id=b readonly><input id=c type=checkbox><textarea id=d></textarea><div id=e contenteditable><i id=f></i></div>'
		finds: 'a d e f'.
	self assert: 'body :read-only' in: '<input id=a><input id=b readonly><svg id=c></svg><p id=d>' finds: 'b d'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testRequired [

	self
		assert: ':required'
		in: '<input id=a required><input id=b type=hidden required><select id=c required></select><p id=d required>'
		finds: 'a c'.
	self assert: ':optional' in: '<input id=a required><input id=b type=hidden><input id=c><textarea id=d></textarea>' finds: 'c d'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testRoot [

	self assert: ':root, :root > :last-child' in: '<p>' finds: 'html body'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testTimes [

	self
		assert: 'input:valid'
		in:
		'<input id=a type=time><input id=b type=time value="10:30"><input id=c type=time value="10:30:15"><input id=d type=time required value="25:00"><input id=e type=datetime-local value="2020-01-01T10:00">'
		finds: 'a b c e'.
	self
		assert: ':in-range'
		in:
		'<input id=a type=time min="09:00"><input id=b type=time min="09:00" value="08:59"><input id=c type=time min="22:00" max="06:00" value="23:00"><input id=d type=time min="22:00" max="06:00" value="12:00"><input id=e type=datetime-local max="2020-01-01T10:00" value="2020-01-01 09:59:59.5">'
		finds: 'a c e'.
	self
		assert: ':invalid'
		in:
		'<input id=a type=time step=900 value="10:15"><input id=b type=time step=900 min="10:05" value="10:15"><input id=c type=time step=0.5 value="10:15:00.5">'
		finds: 'b'
]

{ #category : 'tests' }
HTML5SelectorStateTest >> testValid [

	self
		assert: 'input:invalid'
		in:
		'<input id=a required><input id=b required value=x><input id=c type=email value=x><input id=d type=email value=x@y.z><input id=e pattern="[a-c]+" value=abd><input id=f type=number min=0 step=2 value=3><input id=g required disabled>'
		finds: 'a c e f'.
	self
		assert: 'form:invalid, fieldset:valid'
		in: '<form id=a><input required></form><form id=b><fieldset id=c><input></fieldset></form>'
		finds: 'a c'
]
