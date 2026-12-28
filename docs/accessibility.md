# Accessibility

Some people hear a page, because they do not see it, and some use it with a
keyboard only. A page can shut them out: a picture without a text says nothing, and a
field without a label does not say what to write in it. This package looks for such
faults in a page. It answers each one with its element, the rule, and what to change.

> [!WARNING]
> A page without found faults is not proven to be accessible. A program sees only
> some of the faults. It cannot tell whether a text says the right thing, or whether
> a person can use the page. Look at the page yourself, with a keyboard and a screen
> reader, and ask people who need them.

- [A first check](#a-first-check)
- [A page in a test](#a-page-in-a-test)
- [A page made with Seaside](#a-page-made-with-seaside)
- [Faults that you know](#faults-that-you-know)
- [When the page alone cannot tell](#when-the-page-alone-cannot-tell)
- [Style sheets](#style-sheets)
- [Roles and names](#roles-and-names)
- [In the inspector](#in-the-inspector)
- [The rules](#the-rules)
- [The rules that are left out](#the-rules-that-are-left-out)
- [axe-core](#axe-core)

The package is `HTML5-Accessibility`. The group `Accessibility` loads it with the
parser and the selectors. The group `Core` does not load it. It is written in Pharo
only.

## A first check

```smalltalk
| page report fault |
page := HTML5Parser parse: '<html lang=en><title>Shop</title>
	<h1>Cart</h1><img src=cart.png>
	<form><label for=mail>Mail</label><input id=mail><input id=phone></form>'.
report := page accessibilityReport.
report faults size. "2"
fault := report faults first.
fault selector. "'#phone'"
fault element. "<input id=""phone"">"
fault rule title. "'Form field has non-empty accessible name'"
fault reason. "'It has no name.'"
fault criteria. "#('4.1.2')"
```

`report text` has all of it, to read or to write into a log:

```
2 faults
e086e5 Form field has non-empty accessible name (WCAG 4.1.2)
	#phone is <input id="phone">
	It has no name.
	Add a label element for the field. When there is no place for one, use the attribute aria-label.
23a2a8 Image has non-empty accessible name (WCAG 1.1.1)
	img is <img src="cart.png">
	It has no name.
	Say with the attribute alt what the picture shows. When it is only there to look nice, write alt="".
```

The first word is the id of a rule of the W3C, and the numbers are those of the
[WCAG](https://www.w3.org/TR/WCAG22/), the guidelines that laws refer to. The second
line has a [selector](selectors.md) that finds the element.

For each rule and each element, the answer is one of four:

| Answer | It means | In the report |
| --- | --- | --- |
| passed | the element follows the rule | `passes` |
| failed | the element breaks the rule | `faults` |
| does not apply | the rule is not about this element | `resultsFor: anElement` |
| cannot tell | a person must look, see [below](#when-the-page-alone-cannot-tell) | `doubts` |

A fragment or an element also understands `accessibilityReport`. The rules about a
whole page, such as the one for its title, do not apply to a fragment. The page is
not changed.

## A page in a test

The trait `THTML5AccessibilityAssertion` gives a test case the message
`assertAccessible:`. When somebody takes a label away, the test fails, and its text
is the one above.

```st
TestCase << #ShopPageTest
	traits: { THTML5AccessibilityAssertion };
	package: 'Shop-Tests'

ShopPageTest >> testCart
	self assertAccessible: (HTML5Parser parse: self cartPage)
```

`cartPage` answers the HTML of the page. It can come from a file, or from the
application. Teapot, for example, answers it through its own port:

```st
ShopPageTest >> cartPage
	^ (ZnClient new get: 'http://localhost:1701/cart')
```

Check the HTML that a browser gets, and not a template or a part of it. A label can
be in another part.

## A page made with Seaside

[Seaside](https://github.com/SeasideSt/Seaside) writes HTML from Pharo code. A test
needs no server: an application answers a request with a string. This component has a
fault. The text "Phone" stands before a field, but nothing says that it is its
label.

```st
WAComponent << #ShopSignUp
	slots: { #mail . #phone };
	package: 'Shop'

ShopSignUp >> updateRoot: aRoot
	super updateRoot: aRoot.
	aRoot title: 'Sign up'.
	aRoot htmlAttributes at: 'lang' put: 'en'

ShopSignUp >> renderContentOn: html
	html heading: 'Sign up'.
	html form: [
		html label for: 'mail'; with: 'Mail'.
		html textInput id: 'mail'; on: #mail of: self.
		html text: 'Phone'.
		html textInput id: 'phone'; on: #phone of: self.
		html submitButton on: #save of: self ]
```

The slots need their accessors, and `save` does what the shop needs. The test:

```st
TestCase << #ShopSignUpTest
	traits: { THTML5AccessibilityAssertion };
	package: 'Shop-Tests'

ShopSignUpTest >> pageOf: aComponentClass
	"Answer the HTML that a browser gets, without a server."
	| application context |
	application := WAApplication new.
	application configuration addParent: WARenderLoopConfiguration instance.
	application preferenceAt: #rootClass put: aComponentClass.
	context := WARequestContext
		request: (WARequest method: 'GET' uri: '/')
		response: WABufferedResponse new
		codec: (GRCodec forEncoding: 'utf-8').
	[ application handle: context ] on: WAResponseNotification do: [ :done | done return ].
	^ context response contents

ShopSignUpTest >> testSignUp
	self assertAccessible: (HTML5Parser parse: (self pageOf: ShopSignUp))
```

The test fails with this text:

```
1 fault
e086e5 Form field has non-empty accessible name (WCAG 4.1.2)
	#phone is <input id="phone" name="2" type="text">
	It has no name.
	Add a label element for the field. When there is no place for one, use the attribute aria-label.
```

`html label for: 'phone'; with: 'Phone'` in the place of `html text: 'Phone'` repairs
it. We ran this example with Seaside 3.6.0. This library does not depend on Seaside.
The page of this component is also in the tests of this package.

[ARIA](https://github.com/pdebruic/ARIA) by Paul DeBruicker helps to write the
attributes of WAI-ARIA in Seaside. It does not check a page. Use both together: ARIA
to write the attributes, and this package to see that they are right.

## Faults that you know

An old page can have faults that you cannot repair today. Accept them with a reason,
and the test fails only for new ones:

```smalltalk
| page check report |
page := HTML5Parser parse: '<html lang=en><title>Shop</title>
	<form class=old><input name=q></form><input name=mail>'.
check := HTML5AccessibilityCheck new
	accept: 'e086e5' at: 'form.old input' because: 'The old form goes away in spring.';
	yourself.
report := check check: page.
report faults size. "1"
report acceptedResults size. "1"
report unusedAcceptedFaults size. "0"
```

`accept:at:because:` takes the id of the rule and a [selector](selectors.md).
`unusedAcceptedFaults` has those that no element needs any more, and the text of a
report names them. Take them out then.

In a test, `assertAccessible:with:` takes such a check. Or define
`accessibilityCheck` in the test class, for all its tests.

`withoutRule: 'e086e5'` leaves a rule out for the whole page. `rules:` takes the
classes of the rules to use, and `HTML5AccessibilityRule allRules` has all of them.

## When the page alone cannot tell

A doubt does not let a test fail, except the first one of this list. `report doubts`
has the doubts, and the text of a report names them. These are the cases:

- **A style sheet that the check does not have.** It can hide the element with the
  fault. [Style sheets](#style-sheets) says what to do.
- **Styles that are too long.** Variables in variables, or rules in rules, can make a
  text that no program can compute. The check stops at 100,000 signs for the text of
  variables, and at 10,000 for what the rules around add to a selector.
- **A text that the check does not compute.** The property `content` can add the number
  of a counter, the marks for a quotation, a value of `env()`, or an `attr()` with a
  type.
- **New words of ARIA.** A role or an attribute is only in the draft of WAI-ARIA 1.3.
  Some browsers know it already.
- **Elements that a script defines**, such as `my-list`. The script can give them a
  role. The same is true for an attribute `aria-controls` that names nothing while a
  `combobox` is closed.
- **Lists, menus and tables with other things in them.** Browsers do not agree about
  a box without a role between the items, or a line between the items of a menu.
- **The words of a label.** The name of a button must have the words that a person
  sees on it. A person must compare them when there is an abbreviation, or when the
  language writes no spaces. The same is true when you send `ignoreUnreadSheets`,
  because the font of a sheet can show a picture in the place of a word.
- **A size that the page does not say**, such as the size of the letters for the
  distance of the letters, or a rotation that is computed. A missing sheet can change
  the size of the letters, unless a `style` attribute sets it with `!important`.
- **Tables that have only a part of their rows or columns**, with `aria-rowcount`,
  `aria-colcount` or `aria-busy`.
- **An `object` with an unknown type.**

For styles that it cannot compute, the check looks at the page two more times. Once
these styles hide as much as they can, and once they show as much as they can. Only a
fault that is not there each time becomes a doubt. The others stay faults.

## Style sheets

A style sheet can hide an element, and then most rules do not look at it. The package
reads the `style` elements and the `style` attributes of the page. It loads nothing,
so give it the other sheets:

```smalltalk
| page check |
page := HTML5Parser parse: '<html lang=en><title>Shop</title><link rel=stylesheet href=/shop.css>
	<img class=old src=a.png>'.
page accessibilityReport faults size. "0"
page accessibilityReport doubts size. "1"
page accessibilityReport unreadSheets. "#('/shop.css')"
check := HTML5AccessibilityCheck new at: '/shop.css' putSheet: '.old { display: none }'; yourself.
(check check: page) doubts size. "0"
check := HTML5AccessibilityCheck new at: '/shop.css' putSheet: '.old { color: red }'; yourself.
(check check: page) faults size. "1"
```

The address is the one that the page writes. The report names the sheets that are
missing. That can also be a sheet that another one takes in with `@import`: give it in
the same way. When the page has styles for a screen that a person turns, the report
also names the sheets that count only there.

While a sheet is missing, a fault that the sheet can change is a doubt.
`assertAccessible:` fails for such a doubt too, so that a test does not pass without
the sheet. When you know that the sheets hide nothing, show nothing and add no text,
send `ignoreUnreadSheets` to the check. The doubts are faults then.

An element without a fault can have one with the sheet, because a sheet can also hide
the text of a button. So give the sheets when you have them.

What it reads of the sheets:

- The properties that hide an element, turn it, or set the distance of letters, words
  and lines, and the text of `::before` and `::after`. It has no layout, so it does
  not know the place, the size or the colour of an element.
- `@media`, for a screen of 1280 by 720 pixels, and `@layer`, also with layers in a
  layer. The words `revert` and `revert-layer` go back to a weaker rule.
- `@supports`, and `supports()` of an `@import`. The check knows the values of
  `display`, `visibility`, `opacity`, `content`, `letter-spacing` and `word-spacing`,
  so `(display: bogus)` and `(letter-spacing: 1s)` are false. In a calculation such as
  `calc()` it looks at the units at most. It takes it that a browser supports the other
  properties, with every value.
- Variables (`var()`) only in `display`, `visibility`, `opacity` and `content`. A
  pseudo-element such as `::before` can have its own.
- `attr()` only in `content`, with the name of an attribute and a text for when it is
  missing. For a picture in `content`, such as `linear-gradient()`, the check knows the
  name of the function and does not look at its arguments.

### Limits of the styles

Few pages have the styles of this list. For them the check mostly answers "cannot
tell", but the answer can also be wrong:

- An `attr()` with a type, such as `attr(data-n type(<number>))` or `attr(data-n px)`.
  [CSS Values 5](https://www.w3.org/TR/css-values-5/#attr-notation) has them, and some
  browsers do not know them yet. The check does not compute them, and does not see when
  they are wrong.
- A counter in the text of a label. The check does not count. It only knows that the
  words with a digit can come from the counter, and not in which place.
- A `:not()` in nested rules, when the selectors around it are too long.
- Two or more rules with selectors that are too long, when they give one element
  different values for the same property.

[CSSParser](https://github.com/pharo-contributions/CSSParser) reads whole sheets. We
tried it, and wrote a small reader instead. CSSParser drops what follows an `@layer`,
takes a media query for a list of words, does not read a rule inside a rule, and has
its own tree of HTML.

**It runs no script.** When scripts build the page in the browser, save the page as
the browser shows it, and check that file.

## Roles and names

A screen reader says a role and a name for an element, such as "Search, button". The
rules need both, and you can ask for them:

```smalltalk
| page tree button field |
page := HTML5Parser parse: '<button><img src=a.png alt=Search></button>
	<label>Amount <input type=number></label>'.
tree := HTML5AccessibilityTree on: page.
button := tree at: (page firstElementNamed: 'button').
button role. "'button'"
button name. "'Search'"
field := tree at: (page firstElementNamed: 'input').
field role. "'spinbutton'"
field name. "'Amount'"
```

The roles come from the tables of [WAI-ARIA 1.2](https://www.w3.org/TR/wai-aria-1.2/),
[HTML-AAM](https://www.w3.org/TR/html-aam-1.0/),
[SVG-AAM](https://www.w3.org/TR/svg-aam-1.0/),
[Graphics-ARIA](https://www.w3.org/TR/graphics-aria-1.0/) and
[DPUB-ARIA](https://www.w3.org/TR/dpub-aria-1.1/). The names follow
[Accessible Name and Description Computation 1.2](https://www.w3.org/TR/accname-1.2/).

## In the inspector

Inspect a page, a fragment or an element, and open the pane *Accessibility*. It has
the faults and the doubts, with the rule, the element and what to change. A double
click opens a result, and its pane *Element* shows the element in the tree of the
page. The pane is in the package `HTML5-Accessibility-Inspector`.

## The rules

The rules are [ACT rules](https://www.w3.org/WAI/standards-guidelines/act/rules/) of
the W3C, the Accessibility Conformance Testing. Each one says exactly which elements
it is about, and what must be true. The W3C publishes test cases for them. Some rules
have its approval, and others are proposals.

This package has 35 of the 87 rules that have test cases. The W3C has 556 test cases
for these 35 rules, and for each of them the package answers what the W3C expects. The
tests check it.

The class of a rule is a subclass of `HTML5AccessibilityRule`, and its comment
explains it. A rule with "WAI-ARIA" in the last column is about the right use of
ARIA. Such a fault breaks that standard, and not always the WCAG.

| Rule | What must be true | Standard |
| --- | --- | --- |
| [5f99a7](https://www.w3.org/WAI/standards-guidelines/act/rules/5f99a7/) | ARIA attribute is defined in WAI-ARIA | WAI-ARIA |
| [kb1m8s](https://www.w3.org/WAI/standards-guidelines/act/rules/kb1m8s/) | ARIA global properties not used where prohibited | WAI-ARIA |
| [ff89c9](https://www.w3.org/WAI/standards-guidelines/act/rules/ff89c9/) | ARIA required context role | WCAG 1.3.1 |
| [bc4a75](https://www.w3.org/WAI/standards-guidelines/act/rules/bc4a75/) | ARIA required owned elements | WCAG 1.3.1 |
| [6a7281](https://www.w3.org/WAI/standards-guidelines/act/rules/6a7281/) | ARIA state or property has valid value | WAI-ARIA |
| [5c01ea](https://www.w3.org/WAI/standards-guidelines/act/rules/5c01ea/) | ARIA state or property is permitted | WAI-ARIA |
| [73f2c2](https://www.w3.org/WAI/standards-guidelines/act/rules/73f2c2/) | Autocomplete attribute has valid value | WCAG 1.3.5 |
| [97a4e1](https://www.w3.org/WAI/standards-guidelines/act/rules/97a4e1/) | Button has non-empty accessible name | WCAG 4.1.2 |
| [46ca7f](https://www.w3.org/WAI/standards-guidelines/act/rules/46ca7f/) | Element marked as decorative is not exposed | WAI-ARIA |
| [de46e4](https://www.w3.org/WAI/standards-guidelines/act/rules/de46e4/) | Element with lang attribute has valid language tag | WCAG 3.1.2 |
| [307n5z](https://www.w3.org/WAI/standards-guidelines/act/rules/307n5z/) | Element with presentational children has no focusable content | WCAG 4.1.2 |
| [4e8ab6](https://www.w3.org/WAI/standards-guidelines/act/rules/4e8ab6/) | Element with role attribute has required states and properties | WAI-ARIA |
| [e086e5](https://www.w3.org/WAI/standards-guidelines/act/rules/e086e5/) | Form field has non-empty accessible name | WCAG 4.1.2 |
| [a25f45](https://www.w3.org/WAI/standards-guidelines/act/rules/a25f45/) | Headers attribute specified on a cell refers to cells in the same table element | WCAG 1.3.1 |
| [ffd0e9](https://www.w3.org/WAI/standards-guidelines/act/rules/ffd0e9/) | Heading has non-empty accessible name | WAI-ARIA |
| [b5c3f8](https://www.w3.org/WAI/standards-guidelines/act/rules/b5c3f8/) | HTML page has lang attribute | WCAG 3.1.1 |
| [2779a5](https://www.w3.org/WAI/standards-guidelines/act/rules/2779a5/) | HTML page has non-empty title | WCAG 2.4.2 |
| [bf051a](https://www.w3.org/WAI/standards-guidelines/act/rules/bf051a/) | HTML page lang attribute has valid language tag | WCAG 3.1.1 |
| [cae760](https://www.w3.org/WAI/standards-guidelines/act/rules/cae760/) | Iframe element has non-empty accessible name | WCAG 4.1.2 |
| [59796f](https://www.w3.org/WAI/standards-guidelines/act/rules/59796f/) | Image button has non-empty accessible name | WCAG 1.1.1, 4.1.2 |
| [23a2a8](https://www.w3.org/WAI/standards-guidelines/act/rules/23a2a8/) | Image has non-empty accessible name | WCAG 1.1.1 |
| [24afc2](https://www.w3.org/WAI/standards-guidelines/act/rules/24afc2/) | Important letter spacing in style attributes is wide enough | WCAG 1.4.12 |
| [9e45ec](https://www.w3.org/WAI/standards-guidelines/act/rules/9e45ec/) | Important word spacing in style attributes is wide enough | WCAG 1.4.12 |
| [c487ae](https://www.w3.org/WAI/standards-guidelines/act/rules/c487ae/) | Link has non-empty accessible name | WCAG 2.4.4, 2.4.9, 4.1.2 |
| [m6b1q3](https://www.w3.org/WAI/standards-guidelines/act/rules/m6b1q3/) | Menuitem has non-empty accessible name | WCAG 4.1.2 |
| [bc659a](https://www.w3.org/WAI/standards-guidelines/act/rules/bc659a/) | Meta element has no refresh delay | WCAG 2.2.1, 2.2.4, 3.2.5 |
| [bisz58](https://www.w3.org/WAI/standards-guidelines/act/rules/bisz58/) | Meta element has no refresh delay (no exception) | WCAG 2.2.4, 3.2.5 |
| [b4f0c3](https://www.w3.org/WAI/standards-guidelines/act/rules/b4f0c3/) | Meta viewport allows for zoom | WCAG 1.4.4 |
| [8fc3b6](https://www.w3.org/WAI/standards-guidelines/act/rules/8fc3b6/) | Object element rendering non-text content has non-empty accessible name | WCAG 1.1.1 |
| [b33eff](https://www.w3.org/WAI/standards-guidelines/act/rules/b33eff/) | Orientation of the page is not restricted using CSS transforms | WCAG 1.3.4 |
| [674b10](https://www.w3.org/WAI/standards-guidelines/act/rules/674b10/) | Role attribute has valid value | WAI-ARIA |
| [2t702h](https://www.w3.org/WAI/standards-guidelines/act/rules/2t702h/) | Summary element has non-empty accessible name | WCAG 4.1.2 |
| [7d6734](https://www.w3.org/WAI/standards-guidelines/act/rules/7d6734/) | SVG element with explicit role has non-empty accessible name | WCAG 1.1.1 |
| [d0f69e](https://www.w3.org/WAI/standards-guidelines/act/rules/d0f69e/) | Table header cell has assigned cells | WCAG 1.3.1 |
| [2ee8b8](https://www.w3.org/WAI/standards-guidelines/act/rules/2ee8b8/) | Visible label is part of accessible name | WCAG 2.5.3 |

Some answers that can surprise:

- A `ul`, an `ol` or a `menu` with other elements but no item is a fault of bc4a75. A
  plain `dl` is not checked, because its role has no items in ARIA 1.2.
- `<input type=checkbox role=switch>` has its state from HTML, and needs no
  `aria-checked`.
- A rule about the whole page looks at documents only, and not at fragments.

## The rules that are left out

These rules have test cases too. The package does not have them, because the page
alone does not say the answer.

| Rule | What must be true | Why it is left out |
| --- | --- | --- |
| [1a02b0](https://www.w3.org/WAI/standards-guidelines/act/rules/1a02b0/) | Audio and visuals of video element have transcript | It needs the sound or the video. |
| [e7aa44](https://www.w3.org/WAI/standards-guidelines/act/rules/e7aa44/) | Audio element content has text alternative | It needs the sound or the video. |
| [2eb176](https://www.w3.org/WAI/standards-guidelines/act/rules/2eb176/) | Audio element content has transcript | It needs the sound or the video. |
| [afb423](https://www.w3.org/WAI/standards-guidelines/act/rules/afb423/) | Audio element content is media alternative for text | It needs the sound or the video. |
| [80f0bf](https://www.w3.org/WAI/standards-guidelines/act/rules/80f0bf/) | Audio or video element avoids automatically playing audio | It needs the sound or the video. |
| [4c31df](https://www.w3.org/WAI/standards-guidelines/act/rules/4c31df/) | Audio or video element that plays automatically has a control mechanism | It needs the sound or the video, and a script that can stop it. |
| [aaa1bf](https://www.w3.org/WAI/standards-guidelines/act/rules/aaa1bf/) | Audio or video element that plays automatically has no audio that lasts more than 3 seconds | It needs the sound or the video. |
| [3e12e1](https://www.w3.org/WAI/standards-guidelines/act/rules/3e12e1/) | Block of repeated content is collapsible | It must know which content is repeated on other pages of the site. |
| [cf77f2](https://www.w3.org/WAI/standards-guidelines/act/rules/cf77f2/) | Bypass Blocks of Repeated Content | It must know which content is repeated on other pages of the site. |
| [9bd38c](https://www.w3.org/WAI/standards-guidelines/act/rules/9bd38c/) | Content has alternative for visual reference | A person must read whether the text speaks of a shape, a colour or a place. |
| [7677a9](https://www.w3.org/WAI/standards-guidelines/act/rules/7677a9/) | Device motion based changes to the content can also be created from the user interface | It needs the scripts, and a device that somebody moves. |
| [c249d5](https://www.w3.org/WAI/standards-guidelines/act/rules/c249d5/) | Device motion based changes to the content can be disabled | It needs the scripts, and a device that somebody moves. |
| [b40fd1](https://www.w3.org/WAI/standards-guidelines/act/rules/b40fd1/) | Document has a landmark with non-repeated content | It must know which content is repeated on other pages of the site. |
| [ye5d6e](https://www.w3.org/WAI/standards-guidelines/act/rules/ye5d6e/) | Document has an instrument to move focus to non-repeated content | It must know which content is repeated on other pages of the site. |
| [047fe0](https://www.w3.org/WAI/standards-guidelines/act/rules/047fe0/) | Document has heading for non-repeated content | It must know which content is repeated on other pages of the site. |
| [oj04fd](https://www.w3.org/WAI/standards-guidelines/act/rules/oj04fd/) | Element in sequential focus order has visible focus | It needs the focus, and a picture of the element before and after. |
| [6cfa84](https://www.w3.org/WAI/standards-guidelines/act/rules/6cfa84/) | Element with aria-hidden has no content in sequential focus navigation | A script can send the focus away again. Without it, a passed test case looks the same as a failed one. |
| [36b590](https://www.w3.org/WAI/standards-guidelines/act/rules/36b590/) | Error message describes invalid form field value | A person must read whether the text says the right thing. |
| [80af7b](https://www.w3.org/WAI/standards-guidelines/act/rules/80af7b/) | Focusable element has no keyboard trap | It needs the keyboard, and scripts that catch its keys. |
| [ebe86a](https://www.w3.org/WAI/standards-guidelines/act/rules/ebe86a/) | Focusable element has no keyboard trap via non-standard navigation | It needs the keyboard, and scripts that catch its keys. |
| [a1b64e](https://www.w3.org/WAI/standards-guidelines/act/rules/a1b64e/) | Focusable element has no keyboard trap via standard navigation | It needs the keyboard, and scripts that catch its keys. |
| [cc0f0a](https://www.w3.org/WAI/standards-guidelines/act/rules/cc0f0a/) | Form field label is descriptive | A person must read whether the text says the right thing. |
| [b49b2e](https://www.w3.org/WAI/standards-guidelines/act/rules/b49b2e/) | Heading is descriptive | A person must read whether the text says the right thing. |
| [off6ek](https://www.w3.org/WAI/standards-guidelines/act/rules/off6ek/) | HTML element language subtag matches language | It must recognise the language of a text. |
| [0va7u6](https://www.w3.org/WAI/standards-guidelines/act/rules/0va7u6/) | HTML images contain no text | It needs the picture, and must read text in it. |
| [ucwvc8](https://www.w3.org/WAI/standards-guidelines/act/rules/ucwvc8/) | HTML page language subtag matches default language | It must recognise the language of a text. |
| [c4a8a4](https://www.w3.org/WAI/standards-guidelines/act/rules/c4a8a4/) | HTML page title is descriptive | A person must read whether the text says the right thing. |
| [4b1c6c](https://www.w3.org/WAI/standards-guidelines/act/rules/4b1c6c/) | Iframe elements with identical accessible names have equivalent purpose | It must compare the pages in the frames. |
| [akn7bn](https://www.w3.org/WAI/standards-guidelines/act/rules/akn7bn/) | Iframe with interactive elements is not excluded from tab-order | The page in a frame is most often another file. In a test case, a script changes the attribute that the rule reads. |
| [qt1vmo](https://www.w3.org/WAI/standards-guidelines/act/rules/qt1vmo/) | Image accessible name is descriptive | A person must read whether the text says the right thing. |
| [e88epe](https://www.w3.org/WAI/standards-guidelines/act/rules/e88epe/) | Image not in the accessibility tree is decorative | A person must see whether the picture says something. |
| [78fd32](https://www.w3.org/WAI/standards-guidelines/act/rules/78fd32/) | Important line height in style attributes is wide enough | It needs the layout, to know whether a line of text breaks. |
| [5effbb](https://www.w3.org/WAI/standards-guidelines/act/rules/5effbb/) | Link in context is descriptive | A person must read whether the text says the right thing. |
| [aizyf1](https://www.w3.org/WAI/standards-guidelines/act/rules/aizyf1/) | Link is descriptive | A person must read whether the text says the right thing. |
| [fd3a94](https://www.w3.org/WAI/standards-guidelines/act/rules/fd3a94/) | Links with identical accessible names and same context serve equivalent purpose | It must compare the pages behind the links. |
| [b20e66](https://www.w3.org/WAI/standards-guidelines/act/rules/b20e66/) | Links with identical accessible names have equivalent purpose | It must compare the pages behind the links. |
| [ffbc54](https://www.w3.org/WAI/standards-guidelines/act/rules/ffbc54/) | No keyboard shortcut uses only printable characters | It needs the scripts, which listen for the keys. |
| [0ssw9k](https://www.w3.org/WAI/standards-guidelines/act/rules/0ssw9k/) | Scrollable content can be reached with sequential focus navigation | It needs the layout. |
| [efbfc7](https://www.w3.org/WAI/standards-guidelines/act/rules/efbfc7/) | Text content that changes automatically can be paused, stopped or hidden | It needs the scripts, and time to pass. |
| [09o5cg](https://www.w3.org/WAI/standards-guidelines/act/rules/09o5cg/) | Text has enhanced contrast | It needs the colours on the screen. |
| [afw4f7](https://www.w3.org/WAI/standards-guidelines/act/rules/afw4f7/) | Text has minimum contrast | It needs the colours on the screen. |
| [eac66b](https://www.w3.org/WAI/standards-guidelines/act/rules/eac66b/) | Video element auditory content has accessible alternative | It needs the sound or the video. |
| [f51b46](https://www.w3.org/WAI/standards-guidelines/act/rules/f51b46/) | Video element auditory content has captions | It needs the sound or the video. |
| [ab4d13](https://www.w3.org/WAI/standards-guidelines/act/rules/ab4d13/) | Video element content is media alternative for text | It needs the sound or the video. |
| [c5a4ea](https://www.w3.org/WAI/standards-guidelines/act/rules/c5a4ea/) | Video element visual content has accessible alternative | It needs the sound or the video. |
| [1ea59c](https://www.w3.org/WAI/standards-guidelines/act/rules/1ea59c/) | Video element visual content has audio description | It needs the sound or the video. |
| [1ec09b](https://www.w3.org/WAI/standards-guidelines/act/rules/1ec09b/) | Video element visual content has strict accessible alternative | It needs the sound or the video. |
| [c3232f](https://www.w3.org/WAI/standards-guidelines/act/rules/c3232f/) | Video element visual-only content has accessible alternative | It needs the sound or the video. |
| [d7ba54](https://www.w3.org/WAI/standards-guidelines/act/rules/d7ba54/) | Video element visual-only content has audio track alternative | It needs the sound or the video. |
| [ee13b5](https://www.w3.org/WAI/standards-guidelines/act/rules/ee13b5/) | Video element visual-only content has transcript | It needs the sound or the video. |
| [fd26cf](https://www.w3.org/WAI/standards-guidelines/act/rules/fd26cf/) | Video element visual-only content is media alternative for text | It needs the sound or the video. |
| [59br37](https://www.w3.org/WAI/standards-guidelines/act/rules/59br37/) | Zoomed text node is not clipped with CSS overflow | It needs the layout. |

## axe-core

[axe-core](https://github.com/dequelabs/axe-core) is a well known checker in
JavaScript, which runs in a browser. It sees the page after its scripts, with its
colours and its places. Use it when you can: it finds faults that this package cannot
find.

This package is compared with it. axe-core 4.14.1 runs under jsdom 31.3.0, which has
no layout. We compared the roles, the names and the hidden elements of all elements,
and the faults of the rules that both have. We did it with all the test cases of the
W3C, and in December 2026 with 160 pages of the web. Each difference has a reason in
the tables below. [Tests](testing.md#comparison-with-axe-core) says how to repeat it.

### Faults

| The difference | The reason | Who is right |
| --- | --- | --- |
| axe-core finds a link or a button in a `summary`, and takes it for a fault. | The rule of the W3C looks at roles that let a reader see no element inside. HTML-AAM gives `summary` no role. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/307n5z/) |
| This library finds an `aria-expanded` that the role does not have, for example on a `nav` (5c01ea). | ARIA 1.2 names the roles that have the attribute. axe-core allows it on some more. | [this library](https://www.w3.org/TR/wai-aria-1.2/#aria-expanded) |
| For `lang=" "`, axe-core finds that the page has no language, and that the language is wrong. This library finds only the first. | The rule about a wrong language (bf051a) does not look at a value of spaces. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/bf051a/) |
| axe-core finds that a checkbox in an element with `role="menuitemcheckbox"` has no label. | What is in such an element is no element for a reader, so the rule e086e5 does not apply. This library finds the fault with another rule, 307n5z. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/307n5z/) |
| This library finds a field without a name (e086e5) that axe-core does not: the second of two fields with one `id`, or the list that a `combobox` opens. | A label belongs to the first element with the `id`. The rule of the W3C has no exception for the list. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/e086e5/) |
| This library finds an element with `tabindex="0"` in an element with `role="img"` (307n5z). | The rule of the W3C counts each element that takes the focus. axe-core counts only some of them. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/307n5z/) |
| This library finds a fault in an `iframe` with `role="none"` (46ca7f). | A reader reaches it with the keyboard, so its role conflicts with it. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/46ca7f/) |
| axe-core finds that a link has no name, when it holds only a formula in MathML. | The text of the formula is the name. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/c487ae/) |
| axe-core finds that a field has no label, when its `label` is hidden. | The label still gives the name, and the rule of the W3C asks for a name. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/e086e5/) |
| axe-core finds a fixed distance of letters, words or lines in a text that nobody sees. | The rules of the W3C look at visible text only. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/24afc2/) |
| For `<a role="button">` without a name, this library names the rule for buttons (97a4e1), and axe-core the one for links. | The element has the role `button`. Both find the fault. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/97a4e1/) |
| axe-core finds a link without a name in an `svg`. | The rule of the W3C looks at links of HTML only. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/c487ae/) |
| This library finds a fault in a `ul`, an `ol`, a `menu` or a `dir` without an item, and in a `tbody` without a row, when it holds other elements (bc4a75). | The rule of the W3C counts the role that HTML gives, too. axe-core looks only at a `role` attribute here. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/bc4a75/) |
| axe-core finds that a `frame` in a `frameset` has no name. | The rule of the W3C speaks of `iframe` only. HTML has no `frame` any more. | [not decided](https://www.w3.org/WAI/standards-guidelines/act/rules/cae760/) |
| axe-core finds a fault in a role that a standard advises against, such as `doc-biblioentry`. | The rule of the W3C asks only whether the role exists. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/674b10/) |
| axe-core does not find some pages that turn their content back when a person turns the device (b33eff). | It does not read each way to write the rotation, such as `matrix3d()`. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/b33eff/) |
| This library finds an item that is not right in its list, but in an element with `aria-live` in the list (ff89c9). | The rule of the W3C lets only elements between the two that say nothing to a reader, and `aria-live` says something. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/ff89c9/) |
| axe-core finds that a role is not in the parent that it needs, when it is in an element that a script defines, such as `my-menu`. This library says that it cannot tell. | The script can give a role to the element. The page alone does not say it. | [this library](https://www.w3.org/TR/html-aam-1.0/#el-autonomous-custom-element) |
| axe-core finds that a `li` with `role="listitem"` is in no list. | The rule of the W3C (ff89c9) does not look at a role that HTML gives anyway. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/ff89c9/) |
| axe-core finds a fault in a picture with an empty `alt` and another role, such as `<img alt="" role="button" tabindex="0">`. | The rule of the W3C looks at an element that the page marks as decoration. The other role counts here. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/46ca7f/) |
| axe-core finds a forbidden `aria-label` on a `label`, and on an `svg` with `role="none"`. | The rule of the W3C looks at elements with a role, and a `label` has none. With an `aria-label`, browsers ignore `role="none"`, and the `svg` may have a name. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/kb1m8s/) |
| axe-core finds a fault in an `aria-owns` or an `aria-controls` that names no element in the same tree. | The rule of the W3C (6a7281) asks only whether the value can be a list of ids. It says that the elements need not exist. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/6a7281/) |
| axe-core finds a fault in the second `meta` element that loads the page again. | A browser obeys only the first one with a right value, and the rule of the W3C looks at that one. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/bc659a/) |
| This library finds that a `treeitem` lacks `aria-selected` (4e8ab6). When the `treeitem` is in a `group`, axe-core finds that it is in no `tree`. | ARIA 1.2 marks the attribute as required in the table of the role. It names the `group` as a right parent of a `treeitem`. | [this library](https://www.w3.org/TR/wai-aria-1.2/#treeitem) |
| This library names each cell (a25f45) or header (d0f69e) of a table that has a fault. axe-core names the table, or finds no fault. | The rules of the W3C speak of the cell and of the header. axe-core does not look at some tables, such as those with one header only. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/a25f45/) |
| axe-core finds that a heading has no name, when only the `title` of an element in it gives the name. | The standard takes the `title` of an element in the content that has no other text. | [this library](https://www.w3.org/TR/accname-1.2/#comp_tooltip) |
| axe-core finds a fault in `aria-expanded="undefined"`. | ARIA has the value `undefined` for this attribute. | [this library](https://www.w3.org/TR/wai-aria-1.2/#aria-expanded) |
| This library finds a fault, and axe-core says that it cannot tell. | axe-core asks a person about the label in a name (2ee8b8), about an `object` (8fc3b6), and about the orientation (b33eff). This library decides them as the cases of the W3C do. | [this library](https://www.w3.org/WAI/standards-guidelines/act/rules/2ee8b8/) |

### Roles

| The difference | The reason | Who is right |
| --- | --- | --- |
| With `role="searchfield searchbox"`, axe-core uses the role that the element has without the attribute. | The first role that ARIA knows counts. | [this library](https://www.w3.org/TR/wai-aria-1.2/#document-handling_author-errors_roles) |
| axe-core says `presentation`, and this library says `none`. | They are two names of one role. | [not decided](https://www.w3.org/TR/wai-aria-1.2/#none) |
| axe-core gives `body` the role `document`. | HTML-AAM gives it the role `generic`. The document itself has the role `document`. | [this library](https://www.w3.org/TR/html-aam-1.0/#el-body) |
| axe-core does not say the roles for books, such as `doc-abstract` and `doc-biblioref`. It gives a more general role, or none. | The page has the role, and DPUB-ARIA defines it. | [this library](https://www.w3.org/TR/dpub-aria-1.1/) |
| axe-core gives no role to `svg` and to what it draws. | SVG-AAM gives `svg` the role `graphics-document`, a shape with a name `graphics-symbol`, a picture `img`, and a shape without a name `none`. | [this library](https://www.w3.org/TR/svg-aam-1.0/#mapping_role_table) |
| axe-core gives no role to a `footer` in an element with `role="main"`, and none to an `aside` in an element with `role="complementary"`. | HTML-AAM names the elements that change the role, such as `main` and `article`. It does not name the roles. | [this library](https://www.w3.org/TR/html-aam-1.0/#el-footer-ancestorbody) |
| axe-core gives no role to a `form` without a name. | HTML-AAM gives it the role `form`, with a name or without. | [this library](https://www.w3.org/TR/html-aam-1.0/#el-form) |
| axe-core lets `role="none"` take the role of an `iframe` away. | A reader reaches the page in an `iframe` with the keyboard. So browsers ignore the role `none` there. | [this library](https://www.w3.org/TR/wai-aria-1.2/#conflict_resolution_presentation_none) |
| axe-core gives each `th` in the first row the role `columnheader`. | The algorithm of HTML decides which cells a `th` is a header of. A `th` that is the header of none is a `cell`. | [this library](https://www.w3.org/TR/html-aam-1.0/#el-th) |
| axe-core gives no role to `div`, `span`, and other elements that this library calls `generic`. | HTML-AAM gives them the role `generic`. It says nothing to a reader. | [this library](https://www.w3.org/TR/html-aam-1.0/#el-div) |
| axe-core gives `summary` the role `button`, and a field for a password, a date or a colour the role `textbox`. | HTML-AAM says that these elements have no role of ARIA. | [this library](https://www.w3.org/TR/html-aam-1.0/#el-summary) |
| axe-core gives no role to `p`, `strong`, `code`, `time`, `caption`, `address`, `dir`, `dl`, and other elements that mark a text. | HTML-AAM gives each of them a role. | [this library](https://www.w3.org/TR/html-aam-1.0/#html-element-role-mappings) |

### Names

| The difference | The reason | Who is right |
| --- | --- | --- |
| axe-core leaves out a text that the page hides only on a small screen. | jsdom does not know the size of the screen, and applies each `@media` rule about the size. | [this library](https://www.w3.org/TR/mediaqueries-4/#width) |
| axe-core does not count a `label` that is hidden, for example in a closed `details`. | The standard counts what a page names as the label, even when it is hidden. | [this library](https://www.w3.org/TR/accname-1.2/#comp_hidden_not_referenced) |
| axe-core takes the `summary` of a `table` as its name, and puts it in the name of a cell around the table. | HTML-AAM takes the `caption` and the `title` for the name. It does not take the `summary`. | [this library](https://www.w3.org/TR/html-aam-1.0/#table-element-accessible-name-computation) |
| When an element in the content holds only spaces or hidden elements, axe-core leaves out the `title` of this element. | The standard takes the `title` of an element in the content that has no other text. | [this library](https://www.w3.org/TR/accname-1.2/#comp_tooltip) |
| When a field has a `title` and a `placeholder`, axe-core takes the `placeholder`. | HTML-AAM takes the `title` first. | [this library](https://www.w3.org/TR/html-aam-1.0/#accname-computation) |
| A page says its encoding only after the first 1,024 bytes, and jsdom reads "Ã§" where the page has "ç". | HTML lets the parser change the encoding when it finds the `meta` element later. jsdom does not do it. | [this library](https://html.spec.whatwg.org/multipage/parsing.html#changing-the-encoding-while-parsing) |
| axe-core answers the text in a `div`, a `p`, a `li`, a `table`, a `label`, and others. This library answers their `title`, or no name. | ARIA gives these roles no name from the content. A reader reads the text in them as text. axe-core has the text too, but none of its rules takes it for a name. | [this library](https://www.w3.org/TR/wai-aria-1.2/#namefromcontent) |
| axe-core gives no name to an `optgroup` with a `label`. | HTML shows the `label` as the name of the group. | [this library](https://html.spec.whatwg.org/multipage/form-elements.html#the-optgroup-element) |
| axe-core says "Submit" for a button such as `<input type="submit" value="">`, and "Reset" with the type `reset`. | HTML-AAM takes the word of the browser only when there is no `value`. With an empty one, the browser shows an empty button. | [this library](https://www.w3.org/TR/html-aam-1.0/#accname-computation) |
| axe-core says "Submit" for a button with a picture that has no `alt`. This library says "Submit Query". | HTML-AAM asks for the words that the browser shows without the picture. Its example is "Submit Query". | [this library](https://www.w3.org/TR/html-aam-1.0/#accname-computation) |
| In the name of a cell or of a row, a field gives its value here, and its label in axe-core. | The standard speaks of a field in a label, where the value counts. It does not speak of a field in a cell. | [not decided](https://www.w3.org/TR/accname-1.2/#comp_embedded_control) |
| axe-core leaves out the text that a style sheet adds with `::before` and `::after`. | The standard counts it. | [this library](https://www.w3.org/TR/accname-1.2/#computation-steps) |
| axe-core leaves out the text of a formula in MathML. | The formula is on the page as text, and a reader hears it. | [this library](https://www.w3.org/TR/accname-1.2/#computation-steps) |
| Only the spaces differ: axe-core puts a space after a picture and around an element that it does not know. | This library puts a space around an element that starts a line of its own, or that is a box in the line. The standard leaves this open. | [not decided](https://github.com/w3c/accname/issues/225) |
| When a field is in its own label, axe-core adds the `placeholder` of the field to the name. | HTML-AAM uses the `placeholder` only when there is no label. | [this library](https://www.w3.org/TR/html-aam-1.0/#accname-computation) |
| When two fields have the same `id`, axe-core gives both of them the labels for this `id`. | HTML gives a label to the first element with the `id` only. | [this library](https://html.spec.whatwg.org/multipage/forms.html#attr-label-for) |

### Hidden elements

| The difference | The reason | Who is right |
| --- | --- | --- |
| axe-core hides an `area` that is in no `map` of a picture. | No standard says it, and this library gives such an `area` the role `generic`. No rule looks at it. | [not decided](https://www.w3.org/TR/html-aam-1.0/#el-area-no-href) |
| axe-core takes an `audio` without `controls` for an element that a reader finds. | HTML hides it with `display: none`. | [this library](https://html.spec.whatwg.org/multipage/rendering.html#hidden-elements) |
| axe-core hides `noscript` and what is in it. | jsdom always hides it. In this comparison the page is read as a browser without scripts reads it, and such a browser shows the text. | [this library](https://html.spec.whatwg.org/multipage/scripting.html#the-noscript-element) |
| axe-core hides an element that the page hides only on a small screen. | jsdom does not know the size of the screen, and applies each `@media` rule about the size. This library takes the size of a common screen. | [this library](https://www.w3.org/TR/mediaqueries-4/#width) |
| axe-core takes `source`, `track`, and the `title`, `defs`, `symbol`, `mask`, `clipPath` and gradients of SVG for elements that a reader finds. | Browsers draw no box for them, so a reader does not find them. | [this library](https://www.w3.org/TR/svg-aam-1.0/#exclude_elements) |
