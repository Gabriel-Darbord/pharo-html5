# Speed and depth

The time that the parser needs grows with the length of the page. Its depth has
no limit but the memory: every algorithm here is a loop, so a page with 100,000
elements inside each other does not fill the stack.

## Measurements

In Pharo 14 on Windows 11, on an Intel Core i7-12700KF, in December 2026. Your
machine gives other numbers; compare the columns, not the milliseconds. Each
time is the shortest of three. A parser that needed more than 60 seconds was
stopped.

The page is the HTML Standard itself, from the
[pinned snapshot](standard.md). The other texts are made to be deep or slow.

| Text | HTML5 | XMLParserHTML | Soup |
| --- | ---: | ---: | ---: |
| The page, 15.2 million characters | 2130 ms | 1416 ms | over 60 s |
| 1,000 paragraphs with links | 12 ms | 18 ms | 279 ms |
| 100,000 nested `div` | 123 ms | 249 ms | 1941 ms |
| 10,000 open `b`, all different | 56 ms | 33 ms | 605 ms |
| 10,000 open `b`, then 10,000 `</i>` | 65 ms | 61 ms | 724 ms |
| 10,000 times `<a><div>` | 47 ms | 56 ms | 313 ms |
| 10,000 nested tables | 50 ms | 56 ms | over 60 s |
| 10,000 attributes in one tag | 19 ms | 16 ms | 1001 ms |
| 1,000,000 times `&` | 287 ms | 56 ms | 8484 ms |
| 100,000 times `&notit` | 152 ms | 30 ms | 971 ms |
| 1,000,000 times `<` | 1272 ms | 29 ms | error |
| 100,000 times `<!--` | 45 ms | 13 ms | over 60 s |

The other two parsers are
[XMLParserHTML](https://github.com/pharo-contributions/XML-XMLParserHTML) at
commit `44540512` and [Soup](https://github.com/pharo-contributions/Soup) at
commit `6f3801ee`. XMLParserHTML refuses a page of this size until its limits are
removed, as was done here. The three do not do the same work: only the first
follows the standard, and it also keeps the place of each parse error: a text of
a million `<` has a million of them. The error of Soup is `SubscriptOutOfBounds`.

The 281 pages of the [comparison with parse5](testing.md#comparison-with-parse5)
have 107 MB. The parser reads them in 15 seconds, from bytes to trees.

## Where a page can still be slow

In these cases the standard asks for a tree, or for a search, that grows faster
than the text. A browser has the same work.

- **Open formatting elements before many blocks.** The parser opens `b`, `i`,
  `font` and the like again in each block. When *n* of them are open and *m*
  blocks follow, the tree has *n* times *m* elements.
- **`selectedcontent`.** Each one gets a copy of the selected option.
- **Options in deep elements of a `select` with `selectedcontent`.** When a copy
  or a patch has taken nodes out of the `select`, the parser asks for each option
  that can be selected whether it is still in the `select`. When a patch adds
  options, it also asks which one comes last. For both it goes up through all
  ancestors, as the standard does, so *n* options in *n* nested elements take *n*
  times *n* steps. A `selectedcontent` without an end tag is enough for it. 20,000
  such options then take about 4 seconds.
- **`template for` with the same name many times.** The parser looks for the first
  mark with this name in the order of the page. 10,000 marks and 10,000 templates
  take 4 seconds.

If you parse what others send you, limit the length of the text first. For such a
text, also limit the time, with `valueWithin:onTimeout:`.

## To repeat it

Save https://html.spec.whatwg.org/ in a file and load the group `Benchmarks`. To
compare, load the two other parsers too. Then print:

```st
HTML5Benchmark new
	page: 'single.html';
	report
```
