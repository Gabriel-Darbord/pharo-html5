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

## Selectors

A search visits the elements in the order of the document. It matches the
selector on each one from the right: `ul > li a` first asks whether the element
is an `a`.

These are 20 selectors on the same page, which has 340,612 elements, on the same
machine. Each time is the shortest of seven, in milliseconds, without the time to
read the selector.

- **From the right** is what the library does.
- **From the rarest part** is another design that we tried. It takes the part of
  the selector that the fewest elements have, such as an id, finds these elements,
  and goes to the left and to the right from there.
- **With an index** is the second design with a table of all ids, classes and
  names of the page. To build the table takes 414 ms more.

| Selector | Elements | From the right | From the rarest part | With an index |
| --- | ---: | ---: | ---: | ---: |
| `#parsing` | 1 | 41 | 37 | 0 |
| `a` | 69,091 | 37 | 26 | 5 |
| `.example` | 862 | 43 | 39 | 0 |
| `dfn[id]` | 7,198 | 33 | 32 | 2 |
| `a[href^="https:"]` | 16,257 | 73 | 56 | 34 |
| `h2, h3, h4` | 622 | 52 | 51 | 0 |
| `dl.domintro > dt` | 790 | 32 | 72 | 1 |
| `pre > code.idl` | 216 | 32 | 27 | 0 |
| `td:first-child` | 3,498 | 33 | 29 | 1 |
| `tr:nth-child(odd) > td` | 6,517 | 100 | 100 | 41 |
| `ul li a` | 5,527 | 47 | 44 | 20 |
| `p + ul` | 575 | 30 | 28 | 0 |
| `h4 ~ p` | 4,252 | 39 | 33 | 176 |
| `div.example pre code` | 773 | 37 | 88 | 20 |
| `ol.toc > li > a[href*="form"]` | 0 | 58 | 53 | 0 |
| `p:not([class])` | 23,786 | 34 | 31 | 5 |
| `:is(h3, h4, h5) + p` | 464 | 43 | 31 | 4 |
| `p:has(> code)` | 8,883 | 71 | 66 | 39 |
| `dl:has(dt + dd > p)` | 400 | 62 | 63 | 34 |
| `#parsing ~ p code` | 589 | 58 | 76 | 1 |
| All | | 955 | 982 | 383 |

All three found the same elements. To visit all elements and do nothing takes 18
to 20 ms. Without an index, the second design must visit them too, so it is not
faster. With an index it is, but only after about 15 searches in one page.
Such an index would also be wrong after each change of the tree, and the tree
does not say when it changes. So the library has the first design, and the code of
the second one is not in the repository.

### Large pages

A simple search for `:has()`, `:nth-child()`, `~` or a descendant looks at the
same elements again for each element, so its time grows with the square of the
page. Here a search counts the work that it repeats. When it gets too much, it
starts to keep what it found out: the places among siblings, and the answers for
ancestors and for what is inside. The time then grows with the length of the page.

The elements `i` are all children of one element, and one in three has the class
`a`. The elements `div` are all inside each other, with a `b` in the last one. No
element has the class `z`, and there is no `p`. Each time is the shortest of
three.

| Selector | 1,000 elements | 10,000 elements | 100,000 elements |
| --- | ---: | ---: | ---: |
| `i:nth-child(odd)` | 0 ms | 4 ms | 73 ms |
| `i:nth-last-child(2n of .a)` | 1 ms | 8 ms | 106 ms |
| `i:nth-last-of-type(3n)` | 0 ms | 5 ms | 97 ms |
| `.z ~ i` | 6 ms | 69 ms | 295 ms |
| `i:has(~ .z)` | 0 ms | 3 ms | 42 ms |
| `i:has(~ :nth-child(5))` | 1 ms | 6 ms | 122 ms |
| `p div` | 1 ms | 15 ms | 112 ms |
| `div:has(p)` | 0 ms | 2 ms | 22 ms |
| `div:has(b)` | 0 ms | 5 ms | 58 ms |
| `:is(p div) div` | 36 ms | 46 ms | 261 ms |
| `div:lang(fr)` | 1 ms | 10 ms | 202 ms |

A quadratic search would take 100 times longer in each next column.
`HTML5SelectorGrowthTest` checks this with 2,000 and 40,000 elements.

## Text and Markdown

The page is the HTML Standard again, on the same machine. Each time is the shortest
of three, without the time to parse. The memory is all that one run asks for, also
what is free again before its end.

| Text | Time | Memory | Characters |
| --- | ---: | ---: | ---: |
| `innerText` | 635 ms | 378 MB | 4,468,745 |
| `readableText` | 1418 ms | 981 MB | 5,901,614 |
| `markdown` | 2520 ms | 1631 MB | 7,908,945 |

These pages repeat one piece of HTML. The pieces `<div>` and `<table><tr><td>` have
no end tag, so each one is inside the one before.

| Page | Text | 1,000 times | 10,000 times | 100,000 times |
| --- | --- | ---: | ---: | ---: |
| `<p>a <b>b</b> <a href=c>d</a>` | `innerText` | 1 ms, 1 MB | 15 ms, 6 MB | 144 ms, 64 MB |
| `<p>a <b>b</b> <a href=c>d</a>` | `readableText` | 6 ms, 10 MB | 83 ms, 98 MB | 824 ms, 980 MB |
| `<p>a <b>b</b> <a href=c>d</a>` | `markdown` | 14 ms, 24 MB | 162 ms, 238 MB | 1719 ms, 2380 MB |
| `<tr><td>a<td>b` | `innerText` | 1 ms, 0 MB | 15 ms, 4 MB | 133 ms, 39 MB |
| `<tr><td>a<td>b` | `readableText` | 9 ms, 14 MB | 118 ms, 144 MB | 1239 ms, 1501 MB |
| `<tr><td>a<td>b` | `markdown` | 14 ms, 15 MB | 108 ms, 154 MB | 1355 ms, 1543 MB |
| `<ul><li>a</ul>` | `innerText` | 0 ms, 0 MB | 7 ms, 1 MB | 77 ms, 11 MB |
| `<ul><li>a</ul>` | `readableText` | 3 ms, 7 MB | 41 ms, 69 MB | 555 ms, 688 MB |
| `<ul><li>a</ul>` | `markdown` | 8 ms, 7 MB | 50 ms, 74 MB | 682 ms, 738 MB |
| `<div>` | `innerText` | 0 ms, 0 MB | 2 ms, 1 MB | 28 ms, 7 MB |
| `<div>` | `readableText` | 0 ms, 0 MB | 7 ms, 3 MB | 65 ms, 30 MB |
| `<div>` | `markdown` | 0 ms, 0 MB | 7 ms, 3 MB | 69 ms, 30 MB |
| `<table><tr><td>` | `innerText` | 2 ms, 1 MB | 13 ms, 5 MB | 159 ms, 52 MB |
| `<table><tr><td>` | `readableText` | 3 ms, 2 MB | 40 ms, 17 MB | 591 ms, 178 MB |
| `<table><tr><td>` | `markdown` | 4 ms, 4 MB | 44 ms, 38 MB | 558 ms, 387 MB |

The time grows with the length of the page. `HTML5MarkdownGrowthTest` checks this,
and also takes a table of 50,000 rows, elements 10,000 levels deep, and pages that
are empty or broken.

## Articles

The search for an article gives each element its numbers, such as the length of its
text, only once. So its time grows with the length of the page. These pages have
one thing many times. Each time is the shortest of three, without the time to parse
the page.

| Page | 300 | 3,000 | 30,000 |
| --- | ---: | ---: | ---: |
| Paragraphs | 3 ms | 20 ms | 207 ms |
| Lines with breaks between them | 3 ms | 26 ms | 267 ms |
| Links | 4 ms | 34 ms | 339 ms |
| Images that a script loads | 5 ms | 59 ms | 673 ms |
| Parts with the class `comment` | 12 ms | 141 ms | 1430 ms |
| Rows of a table | 6 ms | 63 ms | 546 ms |
| Items of a list | 2 ms | 15 ms | 184 ms |
| Empty elements | 5 ms | 62 ms | 573 ms |
| Elements `time` without a date | 2 ms | 27 ms | 199 ms |
| Attributes of two `div`, one in the other | 2 ms | 7 ms | 93 ms |
| Attributes of an image, each with an address | 2 ms | 9 ms | 85 ms |
| Nested `div` | 5 ms | 59 ms | 480 ms |
| Nested `div`, each with a text | 9 ms | 72 ms | 767 ms |
| Nested `div` around a menu and a text | 2 ms | 15 ms | 156 ms |
| Nested `div` around one word | 2 ms | 14 ms | 160 ms |
| Nested `h1` and `div` around one word | 4 ms | 41 ms | 363 ms |
| Nested `h1` and `div`, each with a letter, and as many words in the title | 5 ms | 57 ms | 514 ms |
| Nested `aside` around footnotes | 2 ms | 17 ms | 192 ms |
| Nested `div`, each with a link, around footnotes | 5 ms | 52 ms | 562 ms |
| Nested `span` | 3 ms | 39 ms | 412 ms |
| Nested lists | 3 ms | 33 ms | 346 ms |
| Nested tables | 8 ms | 60 ms | 883 ms |

A quadratic search would take 100 times longer in each next column.
To explain the page with the menu takes 3, 21 and 211 ms. `HTML5ArticleGrowthTest`
checks all these pages with 400 and 4,000, also for the explanation, the fast test
and the text.

The 311 pages of the [tests](testing.md#articles) have 57 million characters. To
parse them takes 3.1 seconds, to read their articles 2.0 seconds, to explain them
2.6 seconds, and the fast test 0.1 seconds.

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

- **Lists and quotes in each other, all with a text.** In Markdown, and in text for
  people, each line has the signs of all lists and quotes around it. So with *n*
  levels the text itself has *n* times *n* characters. 10,000 levels of
  `<ul><li>x` give 100 MB of Markdown in about 2 seconds.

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

For the selectors, load the group `Tests` and print:

```st
HTML5SelectorBenchmark new
	page: 'single.html';
	report.
HTML5SelectorBenchmark new growthReport
```

`HTML5MarkdownBenchmark` has the same two messages for the text and the Markdown.
