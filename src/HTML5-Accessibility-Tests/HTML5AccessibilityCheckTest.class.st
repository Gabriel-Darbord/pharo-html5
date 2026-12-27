"
I test the check of a page, its report, the faults that somebody accepted, and the assertion for test cases, which I use as a trait.
"
Class {
	#name : 'HTML5AccessibilityCheckTest',
	#superclass : 'TestCase',
	#traits : 'THTML5AccessibilityAssertion',
	#classTraits : 'THTML5AccessibilityAssertion classTrait',
	#category : 'HTML5-Accessibility-Tests-Checking',
	#package : 'HTML5-Accessibility-Tests',
	#tag : 'Checking'
}

{ #category : 'asserting - accessibility' }
HTML5AccessibilityCheckTest >> assertOutcomes: aCollection [
	"In the list are pages, and after each page what the rule for the name of a button says of its buttons."

	aCollection pairsDo: [ :page :expected |
			| results |
			results := (HTML5AccessibilityCheck new
				            rules: { HTML5ButtonNameRule };
				            check: (HTML5Parser parse: page)) results.
			self assert: page -> (results collect: [ :each | each outcome ] as: Array) equals: page -> expected ]
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> form [
	"The first field has a label, and the second has none."

	^ HTML5Parser parseFragment: '<form><label>Name <input name=name></label><input name=mail></form>' in: 'body'
]

{ #category : 'private' }
HTML5AccessibilityCheckTest >> seasidePage [
	"Seaside 3.6.0 made this page from the component in docs/accessibility.md. Only the keys of the session are other ones."

	^ '<!DOCTYPE html><html lang="en"><head><title>Sign up</title><meta charset="utf-8"/></head><body onload="onLoad()"><h1>Sign up</h1><form accept-charset="utf-8" method="post" action="/?_s=1&amp;_k=2"><label for="mail">Mail</label><input id="mail" name="1" type="text"/>Phone<input id="phone" name="2" type="text"/><input value="Save" name="3" type="submit"/></form><script type="text/javascript">function onLoad(){};</script></body></html>'
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testAccept [

	| check report |
	check := HTML5AccessibilityCheck new.
	check accept: 'e086e5' at: '[name=mail]' because: 'A script adds the label.'.
	report := check check: self form.
	self assertEmpty: report faults.
	self deny: report hasFaults.
	self assert: report acceptedResults size equals: 1.
	self assert: report acceptedResults first acceptance reason equals: 'A script adds the label.'.
	self assertEmpty: report unusedAcceptedFaults
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testAcceptADoubtForASheet [

	| page report |
	page := HTML5Parser parseFragment: '<link rel=stylesheet href=a.css><input class=trap>' in: 'body'.
	report := HTML5AccessibilityCheck new
		          accept: 'e086e5' at: '.trap' because: 'A test.';
		          check: page.
	self assert: report acceptedResults size equals: 1.
	self assertEmpty: report doubts.
	self assertEmpty: report unusedAcceptedFaults
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testAcceptNeedsRightWords [

	| check |
	check := HTML5AccessibilityCheck new.
	self
		should: [ check accept: 'abc' at: 'p' because: 'x' ]
		raise: Error
		whoseDescriptionIncludes: 'abc'
		description: 'It names the id.'.
	self
		should: [ check accept: 'e086e5' at: 'p' because: '' ]
		raise: Error
		whoseDescriptionIncludes: 'reason'
		description: 'It asks for a reason.'.
	self should: [ check accept: 'e086e5' at: 'p >' because: 'x' ] raise: HTML5SelectorError.
	self assertEmpty: check acceptedFaults
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testAcceptOnlyWhatTheSelectorFinds [

	| check report |
	check := HTML5AccessibilityCheck new.
	check
		accept: 'e086e5' at: '[name=name]' because: 'Another field.';
		accept: 'c487ae' at: '[name=mail]' because: 'Another rule.'.
	report := check check: self form.
	self assert: report faults size equals: 1.
	self assert: (report unusedAcceptedFaults collect: [ :each | each ruleId ]) equals: #( 'e086e5' 'c487ae' ).
	self assert: (report text includesSubstring: 'No fault needs this exception any more: c487ae at [name="mail"]: Another rule.')
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testAssertion [

	self assertAccessible: (HTML5Parser parseFragment: '<label>Name <input name=name></label>' in: 'body').
	self assertAccessible: self form with: (HTML5AccessibilityCheck new
			 accept: 'e086e5' at: 'input' because: 'A test.';
			 yourself)
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testAssertionNamesTheElements [

	self should: [ self assertAccessible: self form ] raise: TestResult failure withExceptionDo: [ :failure |
			#( 'form > input' '<input name="mail">' 'It has no name.' 'e086e5' '1 fault' ) do: [ :each |
				self assert: (failure messageText includesSubstring: each) description: each ] ]
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testAssertionNeedsTheSheets [
	"A test must not pass without a word when only a missing sheet can take the fault away."

	| page |
	page := HTML5Parser parseFragment: '<link rel=stylesheet href=a.css><input class=trap>' in: 'body'.
	self should: [ self assertAccessible: page ] raise: TestResult failure withExceptionDo: [ :failure |
			#( '0 faults' '1 doubt' 'e086e5' 'I did not read the style sheet a.css' 'at:putSheet:' ) do: [ :each |
				self assert: (failure messageText includesSubstring: each) description: each ] ].
	self assertAccessible: page with: (HTML5AccessibilityCheck new
			 at: 'a.css' putSheet: '.trap { display: none }';
			 yourself).
	self assertAccessible: page with: (HTML5AccessibilityCheck new
			 accept: 'e086e5' at: '.trap' because: 'A test.';
			 yourself)
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testContentThatStoppedTheCheck [
	"I do not look at the type in an attr(), so a wrong one or an escaped sign in it cannot stop me. An attr() without a name gives no text."

	self assertOutcomes: #( '<style>button::before{content:attr(data-n type(\<bad\>), "Save")}</style><button data-n="42"></button>'
		   #( #cannotTell ) '<style>button::before{content:attr(data-n type(<number>#), "Save")}</style><button data-n=","></button>'
		   #( #cannotTell ) '<style>button::before{content:"var(--x)" attr()}</style><button></button>'
		   #( #failed ) )
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testDoubtForContents [
	"Only a browser knows the number of a counter, the marks for a quotation and the values of env(). I do not compute an attr() with a type. A value that is wrong gives no name."

	self assertOutcomes:
		#( '<style>button{counter-reset:section 9}button::before{content:counter(section)}</style><button></button>'
		   #( #cannotTell ) '<style>button::before{content:open-quote}</style><button></button>'
		   #( #cannotTell ) '<style>button::before{content:env(a)}</style><button></button>'
		   #( #cannotTell ) '<style>button::before{content:counter(section, none)}</style><button></button>'
		   #( #failed ) '<style>button::before{content:counter(section) / ""}</style><button></button>'
		   #( #failed ) '<style>button::before{content:counters(n) "Save"}</style><button></button>'
		   #( #failed ) '<style>button::before{content:bogus-gradient(red,blue) / "Save"}</style><button></button>'
		   #( #failed ) '<style>button::before{content:attr(data-score type(<number>), "Save")}</style><button data-score=bad></button><button data-score=42></button><button></button>'
		   #( #cannotTell #cannotTell #cannotTell ) '<style>button::before{--label:"Save";content:attr(data-n type(<string>))}</style><button data-n="var(--label)"></button>'
		   #( #cannotTell ) )
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testDoubtForLongSelectors [
	"A rule that is not for this screen, or not for the element, changes nothing."

	| nested |
	nested := String streamContents: [ :stream |
			          20 timesRepeat: [ stream nextPutAll: '&&{' ].
			          stream nextPutAll: 'display:none'.
			          21 timesRepeat: [ stream nextPut: $} ] ].
	self assertOutcomes: {
			('<style>button\{{1}</style><button></button>' format: { nested }).
			#( #cannotTell ).
			('<style>@media print\{button\{{1}\}</style><button></button>' format: { nested }).
			#( #failed ).
			('<style>.other\{{1}</style><button></button><button class=other></button>' format: { nested }).
			#( #failed #cannotTell ) }
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testDoubtForNegatedSelectors [
	"A rule that finds perhaps too many elements finds perhaps too few in a :not(), also one rule deeper."

	#( '&{button:not(&){' '&{&{button:not(&){' 'button:not(&){' '&{:nth-child(1 of :not(&)){' '&{&:not(.a){button:not(&){' ) do: [
			:rules |
			self assertOutcomes: {
					('<style>.{1}\{{2}display:none</style><button></button>' format: {
							 (String new: 10001 withAll: $x).
							 rules }).
					#( #cannotTell ) } ].
	self assertOutcomes: #( '<style>.xxx{&{button:not(&){display:none}}}</style><button></button>'
		   #( #inapplicable ) )
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testDoubtOfAttributes [
	"Each attribute of an element has a fault of its own."

	| results |
	results := (HTML5AccessibilityCheck new
		            rules: { HTML5AriaAttributeAllowedRule };
		            check: (HTML5Parser parse:
					             '<style>button::before{content:counter(a)}</style><button aria-checked=true aria-level=1 aria-label=Go></button>'))
		           results.
	self assert: (results collect: [ :each | each attribute -> each outcome ] as: Array) equals: {
			('aria-checked' -> #failed).
			('aria-level' -> #failed).
			('aria-label' -> #passed) }
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testDoubtOfTheReason [
	"The words of the reason can differ with what I cannot compute. The fault is the same, unless the unknown text can have the words that a person sees."

	#( 'counter(section)' 'Save' #failed 'counter(section, decimal)' 'Save' #failed 'counters(section, ".")' 'Save' #failed 'counter(section)'
	   'Delete 9' #cannotTell 'counter(section)' 'Save 9' #failed '"Now " counter(section)' 'Now Delete 9' #failed 'counters(section, ".") " x"'
	   'Delete 1.9 x' #cannotTell 'counters(section, "Save")' 'Save' #cannotTell 'counter(section, names)' 'Save' #cannotTell
	   'open-quote' 'Save' #cannotTell 'env(a)' 'Save' #cannotTell '"9"' 'Save' #failed 'counter(section)' 'Delete' #passed )
		groupsOf: 3
		atATimeDo: [ :content :label :expected |
				| page results |
				page := '<style>#lab\{counter-reset:section 9\}#lab::after\{content:{1}\}</style><span id=lab>Delete </span><button aria-labelledby=lab>{2}</button>'
					        format: {
							        content.
							        label }.
				results := (HTML5AccessibilityCheck new
					            rules: { HTML5VisibleLabelRule };
					            check: (HTML5Parser parse: page)) results.
				self
					assert: {
							content.
							label.
							results first outcome }
					equals: {
							content.
							label.
							expected } ]
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testDoubtOnlyWhereItMatters [
	"What I cannot compute makes a doubt only of the faults that it can change. The order of the elements does not count."

	| long |
	long := String streamContents: [ :stream |
			        stream nextPutAll: '--v18:"Save";'.
			        0 to: 17 do: [ :each |
					        stream nextPutAll: ('--v{1}:var(--v{2}) var(--v{2});' format: {
								         each.
								         (each + 1) }) ].
			        stream nextPutAll: 'content:var(--v0)' ].
	self assertOutcomes: {
			('<style>#big::before\{{1}\}</style><button id=big>OK</button><button></button>' format: { long }).
			#( #passed #failed ).
			('<style>#big::before\{{1}\}</style><button></button><button id=big>OK</button>' format: { long }).
			#( #failed #passed ).
			('<style>#big::before\{{1}\}</style><button></button><button id=big></button>' format: { long }).
			#( #failed #cannotTell ) }
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testDoubts [
	"A doubt is no fault, so a test passes, but the report says it."

	| page report |
	page := HTML5Parser parseFragment: '<link rel=stylesheet href=a.css><button aria-label="Number 5">No. 5</button>' in: 'body'.
	report := page accessibilityReport.
	self assertAccessible: page.
	self assert: (report doubts collect: [ :each | each rule ]) equals: { HTML5VisibleLabelRule }.
	self assert: report unreadSheets equals: #( 'a.css' ).
	self assert: (report text includesSubstring: 'I did not read the style sheet a.css')
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testIgnoreUnreadSheets [

	| page report |
	page := HTML5Parser parseFragment: '<link rel=stylesheet href=a.css><input class=trap>' in: 'body'.
	report := HTML5AccessibilityCheck new
		          ignoreUnreadSheets;
		          check: page.
	self assert: report faults size equals: 1.
	self assertEmpty: report doubts.
	self assert: report unreadSheets equals: #( 'a.css' )
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testItemsOutsideOfHTML [
	"The parent of an item can be an element of SVG or MathML. That is no list, so the item keeps its role."

	#( '<math><mi><li>One</math>' '<svg><foreignObject><li>One</svg>' '<svg><desc><li>One</svg>' ) do: [ :text |
			| page |
			page := HTML5Parser parse: text.
			self assert: text -> ((HTML5AccessibilityTree on: page) at: (page firstElementNamed: 'li')) role equals: text -> 'listitem'.
			self denyEmpty: page accessibilityReport results ]
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testLabelWithoutSheets [
	"Without the sheet, other words in the name are a fault that waits for it. Somebody who says that it hides nothing does not say that its font shows no picture."

	| page report |
	page := HTML5Parser parseFragment: '<link rel=stylesheet href=a.css><button aria-label=Find>search</button>' in: 'body'.
	self assert: (page accessibilityReport doubtsForSheets collect: [ :each | each rule ]) equals: { HTML5VisibleLabelRule }.
	report := HTML5AccessibilityCheck new
		          ignoreUnreadSheets;
		          check: page.
	self assert: (report doubts collect: [ :each | each rule ]) equals: { HTML5VisibleLabelRule }.
	self assertEmpty: report faults , report doubtsForSheets
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testNothing [
	"An empty page is not a page without faults: it has no title and no language."

	self assert: ((HTML5Parser parse: '') accessibilityFaults collect: [ :each | each rule ] as: Set) equals: {
			HTML5PageTitleRule.
			HTML5PageLanguageRule } asSet.
	self assertEmpty: (HTML5Parser parseFragment: '' in: 'body') accessibilityFaults
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testPartOfAPage [
	"I look only into the element that I get, but its labels can be elsewhere in it."

	| page |
	page := HTML5Parser parse: '<img src=a.png><p><img src=b.png></p>'.
	self assert: (page firstElementNamed: 'p') accessibilityFaults size equals: 1
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testResultsForElement [

	| form input results |
	form := self form.
	input := (form elementsNamed: 'input') first.
	results := form accessibilityReport resultsFor: input.
	self assert: (results collect: [ :each | each rule ] as: Set) equals: HTML5AccessibilityRule allRules asSet.
	self assert: (results select: [ :each | each isPassed ] thenCollect: [ :each | each rule ]) equals: { HTML5FormFieldNameRule }.
	self assert: (results count: [ :each | each isInapplicable ]) equals: results size - 1.
	results do: [ :each | self assert: each element identicalTo: input ]
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testRules [

	| check |
	check := HTML5AccessibilityCheck new.
	check withoutRule: 'e086e5'.
	self assert: check rules size equals: HTML5AccessibilityRule allRules size - 1.
	self assertEmpty: (check check: self form) faults.
	check rules: { HTML5FormFieldNameRule }.
	self assert: (check check: self form) results size equals: 2
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testSeasidePage [
	"The second field has a text before it, but no label."

	| page |
	page := HTML5Parser parse: self seasidePage.
	self assert: (page accessibilityFaults collect: [ :each | each selector ]) equals: #( '#phone' ).
	self
		should: [ self assertAccessible: page ]
		raise: TestResult failure
		whoseDescriptionIncludes: '#phone is <input id="phone" name="2" type="text">'
		description: 'The failure names the element.'.
	self assertAccessible: (HTML5Parser parse: (self seasidePage copyReplaceAll: 'Phone<' with: '<label for="phone">Phone</label><'))
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testSheet [
	"Only the sheet says that nobody sees the field. Without its text I cannot tell."

	| page check report |
	page := HTML5Parser parseFragment: '<link rel=stylesheet href=a.css><input class=trap>' in: 'body'.
	report := page accessibilityReport.
	self assertEmpty: report faults.
	self deny: report hasFaults.
	self assert: (report doubts collect: [ :each | each rule ]) equals: { HTML5FormFieldNameRule }.
	self assert: report doubts first reason equals: 'It has no name. A style sheet that I did not read can change this.'.
	self assert: report doubtsForSheets equals: report doubts.
	self assert: (report text includesSubstring: 'ignoreUnreadSheets').
	check := HTML5AccessibilityCheck new.
	check at: 'a.css' putSheet: '.trap { display: none }'.
	report := check check: page.
	self assertEmpty: report faults , report doubts.
	self assertEmpty: report unreadSheets.
	self deny: (report text includesSubstring: 'ignoreUnreadSheets').
	check at: 'a.css' putSheet: '.trap { color: red }'.
	self assert: (check check: page) faults size equals: 1
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testSheetForTheTurnedScreen [
	"The sheet that is missing counts only on an upright screen, and there it can take the rotation away."

	| page check report |
	page := HTML5Parser parse:
		        '<html lang=en><title>A</title><style>@media (orientation:portrait){html{transform:rotate(90deg)}}</style><link rel=stylesheet href=a.css media="(orientation:portrait)"><p>Text'.
	report := page accessibilityReport.
	self assertEmpty: report faults.
	self assert: (report doubtsForSheets collect: [ :each | each rule ]) equals: { HTML5OrientationRule }.
	self assert: report unreadSheets equals: #( 'a.css' ).
	check := HTML5AccessibilityCheck new.
	check at: 'a.css' putSheet: 'html { transform: none }'.
	self assertEmpty: (check check: page) faults.
	check at: 'a.css' putSheet: 'html { color: red }'.
	report := check check: page.
	self assert: (report faults collect: [ :each | each rule ]) equals: { HTML5OrientationRule }.
	self assertEmpty: report unreadSheets
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testSignsInTheName [
	"No sign of a page is one of mine for a text that I cannot compute."

	#( '&#xFFFC;' '&#xFFFD;' '&#xFFFF;' '&#xFFFE;' '&#xE000;' '&#x10FFFF;' '&#x110000;' '&#x110001;' ) do: [ :sign |
			| results |
			results := (HTML5AccessibilityCheck new
				            rules: { HTML5VisibleLabelRule };
				            check: (HTML5Parser parse: ('<button aria-label="Delete {1}">Save 9</button>' format: { sign }))) results.
			self assert: sign -> (results collect: [ :each | each outcome ] as: Array) equals: sign -> #( #failed ) ]
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testSpaceWithoutSheets [
	"A sheet can change the size of a font, but not one that a style attribute fixes. A space that is too small is a fault that waits for the sheet."

	#( 'font-size: 20px !important; letter-spacing: 1px !important' #( #cannotTell true #failed ) 'letter-spacing: 1px !important'
	   #( #cannotTell true #cannotTell ) 'letter-spacing: 3px !important' #( #cannotTell false #cannotTell )
	   'font-size: 20px !important; letter-spacing: 3px !important' #( #passed false #passed ) 'letter-spacing: 0.05em !important'
	   #( #cannotTell true #failed ) 'letter-spacing: 1em !important' #( #passed false #passed ) ) pairsDo: [ :style :expected |
			| page check first second |
			page := HTML5Parser parse: ('<link rel=stylesheet href=a.css><p style="{1}">Test' format: { style }).
			check := HTML5AccessibilityCheck new.
			check rules: { HTML5LetterSpacingRule }.
			first := (check check: page) results first.
			check ignoreUnreadSheets.
			second := (check check: page) results first.
			self
				assert: style -> {
						first outcome.
						first waitsForSheet.
						second outcome }
				equals: style -> expected ]
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testTextOfManyFaults [

	| text |
	text := (HTML5Parser
		         parseFragment: (String streamContents: [ :stream | 300 timesRepeat: [ stream << '<img src=a>' ] ])
		         in: 'body') accessibilityReport text.
	self assert: (text beginsWith: '300 faults').
	self assert: (text includesSubstring: 'and more').
	self assert: text lines size < 500
]

{ #category : 'tests' }
HTML5AccessibilityCheckTest >> testTooLongStyles [
	"Variables in variables, and rules in rules, can make a text that nobody can compute. It can be the name of the button, or hide it. So a fault is a doubt."

	| variables rules |
	variables := String streamContents: [ :stream |
			             0 to: 40 do: [ :each |
					             stream nextPutAll: ('--v{1}:var(--v{2}) var(--v{2});' format: {
								              each.
								              (each + 1) }) ] ].
	rules := String streamContents: [ :stream |
			         stream nextPutAll: 'button{'.
			         40 timesRepeat: [ stream nextPutAll: '&&{' ].
			         stream nextPutAll: 'display:none' ].
	{
		('button::before\{{1}--v41:"Save";content:var(--v0)\}' format: { variables }).
		rules.
		('button\{{1}--v41:none;display:var(--v0)\}' format: { variables }) }
		with: #( #cannotTell #cannotTell #failed )
		do: [ :style :expected |
				| result |
				result := (HTML5AccessibilityCheck new
					           rules: { HTML5ButtonNameRule };
					           check: (HTML5Parser parse: ('<style>{1}</style><button></button>' format: { style }))) results first.
				self assert: style -> result outcome equals: style -> expected.
				self deny: result waitsForSheet ]
]
