# Test suites of others

The files of this folder are not ours, and nobody changes them by hand.
`scripts/fetch-data.sh` downloads the first two folders at the commits it names.

| Folder | From | Licence |
| --- | --- | --- |
| `wpt` | [web-platform-tests](https://github.com/web-platform-tests/wpt), the tree construction tests in `html/syntax/parsing/resources` | [BSD 3-Clause](wpt/LICENSE.md) |
| `html5lib-tests` | [html5lib-tests](https://github.com/html5lib/html5lib-tests), the tokenizer tests and the encoding tests | [MIT](html5lib-tests/LICENSE) |
| `wpt-selectors` | web-platform-tests at commit `7b578f63`, the tests about selectors in `dom/nodes` and `css/selectors`. `scripts/selectors/extract.mjs` takes the trees, the selectors and the expected answers from the pages, but not the mail addresses of their authors. [`left-out.md`](wpt-selectors/left-out.md) names what it leaves out | [BSD 3-Clause](wpt-selectors/LICENSE.md) |

[docs/testing.md](../docs/testing.md) says how the tests use them.
