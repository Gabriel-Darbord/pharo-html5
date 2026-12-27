# Test suites of others

The files of this folder are not ours, and nobody changes them by hand, but for the
lists that the table names. `scripts/fetch-data.sh` downloads `wpt`,
`html5lib-tests` and `turndown` at the commits it names.

| Folder | From | Licence |
| --- | --- | --- |
| `wpt` | [web-platform-tests](https://github.com/web-platform-tests/wpt), the tree construction tests in `html/syntax/parsing/resources` | [BSD 3-Clause](wpt/LICENSE.md) |
| `html5lib-tests` | [html5lib-tests](https://github.com/html5lib/html5lib-tests), the tokenizer tests and the encoding tests | [MIT](html5lib-tests/LICENSE) |
| `wpt-selectors` | web-platform-tests at commit `7b578f63`, the tests about selectors in `dom/nodes` and `css/selectors`. `scripts/selectors/extract.mjs` takes the trees, the selectors and the expected answers from the pages, but not the mail addresses of their authors. [`left-out.md`](wpt-selectors/left-out.md) names what it leaves out | [BSD 3-Clause](wpt-selectors/LICENSE.md) |
| `wpt-innertext` | web-platform-tests at commit `7b578f63`, the tests about `innerText`. `scripts/markdown/innertext.mjs` takes the HTML and the expected texts from the pages. `left-out.json` is ours: it names the tests that need a style sheet | [BSD 3-Clause](wpt-innertext/LICENSE.md) |
| `turndown` | [Turndown](https://github.com/mixmark-io/turndown) at commit `207d76e2`, its page `test/index.html` as it is. `differences.json` is ours: it names the cases where this library writes another text | [MIT](turndown/LICENSE) |
| `act` | the test cases of the [ACT rules](https://act-rules.github.io/) of the W3C, from [wcag-act-rules](https://github.com/w3c/wcag-act-rules) at commit `93c033bb`, which takes them from act-rules.github.io at `9741a95e`. `scripts/accessibility/extract.mjs` puts all of them into one file. It adds the page after its scripts when a script builds a shadow tree | [W3C Software and Document Notice](act/LICENSE.md) |

[docs/testing.md](../docs/testing.md) says how the tests use them.
