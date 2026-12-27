# The standard

The parser follows the HTML Standard as it was at
[this snapshot](https://html.spec.whatwg.org/commit-snapshots/efcc0bcdec596651e2cb316ab076c0bdc7c4d120/)
of 16 November 2026, chapter
[13.2 Parsing HTML documents](https://html.spec.whatwg.org/commit-snapshots/efcc0bcdec596651e2cb316ab076c0bdc7c4d120/#parsing).
The standard changes with time. Browsers get such a change some months before or
after.

The parser was written from the text of the standard, not from another parser.

## How the code is arranged

| Section of the standard | Class |
| --- | --- |
| 13.2.3 The input byte stream | `HTML5EncodingSniffer`, `HTML5EncodingPrescan`, `HTML5Encoding` |
| 13.2.4 Parse state | `HTML5OpenElementStack`, `HTML5FormattingSegment`, `HTML5TreeBuilder` |
| 13.2.5 Tokenization | `HTML5Tokenizer`, with a method for each state |
| 13.2.6 Tree construction | `HTML5TreeBuilder`, and a subclass of `HTML5InsertionMode` for each mode |
| 13.2.6.4.7, the adoption agency algorithm | `HTML5AdoptionAgency` |
| 13.2.6.5 Parsing tokens in foreign content | `HTML5ForeignContent` |
| 13.2.9 Coercing an HTML DOM into an infoset | `HTML5XmlCoercion` |
| 13.3 Serializing HTML fragments | `HTML5Writer` |
| 13.4 Parsing HTML fragments | `HTML5Parser` |
| 13.5 Named character references | `HTML5NamedReferences` |

The comment of a method names the state, the mode or the algorithm it is for. In
an insertion mode, a method has a pragma with the tags it handles:

```st
startColumn: aTag

	<startTags: #( col )>
	builder insertVoid: aTag
```

The [selectors](selectors.md) follow the drafts of December 2026, in the package
`HTML5-Selectors`:

| Standard | Class |
| --- | --- |
| [CSS Syntax 3](https://drafts.csswg.org/css-syntax-3/) | `HTML5SelectorTokenizer`, and `HTML5SelectorParser` for `An+B` |
| [Selectors 4](https://drafts.csswg.org/selectors-4/), the grammar | `HTML5SelectorParser` |
| Selectors 4, how to match | the subclasses of `HTML5SelectorPart` and `HTML5Combinator` |
| [CSSOM](https://drafts.csswg.org/cssom/#serializing-selectors), how to print | the same classes |
| HTML Standard, 4.16.3 Pseudo-classes | `HTML5ElementState`, `HTML5FormControls` |
| HTML Standard, 3.2.6.4 The `dir` attribute | `HTML5Directionality` |
| HTML Standard, 4.10.21 Constraints | `HTML5ConstraintValidation` |
| HTML Standard, 4.10.5.3.6 The `pattern` attribute | `HTML5InputPattern` |

The [text and the Markdown](markdown.md) are in the package `HTML5-Markdown`:

| Standard | Class |
| --- | --- |
| HTML Standard, 3.2.7 The `innerText` and `outerText` properties | `HTML5InnerText` |
| HTML Standard, 15.3 Non-replaced elements, the `display` of each element | `HTML5Display` |
| [CommonMark 0.31.2](https://spec.commonmark.org/0.31.2/), 4 and 5, blocks | the subclasses of `HTML5Block`, and `HTML5MarkdownPrinter` |
| CommonMark 0.31.2, 6, inlines | the subclasses of `HTML5InlineToken`, and `HTML5MarkdownSpeller` |
| CommonMark 0.31.2, 2.4 Backslash escapes | `HTML5MarkdownDraft` |
| [GitHub Flavored Markdown](https://github.github.com/gfm/), 4.10, 5.3 and 6.5 | `HTML5TableBlock`, `HTML5ItemBlock` and `HTML5InlineSpan` |
| [RFC 3986](https://www.rfc-editor.org/rfc/rfc3986#section-5), 5 Reference resolution | `HTML5BaseAddress` |

`HTML5NamedReferences` and `HTML5Encoding` have data that the package
`HTML5-Generator` makes from the files in [`data`](../data/README.md).

## What is not like a browser

- No script runs. In a browser, a script can write into the page while the
  parser reads it, or move elements. So `noscript` elements have text in them, as
  in a browser where scripts run, unless you ask for
  [the other way](usage.md#settings).
- Nothing is loaded: no image, no style sheet and no frame.
- The parser reads a page as a whole. It does not take a page in pieces.
- The parser fills `selectedcontent` elements, as the standard asks, also when a
  template patches the options of a `select`. Where wrong tags in a `select` make
  the parser move an option or a `selectedcontent` that it has already put in the
  page, a browser can show another copy.

## Processing instructions and patches

Since 2026 the standard has processing instructions in HTML. `<?name data>` is a
node of the class `HTML5ProcessingInstruction`. Older parsers make a comment of
it.

The names `xml` and `xml-stylesheet` are the exception. The standard still makes
a comment of an XML declaration, and it is a parse error:

```smalltalk
| document |
document := HTML5Parser parse: '<?xml version="1.0"?><!DOCTYPE html>'.
document firstChild html. "'<!--?xml version=""1.0""?-->'"
document parseErrors first code. "#'disallowed-processing-instruction-target'"
```

A `template` element with the attribute `for` does not stay in the page. Its
content goes to the place that an instruction with the same name marks:

```smalltalk
(HTML5Parser parse: '<p><?marker name="price"?></p><template for="price">12</template>') body innerHTML. "'<p>12</p>'"
```
