# Tests

Load the group `Tests` and run the packages `HTML5-Tests`, `HTML5-Selectors-Tests`,
`HTML5-Markdown-Tests`, `HTML5-Article-Tests` and `HTML5-Accessibility-Tests`:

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

## Pages in East Asian encodings

`HTML5EncodingPagesTest` reads pages of
[web-platform-tests](https://github.com/web-platform-tests/wpt) at commit `9af3c02f`,
with the charset that their server gives. They are the pages `*_chars*.html` and
`*_errors.html` of `encoding/legacy-mb-japanese`, `legacy-mb-korean` and
`legacy-mb-tchinese`:

| Test | Pages | What is compared |
| --- | --- | --- |
| `testCharacters` | 29, one for each label | each character with its code, which the page has in the attribute `data-cp` |
| `testErrors` | 5, with wrong bytes | the texts that the tests for browsers expect |

A few characters cannot come back, because the standard lets an encoder write another
one in their place. The test has the exact list, and fails when any other character
differs:

| Character | Encodings | What the page has | The rule |
| --- | --- | --- | --- |
| U+00A5 ¥ | EUC-JP, Shift_JIS | the byte 5C, which is `\` | [EUC-JP encoder](https://encoding.spec.whatwg.org/#euc-jp-encoder), [Shift_JIS encoder](https://encoding.spec.whatwg.org/#shift_jis-encoder): "If codePoint is U+00A5 (¥), then return byte 0x5C." |
| U+203E ‾ | EUC-JP, Shift_JIS | the byte 7E, which is `~` | the same encoders: "If codePoint is U+203E (‾), then return byte 0x7E." |
| U+2212 − | EUC-JP, Shift_JIS, ISO-2022-JP | the bytes of U+FF0D － | the same encoders, and that of [ISO-2022-JP](https://encoding.spec.whatwg.org/#iso-2022-jp-encoder): "If codePoint is U+2212 (−), then set it to U+FF0D (－)." |

web-platform-tests has no such pages for GBK and gb18030, only pages that decode with
a script. `HTML5EastAsianTest` has small pages in all seven encodings, also these two.

The pages are large, so this repository does not have them.
[`fetch.mjs`](../scripts/encodings/fetch.mjs) brings them, with Node 24 or later:

```sh
node scripts/encodings/fetch.mjs
```

Start Pharo with the environment variable `HTML5_ENCODING_PAGES`, with any value, and
run `HTML5EncodingPagesTest`. Without the variable it is skipped. CI does this on
Pharo 13 and 14, with [`.smalltalk.encodings.ston`](../.smalltalk.encodings.ston).

## Selectors

`HTML5SelectorSuiteTest` asks the questions of
[web-platform-tests](https://github.com/web-platform-tests/wpt) at commit
`7b578f63`:

| Test | Pages | What is compared |
| --- | --- | --- |
| `testDomNodes` | those about `querySelector`, `querySelectorAll`, `matches` and `closest` in `dom/nodes` | the elements and their order, or the error |
| `testCssSelectors` | those of `css/selectors` | the same, and which elements a style rule reaches |
| `testParsing` | `css/selectors/parsing/parse-*` | whether the text is a selector, and how it is printed |

These tests are pages with scripts, which this library does not run. So the script
[`extract.mjs`](../scripts/selectors/extract.mjs) runs them in jsdom, and writes
each question into [`tests/wpt-selectors`](../tests/README.md) with its tree and
with the answer that the page expects. The answers of jsdom itself are not used.
Nobody writes a case by hand.
[`left-out.md`](../tests/wpt-selectors/left-out.md) names every page and every
case that is left out, with the reason: it needs a picture, a user, a script that
runs later, or no standard says it yet.

`HTML5SelectorFaultsTest` checks these cases themselves. It puts a fault into the
search, such as a wrong `:nth-last-child`, an element that comes twice or a wrong
order. The cases must find each fault.

To make the cases again, with Node 24 or later and a checkout of
web-platform-tests at this commit:

```sh
cd scripts/selectors
npm ci
node extract.mjs path/to/wpt
```

### Comparison with jsdom and css-select

[`random.mjs`](../scripts/selectors/random.mjs) makes pages and selectors by
chance, and asks two other libraries for the elements:
[jsdom](https://github.com/jsdom/jsdom) 31.3.0, and
[css-select](https://github.com/fb55/css-select) 7.0.0 on the tree of parse5
8.1.1. The same number gives the same pairs. We compared 5,000 pairs for each of
the numbers 1, 2 and 3 in December 2026. This library found the same elements in
the same order in all 15,000. CI does it with the number 1.

Where the two others differ, the standard decides. Then the program puts the
rules below in the place of css-select, and both must agree on the elements and
their order. A pair for which no rule helps is an error, and there was none. The
program writes the names of the rules next to each such pair, and prints how
often it used each.

| Where | The standard | Who follows it |
| --- | --- | --- |
| A comment next to white space | CSS Syntax 3, 4.3.2: a comment is consumed and gives no token | jsdom |
| Names of elements that are not HTML, such as `linearGradient` | HTML, 4.16.2: "The same selector when compared to other elements must be compared according to its original case." | jsdom |
| Names of attributes of such elements | HTML, 4.16.2: "The same selector when compared to other attributes must be compared according to its original case." | jsdom |
| `[name~=""]` | Selectors 4, 6.1: "if "val" is the empty string, it will never represent anything" | jsdom |
| `:nth-child()` and the like on the root element | Selectors 4, 13.3: "As there was no reason to exclude them from matching elements without parents, or with non-element parents, they have been rephrased to refer to an element's relative index amongst its siblings." | jsdom |
| `:has()` with `+` and `~` | Selectors 4, 4.5: "it represents an element if any of the relative selectors would match at least one element when anchored against this element" | jsdom |
| `:has()` inside `:has()` | Selectors 4, 4.5: "The :has() pseudo-class cannot be nested; :has() is not valid within :has()." | jsdom |
| `:disabled` and other states of forms | HTML, 4.16.3: "The :disabled pseudo-class must match any element that is actually disabled." css-select looks at fewer elements | jsdom |
| `:read-only` on elements that are not HTML | HTML, 4.16.3: "The :read-only pseudo-class must match all other HTML elements." | css-select, with the rule above |
| `:disabled` on the options of a disabled `select` | HTML, 4.15: "an option element that is disabled or whose nearest ancestor select is disabled" | css-select, with the rule above |
| `:dir()` | HTML, 4.16.3: "The :dir(rtl) pseudo-class must match all elements whose directionality is 'rtl'." css-select does not know it | jsdom |
| `:empty` on an element with only white space | Selectors 4, 13.2, says "an element that has no children except, optionally, document white space characters". No browser does so, and web-platform-tests keeps the rule of Selectors 3: "an element that has no children at all". These tests decide here | jsdom |

[`differences.mjs`](../scripts/selectors/differences.mjs) has the rules with links
to the sentences. To repeat the comparison:

```sh
cd scripts/selectors
npm ci
node random.mjs cache/random.json 5000 1
```

CI uses [`.smalltalk.selectors.ston`](../.smalltalk.selectors.ston) for this. Start
Pharo with the environment variable `HTML5_SELECTOR_PAIRS`, which names
this file by its whole path, and run `HTML5SelectorPairsTest`. Without the
variable, these tests are skipped.

## Text and Markdown

| Class | Cases | What is compared |
| --- | --- | --- |
| `HTML5InnerTextSuiteTest` | the tests about `innerText` of [web-platform-tests](https://github.com/web-platform-tests/wpt) at commit `7b578f63` | the text |
| `HTML5TurndownSuiteTest` | the cases of [Turndown](https://github.com/mixmark-io/turndown) at commit `207d76e2`, with their options | the Markdown |
| `HTML5MarkdownGrowthTest` | pages that are large, deep, empty or broken | the time on a small and on a large page, and the text |

[`left-out.json`](../tests/wpt-innertext/left-out.json) names the tests about
`innerText` that need a style sheet or a `style` attribute, each with the reason.
The suite runs these too, and fails when one of them gives the right text, so that
the list has no test too many.

Turndown writes some pages in another way than this library.
[`differences.json`](../tests/turndown/differences.json) has these cases with our
text. For each one, the script `turndown.mjs` asks commonmark.js to make HTML of both
texts, and the pages must be the same. Where they are not, the list has a reason, and
says which page is right.

### There and back

The best question for Markdown is whether a program that reads it gets the same page.
So [`scripts/markdown`](../scripts/markdown/README.md) sends pages there and back:

1. `cases.mjs` takes the HTML of all examples of the CommonMark specification 0.31.2,
   and makes 5,000 pages by chance. Their texts look like Markdown on purpose.
2. This library writes each page as Markdown, in the three ways for
   [what Markdown cannot say](markdown.md#what-markdown-cannot-say).
3. `compare.mjs` reads the Markdown with
   [commonmark.js](https://github.com/commonmark/commonmark.js) 0.31.2, and with
   [micromark](https://github.com/micromark/micromark) 4.0.3 for the parts of GitHub.
   It compares the tree with that of the first page.

The rules for white space, and the faults of the readers that we know, are in
[the README of the scripts](../scripts/markdown/README.md). Its eight rules with a number
were written before the first comparison. The others came after it, and most of them make
the comparison less strict. The README lists them with their reasons. In December 2026,
we compared the pages of the numbers 1 to 5. All came back as they should. CI does it
with the number 1.

The script also reads the texts of three writers with a fault: one forgets a
backslash, one ends a list too early, and one makes a fence too short. It fails when
it does not find each of these faults.

To repeat it, with Node 24 or later:

```sh
cd scripts/markdown
npm ci --ignore-scripts
node turndown.mjs
node cases.mjs cache/cases.json 5000 1
```

CI uses [`.smalltalk.markdown.ston`](../.smalltalk.markdown.ston) for the next step.
Start Pharo with the environment variable `HTML5_MARKDOWN_CASES`, which names this
file by its whole path, and run `HTML5MarkdownCasesTest`. It writes `written.json`
next to the file. Without the variable, this test is skipped. Then compare:

```sh
node compare.mjs cache/cases.json cache/written.json
```

## Articles

Small pages in `HTML5ArticleReaderTest` and the classes next to it test one rule
each. The real pages belong to others, so this repository does not have them.
[`fetch.mjs`](../scripts/article/fetch.mjs) brings them, each time at the same
commit.

### The test pages of Readability

[Readability](https://github.com/mozilla/readability) has 130 test pages at commit
`ab4027a8`. Each has the expected article and the expected facts.
[`compare.mjs`](../scripts/article/compare.mjs) compares them as the tests of
Readability do: both articles go through js-beautify and jsdom, and then the two
trees are walked together. It is stricter in two points: each node must also have the
same parent, and a fact that Readability does not find must not be found here. White
space in the facts is folded first. The program also compares the answer of the fast
test.

All 130 trees are the same but that of `lemonde-1`. 96 pages are the same in all facts
too. The other 34 have one or two differences.
[`explained.json`](../scripts/article/explained.json) has them word for word, with the
reason:

| Pages | Difference |
| --- | --- |
| `breitbart`, `ehow-1`, `ehow-2`, `firefox-nightly-blog`, `iab-1`, `medium-3`, `yahoo-4` | The expected title ends with the name of the site. Here it is left out |
| `buzzfeed-1` | The page has `<meta property="author">`. Readability does not read it, and expects no author |
| `tumblr` | The JSON-LD has `"author": "mcupdate"`, a text. Readability reads only an object, and expects no author |
| `lemonde-1` | The address of a video starts with `//`. Here it is made absolute, and Readability leaves it |
| 28 pages, four of them above | The page has its date in a place that Readability does not read, such as `<time>`. It expects no date |

The program fails when any page has a difference that is not in the list, when one
in the list is gone, and when there are fewer than 130 pages. With `--plant=all`
it checks itself: it takes the second half of the text of each article away, adds a
menu, moves an element out of its parent, changes the author, the direction, the
language or the date, or loses the result. It must find each of these faults in all
pages, those in the list too. Only the language has fewer pages: 56 test pages do not
say what is expected.

### Pages in Shift_JIS

The pages of Readability are all in UTF-8. So two more pages are compared in the same
way. Both are in Shift_JIS, and say so only in a `meta` element:

| Page | What it is | Source |
| --- | --- | --- |
| `novel` | a whole novel of [Aozora Bunko](https://www.aozora.gr.jp/) | [takahashim/aozorabunko_html](https://github.com/takahashim/aozorabunko_html) at commit `de243692` |
| `menu` | an old menu of the same site, with 29 links and two sentences | [yutannihilation/aozorabunko_wo_zip](https://github.com/yutannihilation/aozorabunko_wo_zip) at commit `6a1db03d` |

[`japanese.mjs`](../scripts/article/japanese.mjs) has the address and the SHA-256 of
each. [`fetch.mjs`](../scripts/article/fetch.mjs) gets them with `curl`, and fails when
a page has changed.
[`readability.mjs`](../scripts/article/readability.mjs) asks Readability, at the same
commit, on jsdom, for what is expected. In January 2027 both trees were the same. One
fact was different: the novel has its language only in `xml:lang`, which Readability
does not read. `japanese.mjs` has this difference too. The planted faults were found in
both pages.

```sh
node fetch.mjs pages
node fetch.mjs japanese
node readability.mjs japanese
```

Start Pharo with the environment variable `HTML5_JAPANESE_PAGES`, with the value
`japanese`, and run `HTML5JapanesePagesTest`. Then:

```sh
node compare.mjs --japanese
node compare.mjs --japanese --plant=all
```

CI does this as an optional job, with
[`.smalltalk.japanese.ston`](../.smalltalk.japanese.ston).

The front page of [kakaku.com](https://kakaku.com/) is compared apart from them, in an
optional job of its own. It comes from the copy that the Wayback Machine made on one
day, and the archive often refuses to answer. To compare it, write `kakaku` in place of
`japanese` in all these steps. When the archive is not available, `fetch.mjs` ends with
the status 75, and the job shows a warning that Kakaku was not compared. In
December 2026 it was the same too, but the parents of the nodes, and the facts that
Readability does not find, were not compared yet.

### The benchmark

[article-extraction-benchmark](https://github.com/scrapinghub/article-extraction-benchmark)
at commit `4a3bc979` has 181 pages with the text of their articles. Its own
`evaluate.py` counts how many groups of four words are right.
[`benchmark.mjs`](../scripts/article/benchmark.mjs) runs it on the text of this
library and on that of `@mozilla/readability` 0.6.0 on jsdom 31.3.0. These are the
results of December 2026, made on the same day:

| | F1 | Precision | Recall |
| --- | ---: | ---: | ---: |
| This library | 0.952 ± 0.005 | 0.918 ± 0.008 | 0.988 ± 0.003 |
| `@mozilla/readability` | 0.947 ± 0.005 | 0.914 ± 0.008 | 0.982 ± 0.003 |

The rules are almost the same, so the difference is small. A part of it comes from
the text: this library writes a line for each paragraph, while Readability puts the
last word of one and the first word of the next together. These pages are a check
only. No rule was changed because of them.

### Cut pages

`HTML5ArticlePagesTest` cuts each of the 311 pages at 20 places, which a seed
chooses. Each piece must give an article or the answer that there is none, and
never an error. The class also tests that no page is changed, and that each part
that an explanation leaves out has a reason.

### To repeat it

It needs Node 24 and, for the benchmark, Python 3:

```sh
cd scripts/article
npm ci --ignore-scripts
node fetch.mjs
```

Start Pharo with the environment variable `HTML5_ARTICLE_PAGES`, with any value,
and run `HTML5ArticlePagesTest`. It also writes the articles for the programs.
Without the variable it is skipped. Then:

```sh
node compare.mjs
node compare.mjs --plant=all
node benchmark.mjs
```

CI does this with [`.smalltalk.article.ston`](../.smalltalk.article.ston): the test
pages on Pharo 13 and 14, and the benchmark on Pharo 14.

## Accessibility

`HTML5AccessibilityCasesTest` runs the rules on the
[test cases of the W3C](https://www.w3.org/WAI/content-assets/wcag-act-rules/testcases.json).
Each case is a page. The W3C says whether it passes the rule, fails it, or whether the
rule does not apply. [`tests/act`](../tests/README.md) has all 1,211 cases of 87
rules.

| Test | What is checked |
| --- | --- |
| `testExpectedOutcomes` | each rule of this library gives the expected answer for all its cases |
| `testNoErrors` | each rule has an answer for the pages of all rules |
| `testEveryRuleHasCases` | no rule is without a case, and the titles are those of the W3C |

[`extract.mjs`](../scripts/accessibility/extract.mjs) takes the cases from two
checkouts, at the commits that it names. In a few cases, a script builds a shadow
tree. For these, it runs the script in jsdom and writes the page a second time, with
the tree in it.

```sh
cd scripts/accessibility
npm ci --ignore-scripts
node extract.mjs path/to/wcag-act-rules path/to/act-rules.github.io
```

Other tests:

- `HTML5AccessibilityFaultsTest` checks the tests themselves. It plants a fault into
  the library: it reads `aria-labelledby` in the wrong order, counts a hidden text, or
  takes a role from the wrong element. The cases must find each one.
- `HTML5DamagedPagesTest` cuts, copies and adds pieces in 2,000 pages by chance. The
  random numbers start from a fixed seed, so the pages are always the same. The check
  must have an answer for each one.
- `HTML5AccessibilityDocumentationTest` compares the
  [page about accessibility](accessibility.md) with the rules.

### The specifications of ARIA

The package `HTML5-Accessibility-Generator` writes the roles, the attributes and the
languages from the specifications.
[`fetch-specifications.sh`](../scripts/accessibility/fetch-specifications.sh)
downloads them into `scripts/accessibility/cache/specifications`. Start Pharo with the
environment variable `HTML5_ARIA_SPECIFICATIONS`, which names this folder by its whole
path, and run `HTML5AriaTest`. It tells whether the written methods are still right.
Without the variable, it is skipped.

The list of languages has no fixed version. So a new language makes this test fail.
CI runs it as an optional job, and no change waits for it.

### Comparison with axe-core

[`axe.mjs`](../scripts/accessibility/axe.mjs) asks
[axe-core](https://github.com/dequelabs/axe-core) 4.14.1 for the role and the name of
each element, and for the faults. It runs under jsdom 31.3.0.
`HTML5AxeComparisonTest` compares the answers with those of this library. Each
difference must have an explanation, and the
[page about accessibility](accessibility.md#axe-core) has all of them. The test also
plants faults in the cases of the W3C, and the comparison must see them.

```sh
cd scripts/accessibility
npm ci --ignore-scripts
node axe.mjs cache/axe-cases.json
```

Start Pharo with the environment variable `HTML5_AXE_ANSWERS`, which names this file
by its whole path, and run `HTML5AxeComparisonTest`. Without the variable, it is
skipped. CI does this for the cases of the W3C, with
[`.smalltalk.accessibility.ston`](../.smalltalk.accessibility.ston).

For pages of the web, get them with `fetch.mjs`, as [below](#to-repeat-it-1). The
number says how many of them to take:

```sh
node axe.mjs cache/axe-pages.json ../compare/cache/pages 160
```

Name this file in `HTML5_AXE_ANSWERS`, and the folder with the pages in
`HTML5_AXE_PAGES`. In December 2026 we did this with 160 pages, and each difference
had an explanation. The test plants no faults here, because real pages do not always
have the elements where a planted fault shows.

## The examples

`HTML5ExamplesTest` runs the examples in the class comments, in the README and in
these pages, and compares the results that they show. `HTML5MarkdownExamplesTest`
does it for the class comments of `HTML5-Markdown`, `HTML5ArticleExamplesTest` for
those of `HTML5-Article`, and `HTML5AccessibilityExamplesTest` for those of
`HTML5-Accessibility`.

## Random pages

`HTML5RandomPagesTest` parses pages made of tags in any order. It uses those tags
for which the parser moves nodes that are in the tree already, such as
`selectedcontent` and `template for`. No page may signal an error, and each node
must know its parent and its neighbours.

`HTML5MarkdownRandomPagesTest` writes such pages as Markdown and as text for people.
No page may signal an error. Each word, each image and each value of a field must be in
the text or among the losses, if a browser can show it.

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
[`pages.txt`](../scripts/compare/pages.txt) that answered, from sites of many
countries and ages. Two of them are in Shift_JIS. The names of the encodings were compared with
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
