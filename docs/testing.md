# Tests

Load the group `Tests` and run the package `HTML5-Tests`:

```smalltalk
Metacello new
	baseline: 'HTML5';
	repository: 'tonel://path/to/pharo-html5/src';
	load: 'Tests'
```

The tests read `tests/`, `docs/` and the README from the repository that the
package was loaded from.

## The official tests

| Class | Tests | What is compared |
| --- | --- | --- |
| `HTML5TokenizerSuiteTest` | the tokenizer tests of [html5lib-tests](https://github.com/html5lib/html5lib-tests) | the tokens, and the parse errors with their places, from each initial state |
| `HTML5TreeSuiteTest` | the tree construction tests of [web-platform-tests](https://github.com/web-platform-tests/wpt) | the tree, of documents and of fragments |
| `HTML5EncodingSuiteTest` | the encoding tests of html5lib-tests | the name of the encoding |

[`scripts/fetch-data.sh`](../scripts/fetch-data.sh) names the commits. Each class
counts its cases, so a test fails when one is lost. A tree case that names no
scripting mode runs in both modes.

These cases do not run, or expect something else than their file says:

- **The files `scripted_*.dat`, and `encoding/scripted`**: their pages change
  themselves with scripts while they are parsed, and this parser runs none.
- **16 cases of `test3.test`**, such as `<?a a`: the end of the page comes inside a
  processing instruction. The file puts the error
  `eof-in-processing-instruction` right after the name of the instruction. The
  standard says "This error occurs if the parser encounters the end of the input
  stream in a processing instruction", so this parser puts it at the end, as the
  same file does for a comment.
- **`xmlViolation.test`** expects the characters that XML allows in the tokens.
  The standard describes that step in 13.2.9, apart from the tokenizer: "The
  mutations allowed by this section apply after the HTML parser's rules have been
  applied." So `HTML5XmlCoercionTest` runs these cases on `HTML5XmlCoercion`.

The errors in the tree construction files are not compared. They have no codes
of the standard, and web-platform-tests does not compare them either.

## The examples

`HTML5ExamplesTest` runs the examples in the class comments, in the README and in
these pages, and compares the results that they show.

## Random pages

`HTML5RandomPagesTest` parses pages made of tags in any order. It uses those tags
for which the parser moves nodes that are in the tree already, such as
`selectedcontent` and `template for`. No page may signal an error, and each node
must know its parent and its neighbours.

## Comparison with parse5

[parse5](https://github.com/inikulin/parse5) is a parser in JavaScript that
follows the same algorithm. We compared the tree and the HTML of these pages with
version 8.1.1, in December 2026:

| Pages | The same | Different, explained below | Different |
| --- | ---: | ---: | ---: |
| 279 pages of the web | 279 | 0 | 0 |
| 10,000 pages with broken tags | 9,970 | 30 | 0 |
| 2,000 pages, also with `select` and `search` | 1,742 | 258 | 0 |

The pages of the web are those of
[`pages.txt`](../scripts/compare/pages.txt), from sites of many countries and
ages. Two more of them are in Shift_JIS, which this package does not decode. The
names of the encodings were compared with
[html-encoding-sniffer](https://github.com/jsdom/html-encoding-sniffer). They
were the same, but for one page with its `meta` element after the first 1024
bytes. That package looks no further; the standard makes the parser start again.

A program writes the pages with broken tags. It puts tags, attributes, text and
comments in any order, and then deletes or changes a few characters. The same
number gives the same pages.

parse5 8.1.1 makes comments of processing instructions. So the comparison takes
an instruction and such a comment for the same. These are the other differences,
with the rule of the [pinned standard](standard.md):

| Where | The standard | parse5 8.1.1 |
| --- | --- | --- |
| 13.2.5.72 to 13.2.5.75: the page ends inside a processing instruction | no node | a comment |
| 13.2.6.4.7, `select` | other elements stay in a `select`: it has no insertion mode of its own any more | they are dropped |
| 13.2.4.2, `search` | is a special element, so an end tag does not close it with an element around it | is an ordinary element |
| 13.2.5.42, `<![CDATA[` in `mo`, `desc` and the like | starts a CDATA section: "If there is an adjusted current node and it is not an element in the HTML namespace" | is a comment |
| 13.2.6.4.14, `</tfoot>` in a row | is ignored when there is no `tfoot` "in table scope" | closes the row |
| 13.2.4.2, table scope | ends at `html`, `table` and `template` | does not end at `template` |
| 13.2.6.4.6, a body that no tag starts | "Set the frameset-ok flag to "ok"" | the flag stays as it was |

The first three need the new rules of 2026 or a newer element. A page with one of
these is counted by what is in it. For the others,
[`explained.json`](../scripts/compare/explained.json) names each page and its
reason.

### To repeat it

It needs Node 22 or later. Get the pages and make the broken ones:

```sh
cd scripts/compare
npm ci
node fetch.mjs cache/pages
node generate.mjs cache/generated 10000 1
node generate.mjs cache/newer 2000 2 newer
```

In Pharo, with the group `Tests`:

```st
HTML5Comparison new
	folder: 'path/to/pharo-html5/scripts/compare/cache/pages';
	run.
HTML5Comparison new
	folder: 'path/to/pharo-html5/scripts/compare/cache/generated';
	charset: 'utf-8';
	run
```

Do the same for `cache/newer`. Then compare:

```sh
node compare.mjs cache/pages
node compare.mjs cache/generated utf-8 explained.json
node compare.mjs cache/newer utf-8
```

The pages of the web change every day, so another day can give other numbers.
