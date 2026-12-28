# HTML5 for Pharo

[![Pharo 13–15](https://img.shields.io/badge/Pharo-13%20%7C%2014%20%7C%2015-informational)](https://pharo.org)
[![CI](https://github.com/Gabriel-Darbord/pharo-html5/actions/workflows/ci.yml/badge.svg)](https://github.com/Gabriel-Darbord/pharo-html5/actions/workflows/ci.yml)

An HTML parser that follows the [HTML Standard](https://html.spec.whatwg.org/multipage/parsing.html).
The standard says what tree every text gives, also when its tags are wrong. So
this parser builds the same tree as a browser does, from any page.

It is written in Pharo only, and depends on nothing outside Pharo. Only the decoders
for the older encodings of East Asia come from another project, when you ask for them.

## Example

```smalltalk
| page |
page := HTML5Parser parse: '<title>Cities</title>
	<p>See <a href="/north?a=1&amp;b=2">the north</a> and <a href=/south>the south</a>.
	<table><tr><th>City<th>People<tr><td>Oslo<td>700 000</table>'.
page title. "'Cities'"
(page elementsWithAttribute: 'href') collect: [ :each | each attributeAt: 'href' ]. "#('/north?a=1&b=2' '/south')"
(page elementsNamed: 'tr') collect: [ :row | row childElements collect: [ :cell | cell text ] ]. "#(#('City' 'People') #('Oslo' '700 000'))"
```

With CSS selectors:

```smalltalk
| page |
page := HTML5Parser parse: '<ul><li>Tea<li class=new>Milk<li class=new>Salt</ul>'.
(page querySelectorAll: 'ul > li.new:nth-child(odd)') collect: [ :each | each text ]. "#('Salt')"
```

As Markdown:

```smalltalk
(HTML5Parser parse: '<p>Take <b>hot</b> water, not <a href="/cold">cold</a>.') markdown. "'Take **hot** water, not [cold](/cold).'"
```

The article of a page, without what is around it:

```smalltalk
| article |
article := (HTML5Parser parse: '<title>Nobody knew why it snowed in May | The News</title><div class=menu>Home</div>
	<article><p class=byline>Ada Winter</p><p>It snowed today, and nobody knew why.</article>') article.
article title. "'Nobody knew why it snowed in May'"
article author. "'Ada Winter'"
article text. "'It snowed today, and nobody knew why.'"
```

The same from the bytes of a page to Markdown, in one message:

```smalltalk
| bytes |
bytes := '<title>Snow in May</title><article><p>It snowed <b>today</b>.</article>' utf8Encoded.
(HTML5ArticleReader markdownFromBytes: bytes charset: 'utf-8') lines. "#('# Snow in May' '' 'It snowed **today**.')"
```

The accessibility faults of a page, for people who use a screen reader or a keyboard:

```smalltalk
| report |
report := (HTML5Parser parse: '<html lang=en><title>Search</title><form><input name=q></form>') accessibilityReport.
report faults size. "1"
report faults first reason. "'It has no name.'"
report faults first advice. "'Add a label element for the field. When there is no place for one, use the attribute aria-label.'"
```

In a test case, `assertAccessible: page` fails when somebody takes a label away.

Inspect a page to see its tree, its HTML, its text, its parse errors, its article and
its accessibility faults, and to try a selector.

What broken tags give:

| Text | Tree, written as HTML |
| --- | --- |
| `<b>1<p>2</b>3</p>` | `<b>1</b><p><b>2</b>3</p>` |
| `<table><b>x</b><tr><td>y</table>` | `<b>x</b><table><tbody><tr><td>y</td></tr></tbody></table>` |
| `&notit; &#x80;` | `¬it; €` |

## Load

```smalltalk
Metacello new
	githubUser: 'Gabriel-Darbord' project: 'pharo-html5' commitish: 'main' path: 'src';
	baseline: 'HTML5';
	load
```

This loads the parser, the selectors, the writers of text and Markdown, the reader of
articles, the check of accessibility, and the inspector panes. The group `Core` is the
parser alone, and `Selectors` is the parser with the selectors. To these two,
`Markdown` adds the writers of text and Markdown, `Article` the reader of articles, and
`Accessibility` the check. `Article-Markdown` has both the reader and the writers, and
goes from a page to its article in Markdown. `EastAsian` adds the decoders for Chinese, Japanese and
Korean pages that are not in UTF-8, and you must name it:
`load: #('default' 'EastAsian')`. `Tests` has all of it with the tests. In a baseline:

```st
spec baseline: 'HTML5' with: [ spec repository: 'github://Gabriel-Darbord/pharo-html5:main/src' ]
```

## What it does

- Parses a string, a stream, bytes or a file, and a fragment of a page inside a
  given element, as `innerHTML` does.
- Finds the encoding of bytes: from a byte order mark, from what the server
  said, or from the page. It reads all encodings of the
  [Encoding Standard](https://encoding.spec.whatwg.org/), those of East Asia with the
  group `EastAsian`.
- Answers a tree that you can walk, search and change, with SVG, MathML and
  templates.
- Finds elements with [CSS selectors](docs/selectors.md), as `querySelectorAll`
  does.
- Finds [the article of a page](docs/article.md), as the reader view of a browser
  does: its text, title, author, date, language and summary. One message goes
  [from the bytes of a page to the Markdown](docs/article.md#from-the-bytes-of-a-page-to-markdown)
  of its article.
- Finds [accessibility faults](docs/accessibility.md) in a page, in a test or in the
  inspector, with 35 of the 87 rules for which the W3C has test cases.
- Writes a tree back as HTML, as `outerHTML` does.
- Turns a page into [text or Markdown](docs/markdown.md): the text of a browser,
  text for people, and CommonMark with the tables of GitHub. You can choose the
  style and add rules for elements.
- Keeps the parse errors, with their codes and places. No text signals an error.

## What it does not cover

- It runs no script and opens no connection. A page that scripts build in the
  browser is not in its source.
- It has no XPath.
- It writes Markdown, but does not read it.
- It finds only some of the accessibility faults. The other 52 rules need a picture of
  the page, a script or a person, for example for the colours. A page without found
  faults is not proven to be accessible.
- The check of accessibility does not compute every style. An `attr()` with a type, a
  counter in the text of a label, and a `:not()` in nested rules can give the answer
  "cannot tell", or a wrong one. See [its limits](docs/accessibility.md#limits-of-the-styles).
- It reads CSS selectors. Of style sheets, the check of accessibility reads only what
  it needs. [CSSParser](https://github.com/pharo-contributions/CSSParser) reads
  whole sheets. Its own selectors match on its own nodes of HTML, not on the tree of
  this library.
- It does not make HTML safe that you do not trust, and neither is the article of
  a page safe. Do not use it as a sanitizer.

Take another parser in these cases:

- [XMLParserHTML](https://github.com/pharo-contributions/XML-XMLParserHTML) when
  you want XPath, or a tree of the classes of XMLParser that other code already
  uses.
- [Soup](https://github.com/pharo-contributions/Soup) when you want its search
  messages, or a tree that stays close to the tags as they are written.

Both are good for pages with correct tags. For broken ones, their trees are not
those of a browser.

## Documentation

- [Using the tree](docs/usage.md): parse, walk, search, change and write
- [CSS selectors](docs/selectors.md): what you can write, and what is left out
- [Text and Markdown](docs/markdown.md): what becomes of each element, the style, and your own rules
- [The article of a page](docs/article.md): how it is found, the settings, and what is left out
- [Accessibility](docs/accessibility.md): check a page or test it, the rules, and what is left out
- [Parse errors](docs/errors.md): what they say, and their codes
- [Encodings](docs/encodings.md): how the encoding is found, and which are decoded
- [The standard](docs/standard.md): which version, what is left out, how the code is arranged
- [Speed and depth](docs/performance.md): measurements, and how to repeat them
- [Tests](docs/testing.md): the official tests and the comparisons with other packages
- [Changelog](CHANGELOG.md)

## Licence

MIT. The way to find an article follows
[Readability](https://github.com/mozilla/readability) by Mozilla, which has the
Apache License 2.0. The files in [`data`](data/README.md) and [`tests`](tests/README.md) come from
others and keep their own licences.
