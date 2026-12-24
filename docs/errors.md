# Parse errors

A parse error is a fact about a page, not an exception. The parser finds it, does
what the standard says for that case, and goes on. A page with errors has a tree
like any other page.

```smalltalk
| document |
document := HTML5Parser parse: '<!DOCTYPE html><p id=a id=b>one</i><p>two'.
document parseErrors collect: [ :each | each printString ]. "#('duplicate-attribute (1:26)' 'unexpected-end-tag (1:32)')"
```

`code` is a symbol. `line` and `column` start at 1. A line end counts as one
character, also when it is a CR and a LF. An error at the end of the page has the
place after the last character.

A document and a fragment both have `parseErrors`. The inspector shows them in
their own pane.

## The codes of the standard

The standard names the errors in the characters and tags of a page, such as
`duplicate-attribute` and `eof-in-comment`. It has
[a table](https://html.spec.whatwg.org/multipage/parsing.html#parse-errors) that
explains each of them. This parser uses the same names, and the official tests
check them with their places.

## The codes of this parser

The errors that come later, when the tags become a tree, have no names in the
standard: it only says "this is a parse error". This parser gives them these
names:

| Code | What the page has |
| --- | --- |
| `missing-doctype` | no `<!DOCTYPE html>` at its start |
| `non-conforming-doctype` | a doctype other than that of today |
| `unexpected-doctype` | a doctype in another place |
| `unexpected-start-tag` | a start tag that is ignored there, or that closes something first |
| `unexpected-end-tag` | an end tag with nothing to close |
| `end-tag-with-unclosed-elements` | an end tag that comes before those of elements inside |
| `unclosed-element-at-end-of-file` | an element that needs an end tag and has none |
| `unclosed-option` | an `option` or `optgroup` that the next tag closes while other elements in it are open |
| `unexpected-token-in-table` | text or a tag directly in a table; it goes before the table |
| `unexpected-token-in-column-group` | text or a tag directly in a `colgroup` |
| `unexpected-token-in-head-noscript` | something that cannot be in a `noscript` of the head |
| `unexpected-token-after-body` | text or a tag after `</body>` |
| `unexpected-token-in-frameset`, `unexpected-token-after-frameset` | text or a tag that is ignored there |

Such an error has the place where its tag or its text starts.

One more, `non-void-html-element-start-tag-with-trailing-solidus`, is a name of
the standard: a tag such as `<div/>`, which does not close itself.

How many of these errors one mistake gives can differ between parsers: the
standard asks a checker to report at least one when a page has any.
