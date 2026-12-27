# CSS selectors

A selector says which elements you want, as in a style sheet or in
`document.querySelectorAll` of a browser. This library follows
[Selectors 4](https://drafts.csswg.org/selectors-4/), and the HTML Standard for
what [depends on HTML](https://html.spec.whatwg.org/multipage/semantics-other.html#selectors).

- [Search](#search)
- [Keep a selector](#keep-a-selector)
- [Errors](#errors)
- [What you can write](#what-you-can-write)
- [Namespaces](#namespaces)
- [HTML, SVG, templates and quirks mode](#html-svg-templates-and-quirks-mode)
- [What matches nothing](#what-matches-nothing)
- [What is different](#what-is-different)
- [In the inspector](#in-the-inspector)
- [CSSParser](#cssparser)

## Search

| Message | Answers | Receiver |
| --- | --- | --- |
| `querySelectorAll:` | all elements that match, as an array | a document, a fragment, an element |
| `querySelector:` | the first of them, or nil | a document, a fragment, an element |
| `matches:` | whether the receiver matches | an element |
| `closest:` | the receiver or its nearest ancestor that matches, or nil | an element |

```smalltalk
| page |
page := HTML5Parser parse: '<table class=prices>
	<tr><td>Tea<td><a href="https://tea.example/">buy</a>
	<tr><td>Milk<td><a href="https://milk.example/">buy</a>
	<tr><td>Salt<td><a href="/salt">buy</a></table>'.
(page querySelectorAll: 'table.prices > tbody tr:nth-child(odd) a[href^="https:"]') size. "1"
(page querySelectorAll: 'td:first-child') collect: [ :each | each text ]. "#('Tea' 'Milk' 'Salt')"
(page querySelector: 'tr:has(a[href="/salt"]) > td') text. "'Salt'"
((page querySelector: 'a') closest: 'tr') childElements size. "2"
(page querySelector: 'a') matches: 'td a'. "true"
(page querySelector: 'video') isNil. "true"
```

The elements are in the order of the document, and each comes once, also when
two selectors of a list find it.

A search in an element answers only what is in that element. But the selector is
for the whole tree, so its other parts can match outside. `:scope` is the element
where the search started:

```smalltalk
| list |
list := (HTML5Parser parse: '<ul id=a><li>1<ul><li>2</ul></ul>') querySelector: '#a'.
(list querySelectorAll: 'body li') size. "2"
(list querySelectorAll: ':scope > li') size. "1"
```

## Keep a selector

All messages take a string or an `HTML5Selector`. To read the text once and use
it for many pages, keep the selector. It does not change, and it holds nothing of
the pages.

```smalltalk
| selector |
selector := HTML5Selector on: 'UL>li:Nth-Child( 2N+1 ) , #top .new'.
selector printString. "'UL > li:nth-child(2n+1), #top .new'"
(selector allIn: (HTML5Parser parse: '<ul><li>1<li>2<li>3</ul>')) size. "2"
selector specificity. "#(1 1 0)"
selector alternatives collect: [ :each | each specificity ]. "#(#(0 1 2) #(1 1 0))"
```

`printString` answers the standard form of the text, as
[CSSOM](https://drafts.csswg.org/cssom/#serializing-selectors) says. The
specificity has the number of ids, then that of classes, attributes and
pseudo-classes, and then that of names. That of a list is its highest one.

## Errors

A text that is not a selector signals an `HTML5SelectorError`, also when the page
has no elements. It knows the text, the place, and what it expected there:

```smalltalk
| error |
error := [ HTML5Selector on: 'p > .' ] on: HTML5SelectorError do: [ :each | each return: each ].
error messageText. "'Expected a name at 6 in ''p > .'''"
error position. "6"
error expected. "'a name'"
```

An unknown pseudo-class or pseudo-element is an error too. But `:is()` and
`:where()` forgive: they leave out the parts that they do not understand.

## What you can write

| Kind | Forms |
| --- | --- |
| Elements | `p`, `*`, `.class`, `#id` |
| Attributes | `[a]`, `[a=v]`, `[a~=v]`, `[a\|=v]`, `[a^=v]`, `[a$=v]`, `[a*=v]`, with `i` or `s` at the end for the case |
| Combinators | `a b`, `a > b`, `a + b`, `a ~ b` |
| Lists | `a, b`, `:is()`, `:where()`, `:not()` |
| What is inside or after | `:has()`, with a combinator at the start if you like: `:has(> img)`, `:has(+ p)` |
| Place | `:root`, `:scope`, `:empty`, `:first-child`, `:last-child`, `:only-child`, `:nth-child()`, `:nth-last-child()`, both also with `of` and a selector, and the same with `-of-type` |
| Language and direction | `:lang()`, `:dir()` |
| Links | `:any-link`, `:link` |
| Forms | `:enabled`, `:disabled`, `:checked`, `:unchecked`, `:default`, `:indeterminate`, `:required`, `:optional`, `:read-only`, `:read-write`, `:placeholder-shown`, `:valid`, `:invalid`, `:in-range`, `:out-of-range` |
| Others | `:open`, `:heading`, `:heading()`, `:defined` |

Escapes, comments and strings are those of
[CSS Syntax 3](https://drafts.csswg.org/css-syntax-3/).

The states of forms are those of a page that has just been opened: the values
are the ones in the source, and nobody has typed or clicked.

```smalltalk
| form |
form := HTML5Parser parse: '<form><input name=a required><input name=b type=email value=x>
	<select><option>one<option selected>two</select>
	<fieldset disabled><input name=c></fieldset></form>'.
(form querySelectorAll: 'input:invalid') collect: [ :each | each attributeAt: 'name' ]. "#('a' 'b')"
(form querySelector: 'option:checked') text. "'two'"
(form querySelector: 'input:disabled') attributeAt: 'name'. "'c'"
```

## Namespaces

`svg|a` needs a dictionary with the address of each prefix. With the empty string
as a prefix, it gives the namespace of names without a prefix. The four messages
on nodes know no prefix when they get a string, as in a browser. There, a name is
one of any namespace, `*|a` is the same, and `|a` is an element without a
namespace.

A namespace for names without a prefix also counts where no name is written:
`.new` then finds only elements of that namespace, and `*|*.new` finds all.
Directly in `:is()`, `:where()` and `:not()` it counts only for a name or an
asterisk.

```smalltalk
| page selector |
page := HTML5Parser parse: '<a>1</a><svg><a></a></svg>'.
selector := HTML5Selector on: 'svg|a' namespaces: { 'svg' -> 'http://www.w3.org/2000/svg' } asDictionary.
(selector allIn: page) size. "1"
(page querySelectorAll: 'a') size. "2"
```

## HTML, SVG, templates and quirks mode

- In names of HTML elements and of their attributes, capital letters do not
  count. In those of SVG and MathML they do: write `linearGradient` and
  `[viewBox]`.
- The values of some attributes, such as `type` and `lang`, are compared without
  regard to capital letters. The HTML Standard has
  [the list](https://html.spec.whatwg.org/multipage/semantics-other.html#case-sensitivity-of-selectors).
- A page without a doctype is in quirks mode. Classes and ids are then compared
  without regard to capital letters. An element that is in no document is not in
  quirks mode.
- What is in a `template` element is another tree. Search in its `content`. The
  same is true for a shadow root.

```smalltalk
| page |
page := HTML5Parser parse: '<!DOCTYPE html><template><p>x</p></template>'.
(page querySelectorAll: 'p') size. "0"
((page querySelector: 'template') content querySelectorAll: 'p') size. "1"
```

## What matches nothing

These are right selectors, but no source of a page says who they are. As the
standard asks, they match nothing, and `:not()` of them matches everything.

- **What the user does**: `:hover`, `:active`, `:focus`, `:focus-visible`,
  `:focus-within`, `:user-valid`, `:user-invalid`, `:autofill`,
  `:interest-source`, `:interest-target`.
- **The address and the history**: `:visited`, `:target`, `:target-current`,
  `:target-before`, `:target-after`. So `:link` matches every link.
- **What a script or a player does**: `:fullscreen`, `:modal`, `:popover-open`,
  `:picture-in-picture`, `:playing`, `:paused`, `:seeking`, `:buffering`,
  `:stalled`, `:muted`, `:volume-locked`, `:current`, `:past`, `:future`,
  `:state()`, `:active-view-transition`, `:active-view-transition-type()`.
- **Shadow trees**: `:host`, `:host()`, `:host-context()`, `:has-slotted`,
  `::part()`, `::slotted()`.
- **Pseudo-elements**, such as `::before`: they are no elements of the tree.

These are errors. Selectors 4 or browsers do not have them, or they are only for
style sheets: `:local-link`, `:nth-col()`, `:nth-last-col()`,
`:current()` with a selector, `:blank`, `:contains()`, the combinator `||`, and `&`
of nested style rules.

## What is different

Here the drafts leave a choice, browsers do not follow them, or this library does
less:

- `:empty` does not match an element with white space in it. The draft wants to
  change that. Browsers and their tests have not.
- `:scope` in a search from a fragment or a shadow root matches nothing, as in
  browsers.
- In a name, every character after ASCII is allowed, as in browsers. The draft of
  CSS Syntax has a shorter list.
- The numbers in `:nth-child()` are cut to 32 bits.
- `:is()` prints the parts that it does not understand as they were written.
- `:lang()` compares the parts of a language, and `*` stands for any part. It
  does not know that two names can be the same language, as `iw` and `he` are.
- Of a `pattern`, this library does not read references to groups (`\1`), names of
  groups, `(?<=`, `(?<!`, flags such as `(?i:`, `\p`, `\q`, and the operators `--`
  and `&&` in a set. An input with one of these counts as one without a pattern,
  as it does when the pattern has an error.
- Of a `url` control, only the scheme and the host are checked.
- When wrong tags take a control out of its `form`, the tree does not say any
  more to which form it belongs. Only a `form` around the control, or the one that
  its attribute `form` names, counts.

## In the inspector

Inspect a document, a fragment or an element, and open the pane *Selector*.
Write a selector: the pane shows how many elements it finds, and a list of them.
While the text is not a selector, it shows the error. A double click opens an
element.

## CSSParser

[CSSParser](https://github.com/pharo-contributions/CSSParser) reads whole style
sheets, with their rules, properties and values. This library reads selectors,
and of a sheet only what the [check of accessibility](accessibility.md#style-sheets)
needs. CSSParser has selectors too, which match on its own nodes of HTML. The
selectors here search the tree of this library, and are checked with
[the tests of the browsers](testing.md#selectors).
