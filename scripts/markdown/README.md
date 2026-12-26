# There and back

These scripts check the Markdown of `HTML5MarkdownWriter` with readers that others wrote.
A page is written as Markdown, a reader makes HTML of it again, and the two pages must have the same tree.

```sh
npm ci --ignore-scripts
node cases.mjs cache/cases.json 5000 1
# In Pharo, HTML5MarkdownCases writes cache/written.json: see docs/testing.md.
node compare.mjs cache/cases.json cache/written.json
```

`cases.mjs` takes the HTML of every example of the CommonMark specification 0.31.2, and makes random pages from a seed.
The random pages have text that looks like Markdown on purpose, such as `1. a`, `*b*`, `# c` and `<d>`.
Some have a link or another inline element with blocks in it, and scripts and comments with empty lines.

The readers are commonmark.js 0.31.2 for CommonMark, and micromark with its extensions for the tables, the strikethrough and the task lists of GitHub.
`package.json` and `package-lock.json` pin them.

## What counts as the same

parse5 reads both pages, the one that went in and the one that came back.
Then these rules apply to both. The eight with a number were written before the first comparison.
Those that came [after it](#rules-that-came-later) have a list of their own.

1. Outside `pre` and `textarea`, white space of any length is one space.
2. There is no space at the start and at the end of a block, and none next to a `br`.
3. A space at the edge of an inline element is outside of it: `a<em> b</em>` is the same as `a <em>b</em>`. The same holds for a no-break space and a `br` at the edge of `em`, `strong` and `del`.
4. A `br` at the end of a block is not there, as a browser shows nothing for it.
5. White space in the attributes `alt` and `title` is one space, and none at their edges.
6. The addresses in `href` and `src` are compared after the percent-encoding of commonmark.js.
7. Text, and inline elements, that stand directly in the body are in a `p`. Markdown has no text outside a paragraph.
8. The order of attributes does not count.

Everything else counts: each element, each attribute, each character of the text, and whether an item of a list has a `p` in it.

## Rules that came later

The first comparisons found differences that we do not take for faults of the writer. For these we added rules, so they are less strict than the first plan:

- An empty `em`, `strong` or `del`, which a space or a `br` leaves behind after rule 3, does not separate them from what follows. This is for rules 2 and 4.
- An item of a list can have its `p` in only one of two readers. The reason is a fault of a reader. `readers.mjs` also repairs another one, see [below](#faults-of-a-reader).

The first plan for the default and for `keepNoHTML` was: all words come back in the same order, and all addresses of links and images. These came later:

- The quotation marks “ and ” do not count, because the writer puts them for a `q` element.
- The address of a link counts only when there is something to see in the link. An `input`, a `select`, a `textarea`, an `iframe` or an `object` is not something to see with `keepNoHTML`.
- A link with blocks in it counts once for each text between the blocks, and not for a `pre`. Markdown has no link over blocks, so the writer makes a link of each text. In a table that Markdown can say it counts once, as a cell is one line.
- With `keepNoHTML`, the texts in a `select`, a `textarea` and an `object` do not count. The writer reports them as lost.
- The text of an image without an address is a word, because the writer keeps only that text.
- A check box is a word, but not with `keepNoHTML`. This rule is stricter than the plan: it finds a `[ ]` that the reader takes for a text.

## Faults of a reader

micromark 4.0.3 reads these in another way than the specification says:

- After a text in a tight item, it leaves out the line feeds of code and of HTML. `readers.mjs` repairs that.
- It puts a `p` in the items of a tight list in a quote when another list follows. commonmark.js does not, but it does not know tables. When nothing else differs in a page, it is enough that one of the two reads each item as it was. The script prints how many pages that were.

## Three kinds of Markdown

- With `keepAllHTML`, the trees must be the same. What the writer reports as lost is counted, and only comments, scripts and style sheets can be.
  A page with such a loss is not compared in this way.
- With the default and with `keepNoHTML`, some elements change on purpose. There, all words of the page must come back in the same order, and all addresses of links and images, but for [the rules that came later](#rules-that-came-later).
- Three writers with a fault on purpose: one forgets a backslash, one ends a list too early, and one makes a fence too short. The comparison must find each of them.

## The cases of Turndown

`turndown.mjs` checks the list in `tests/turndown/differences.json`, where a case has another text than Turndown writes.
Without a reason in the list, commonmark.js must make the same page of both texts.
With a reason, it must not.

```sh
node turndown.mjs
```
