# Text and Markdown

A page, a fragment or an element can become text in three ways:

| Message | Answers | For |
| --- | --- | --- |
| `innerText` | the text as a browser shows it | programs that expect what a browser answers |
| `readableText` | lines that are not too long, with bullets, quotes and notes for the links | people, in a mail or a terminal |
| `markdown` | [CommonMark 0.31.2](https://spec.commonmark.org/0.31.2/), with the tables, the strikethrough and the task lists of [GitHub](https://github.github.com/gfm/) | programs that read Markdown |

- [The text of a browser](#the-text-of-a-browser)
- [Text for people](#text-for-people)
- [Markdown](#markdown)
- [What becomes of each element](#what-becomes-of-each-element)
- [What Markdown cannot say](#what-markdown-cannot-say)
- [What is lost](#what-is-lost)
- [The style](#the-style)
- [Relative addresses](#relative-addresses)
- [Your own rules](#your-own-rules)
- [What is different](#what-is-different)
- [Microdown](#microdown)

To have only the article of a page as Markdown, without its menus, see
[From the bytes of a page to Markdown](article.md#from-the-bytes-of-a-page-to-markdown).

The package `HTML5-Markdown` has all three. The group `Core` does not load it, and
the group `Markdown` loads it with the selectors.

## The text of a browser

`innerText` follows [the HTML Standard](https://html.spec.whatwg.org/multipage/dom.html#the-innertext-idl-attribute):

- There are line breaks around blocks, an empty line around each `p`, a tab
  between the cells of a table, and a line for each `br`.
- White space is one space, but not in `pre`.
- What a browser does not show is not in the text, such as `script` and `style`.

It is a message to an element. `text` is another one: it answers what is written
in the page, as `textContent` does.

```smalltalk
| body |
body := (HTML5Parser parse: '<style>p { color: red }</style><body><h1>Tea</h1>
	<table><tr><td>Black<td>3<tr><td>Green<td>4</table><p>Hot   water<br>first</p>') body.
body innerText lines. "#('Tea' 'Black	3' 'Green	4' '' 'Hot water' 'first')"
```

This library reads no style sheets and no `style` attribute. Each element has the
display that the standard suggests for it, and one with the attribute `hidden` is
not shown.

## Text for people

`readableText` has lines of 72 characters or less:

```smalltalk
| page |
page := HTML5Parser parse: '<h1>Tea</h1><p>See <a href="https://tea.example/">the shop</a>.
	<blockquote>Hot water first.</blockquote><ul><li>Black<li>Green</ul>'.
page readableText lines. "#('Tea' '===' '' 'See the shop [1].' '' '> Hot water first.' '' '- Black' '- Green' '' '[1] https://tea.example/')"
```

`HTML5TextWriter` has the choices:

| Message | Meaning |
| --- | --- |
| `width:` | the longest line. With nil no line is broken. A word that is longer stays whole, and deep in lists and quotes there is always room for some words |
| `bullet:` | what starts an item, such as `* ` |
| `linkStyle:` | `#notes` puts the addresses at the end, `#inline` puts them after each link, and `#none` leaves them out |

A table has its cells in columns. When it is too wide for that, each row becomes
some lines with the name of the column before each cell:

```smalltalk
| page writer |
page := HTML5Parser parse: '<table><tr><th>Name<th align=right>Price<tr><td>Black tea<td>3</table>'.
page readableText lines. "#('Name       Price' '---------  -----' 'Black tea      3')"
writer := HTML5TextWriter new width: 12; yourself.
(writer textOf: page) lines. "#('Name: Black' 'tea' 'Price: 3')"
```

## Markdown

```smalltalk
| page |
page := HTML5Parser parse: '<h1>Tea</h1><p>Take <b>hot </b>water, <i>not</i> 1 * 2 * 3.
	<ol><li>Black<ul><li>Assam</ul><li>Green</ol>'.
page markdown lines. "#('# Tea' '' 'Take **hot** water, *not* 1 * 2 * 3.' '' '1. Black' '   - Assam' '2. Green')"
```

A character of the text gets a backslash only where it would mean something:

```smalltalk
(HTML5Parser parse: '<p>1. a_b_c') markdown. "'1\. a_b_c'"
(HTML5Parser parse: '<p>In 1. a_b_c') markdown. "'In 1. a_b_c'"
(HTML5Parser parse: '<p>*a* 2 * 3') markdown. "'\*a\* 2 * 3'"
```

White space goes out of an emphasis, as `** a**` is not one. A fence is longer
than each line of the same signs in the code. A second list right after another
one gets another bullet, because the same one would make them one list.

`textOf:` of `HTML5MarkdownWriter` does the same as `markdown`, and the writer has
the choices of the next sections. Keep a writer for many pages: it remembers only
what the last one lost.

## What becomes of each element

The columns are what `HTML5MarkdownWriter` writes when it is new, what it writes
with [`keepNoHTML`](#what-markdown-cannot-say), and what `HTML5TextWriter` writes.
"HTML" means that the element stays in the text as it is, and "lost" that it is
among [the losses](#what-is-lost).

| Element | Markdown | With `keepNoHTML` | Text for people |
| --- | --- | --- | --- |
| `p`, `div`, `section`, `article`, `address`, `figure`, `form` and other blocks | a paragraph for each text in it | the same | the same |
| `h1` to `h6` | `# a` | the same | a line; the first two levels have a line under them |
| `ul`, `menu`, `dir` | `- a` | the same | the same |
| `ol` | `1. a`, from the number of `start`; `reversed`, `type` and the `value` of an item are lost | the same | the same |
| `li` with a check box at its start | `- [x] a` | the same | the same |
| such a box without a text after it in its line | HTML, because GitHub takes `- [x]` alone for a text | lost | `- [x]` |
| `blockquote` | `> a` | the same | the same |
| `pre`, `listing`, `xmp` | code between fences, with the language of a class such as `language-st` | the same | the lines as they are |
| `pre` without a text | the images and fields in it, as outside of it | the same | the same |
| `hr` | `***` | the same | a line of dashes |
| `table` | a table, if Markdown can say it, and else HTML | a table, or the texts of its cells below each other; what is lost is in the losses | columns, or a line for each cell |
| `caption` | a paragraph before the table | the same | the same |
| `dl`, `dt`, `dd` | HTML | paragraphs, `dl` is lost | lines, those of `dd` with four spaces, `dl` is lost |
| `details`, `summary` | HTML | paragraphs, `details` is lost | the same |
| `em`, `i`, `cite`, `dfn`, `var` | `*a*` | the same | the text |
| `strong`, `b` | `**a**` | the same | the text |
| `code`, `samp`, `tt` | `` `a` `` | the same | the text |
| `del`, `s`, `strike` | `~~a~~` | the same | the text, lost |
| `a` with `href` | `[a](b)`, or `<b>` when the text is the address | the same | the text and a note |
| `img` | `![alt](src)` | the same | `[alt]`; without `alt` it is lost |
| `br` | a backslash and a new line; `<br>` in a cell | the same; a space in a cell | a new line |
| `q` | the text between “ and ” | the same | the same |
| `sub`, `sup`, `kbd`, `mark`, `u`, `ins`, `abbr` with `title`, `bdo` | HTML | the text, lost | the text, lost |
| `ruby` | HTML | the reading in parentheses, lost | the same |
| `button` | HTML | the text, lost | the text, lost |
| `input`, `select`, `textarea`, `meter`, `progress` | HTML | lost | lost |
| `iframe`, `object`, `embed`, `math`, `video`, `audio` with `controls` | HTML | lost | lost |
| `svg` | its text, lost | the same | the same |
| `canvas`, `map`, `audio` without `controls`, a closed `dialog`, all with `hidden` | lost | lost | lost |
| an element that HTML does not have, `marquee` | the text, lost | the same | the same |
| `span`, `small`, `big`, `font`, `label`, `output`, `time`, `data`, `bdi`, `wbr` | the text | the same | the same |
| `script`, `style`, `template`, `head`, `noscript`, comments | nothing | nothing | nothing |

## What Markdown cannot say

Markdown has no signs for `sub`, for a cell over two columns, or for a table in a
table. The writer has three answers:

| Message | What it writes |
| --- | --- |
| `keepMeaningfulHTML` | HTML for what says something to a reader. This is so when the writer is new |
| `keepNoHTML` | text only. What is lost is in the `losses` |
| `keepAllHTML` | HTML for whatever Markdown would change, also for an attribute `class` or a comment. Who reads the Markdown gets the same tree again, but for the losses |

```smalltalk
| page |
page := HTML5Parser parse: '<p class=note>H<sub>2</sub>O'.
page markdown. "'H<sub>2</sub>O'"
(HTML5MarkdownWriter new keepNoHTML; textOf: page). "'H2O'"
(HTML5MarkdownWriter new keepAllHTML; textOf: page). "'<p class=""note"">H<sub>2</sub>O</p>'"
```

Also with `keepAllHTML`, a script, a style sheet or a comment can be lost. An empty line
in it can end the HTML around it, and nothing else can stand for that line. Text that is
directly in the body, without an element around it, comes back in a paragraph.

A table stays as HTML when a cell goes over several columns or rows, or when a cell
has a heading, a list, a quote, code, a line (`hr`) or another table in it. A table
without headers gets an empty first row, because a table of GitHub cannot be
without one. A header in another row becomes a usual cell, and is among the losses.
Paragraphs in a cell become lines with a `<br>` between them.

For a reader that knows only CommonMark, send `isGitHub: false`. Tables,
strikethrough and task lists are then things that Markdown cannot say.

## What is lost

After `textOf:`, the `losses` of a writer say which elements the text does not
show, in the order of the page. An element that is lost because of what is in it or
after it, such as a link without a text, comes a little later. A loss has the
`element`, and the `attribute` when only that one is lost.

```smalltalk
| writer |
writer := HTML5MarkdownWriter new keepNoHTML; yourself.
writer textOf: (HTML5Parser parse: '<p>H<sub>2</sub>O <video controls src=a></video><table><tr><td colspan=2>b</table>').
writer losses size. "3"
writer losses first element name. "#sub"
writer losses last attribute. "'colspan'"
```

These are not among the losses:

- What a browser does not show either: `script`, `style`, `template`, `head` and
  comments.
- Attributes, but for those that change what the text says: `colspan` and `rowspan`
  of a cell, and `type`, `reversed` and `value` in a list. So `class`, `id`, `lang`
  and the `title` of a paragraph are not there. `keepAllHTML` keeps them.
- What only changes how the text looks: `font`, `small`, `center`.
- In text for people, an emphasis, and the address of an image or of a link with
  the style `#none`.
- With `keepNoHTML`, a line break in a cell, in a heading or in the code of a line, which
  becomes a space.

The text is **not safe HTML**. It has the addresses of the page, also
`javascript:`, and HTML from the page can be in it. Use a sanitizer after the
program that reads the Markdown, when you do not trust the page.

## The style

| Message | Values, the first one is that of a new writer |
| --- | --- |
| `headingStyle:` | `#atx` for `# a`, `#setext` for a line under the first two levels |
| `bullet:` | `'- '`, or `-`, `*` or `+` with one to four spaces |
| `numberMark:` | `'. '`, or `.` or `)` with one to four spaces |
| `codeStyle:` | `#fenced`, or `#indented` where that is possible |
| `fence:` | three signs `` ` ``, or three and more of `` ` `` or `~` |
| `emphasisMark:`, `strongMark:` | `'*'` and `'**'`, or `'_'` and `'__'` |
| `lineBreakStyle:` | `#backslash`, `#spaces` |
| `ruleMark:` | `'***'`, or three and more of `-`, `*` or `_` |
| `linkStyle:` | `#inline`, `#numbered`, `#collapsed`, `#shortcut` |
| `preservesSpacesInCode:` | false: two spaces in a `code` element are one, as a browser shows it |

A style that Markdown does not have is an error at once. Where a style would give
another page, the writer takes another one: `_a_` does not work inside a word, so
it writes `*a*` there.

```smalltalk
| page writer |
page := HTML5Parser parse: '<h1>Tea</h1><p>From <a href="https://tea.example/">the <i>shop</i></a>.'.
writer := HTML5MarkdownWriter new.
writer headingStyle: #setext; emphasisMark: '_'; linkStyle: #numbered.
(writer textOf: page) lines. "#('Tea' '===' '' 'From [the _shop_][1].' '' '[1]: https://tea.example/')"
```

## Relative addresses

`base:` makes the addresses of links and images absolute, by the rules of
[RFC 3986](https://www.rfc-editor.org/rfc/rfc3986#section-5). A `base` element in
the page counts too. An address of a place in the page, such as `#part`, stays.

```smalltalk
| writer |
writer := HTML5MarkdownWriter new base: 'https://tea.example/shop/index.html'; yourself.
writer textOf: (HTML5Parser parse: '<a href="../about">About</a> <a href="#top">Top</a>'). "'[About](https://tea.example/about) [Top](#top)'"
```

## Your own rules

A rule has a [CSS selector](selectors.md) and what to write for the elements that
it matches. Both writers have these messages:

| Message | Meaning |
| --- | --- |
| `on:do:` | write what the block answers |
| `leaveOut:` | write nothing. This is not a loss |
| `keepAsHTML:` | write HTML, for Markdown only |

The block gets the element. If it has two arguments, it also gets the text of what
is in the element. The string that it answers goes into the text without
backslashes. Its lines can end with a line feed, a carriage return or both. When the
block answers nil, the element is written as without a rule. Of two rules for an
element, the later one counts.

```smalltalk
| writer page |
page := HTML5Parser parse: '<nav>Menu</nav><p>Press <kbd>Enter</kbd>, <mark>now</mark>, H<sub>2</sub>O.
	<div class=tip><p>Be <b>quick</b>.</div>'.
writer := HTML5MarkdownWriter new.
writer keepNoHTML; leaveOut: 'nav'; keepAsHTML: 'sub'.
writer on: 'mark' do: [ :element :content | '==' , content , '==' ].
writer on: 'div.tip' do: [ :element :content | '!!! tip ' , content ].
(writer textOf: page) lines. "#('Press Enter, ==now==, H<sub>2</sub>O.' '' '!!! tip Be **quick**.')"
```

## What is different

- `innerText` of an element of SVG or MathML is nil, as in a browser.
- A `noscript` element says nothing, because the parser takes what is in it for one
  text. Parse the page with [`isScripting: false`](usage.md#settings) to have it.
- An address or a mail address that stands in the text without a link can become a
  link on GitHub. The writer does not prevent that.
- Signs of other dialects of Markdown, such as footnotes and mathematics, get no
  backslash.
- Lists and quotes that are inside each other put their signs before each line. In
  a page with *n* of them, all with a text, the Markdown grows with the square of
  *n*.

[Tests](testing.md#text-and-markdown) says how this is checked, and
[Speed and depth](performance.md#text-and-markdown) how long it takes.

## Microdown

[Microdown](https://github.com/pillar-markup/Microdown) is the markup language of
the Pharo documentation, and Pharo has a parser for it. It goes the other way:
from text to a document or to HTML. So does
[MDownToHTMLLambda](https://github.com/mattonem/MDownToHTMLLambda). Neither reads
HTML.

Microdown looks like Markdown but has its own rules, so it does not read all that
this library writes. These are differences that we saw in the Microdown of
Pharo 14:

| Markdown | In Microdown |
| --- | --- |
| `~~a~~` | the strikethrough is `~a~` |
| a line with `---` under a text, `---` and `- - -` alone | text or a list; only `***` is a line |
| code with four spaces, or between `~~~` | text |
| a fence of four signs around one of three | two pieces of code |
| ``` ``a`b`` ``` | three pieces; code cannot have a `` ` `` in it |
| a paragraph or code in an item, after an empty line | the list ends |
| a backslash at the end of a line | no line break |
| `[a][1]` and `<https://a.example>` | text |
| HTML and references such as `&amp;` | text |
| `% a` | is a comment, but text in Markdown |
| `$a$` | is mathematics, but text in Markdown |
