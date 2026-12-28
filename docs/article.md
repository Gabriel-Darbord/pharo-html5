# The article of a page

A page of a newspaper or a blog has menus, buttons and lists of links around its
article. This package finds the article, and answers it alone: the text as clean
HTML, with its title, author, date, language and summary. The reader view of a
browser does the same.

> [!WARNING]
> The HTML of an article is clean, but it is not safe. A page from a stranger can
> still have a script in it, for example in an attribute such as `onerror`. Before
> you show the article in a browser, give it to a sanitizer. This library has none.

- [Read an article](#read-an-article)
- [From the bytes of a page to Markdown](#from-the-bytes-of-a-page-to-markdown)
- [Is it an article?](#is-it-an-article)
- [Settings](#settings)
- [How the article is found](#how-the-article-is-found)
- [What is cleaned](#what-is-cleaned)
- [What the page says about itself](#what-the-page-says-about-itself)
- [Why a part was kept or left](#why-a-part-was-kept-or-left)
- [What is left out](#what-is-left-out)
- [Readability](#readability)

The package is `HTML5-Article`. The group `Article` loads it with the parser and
the selectors. The group `Core` does not load it.

## Read an article

```smalltalk
| page article |
page := HTML5Parser parse: '<html lang=en><title>Bees in winter | The Garden</title>
	<meta property=og:site_name content="The Garden">
	<meta name=author content="Ada Keeper">
	<meta property=article:published_time content=2024-05-01T10:00Z>
	<ul class=menu><li><a href=/>Home</a><li><a href=/shop>Shop</a></ul>
	<article><h1>Bees in winter</h1>
	<p>Bees do not sleep in winter, and they do not fly either.
	<p>They sit close together, and so they stay warm.</article>
	<footer>Write to us</footer>'.
article := page article.
article title. "'Bees in winter'"
article author. "'Ada Keeper'"
article publishedDate. "2024-05-01T10:00:00+00:00"
article siteName. "'The Garden'"
article language. "'en'"
article summary. "'Bees do not sleep in winter, and they do not fly either.'"
article text lines last. "'They sit close together, and so they stay warm.'"
(article content elementsNamed: 'p') size. "2"
```

`article` answers nil when the page has no text to read. A page without an
article, such as a list of links, can still give one: the best text that was
found.

| Message | Answers |
| --- | --- |
| `title` | the title, without the name of the site |
| `author` | the name, or more names with a comma between them |
| `published` | the date as the page writes it |
| `publishedDate` | the same as a `DateAndTime`, when it is in the form of ISO 8601 |
| `siteName` | the name of the site |
| `summary` | what the page says that it is about, or the first paragraph with text |
| `picture` | the address of the picture that stands for the article |
| `language` | the language, such as `en` or `pt-BR` |
| `direction` | `ltr` or `rtl`, when the page says it |
| `content` | a `div` with the article in it, as a [tree](usage.md) |
| `html` | the same as HTML |
| `text` | the text only, with a line for each paragraph, item and row |

When a page does not say a fact, the answer is nil. A page without a title has an
empty one.

The page is not changed. `content` is a tree of its own, and you can change it.

## From the bytes of a page to Markdown

`markdownFromBytes:charset:address:` does all the steps in one message. It finds the
encoding, parses the page, finds the article, and writes it as [Markdown](markdown.md)
with its title as the first heading:

```smalltalk
| bytes |
bytes := '<title>Bees in winter</title><article><p>They sit <b>close</b> together.
	<p>They eat <a href=/honey>honey</a>.</article>' utf8Encoded.
(HTML5ArticleReader
	markdownFromBytes: bytes
	charset: 'utf-8'
	address: 'https://example.org/bees') lines. "#('# Bees in winter' '' 'They sit **close** together.' '' 'They eat [honey](https://example.org/honey).')"
```

- `charset:` is what the server said in the `Content-Type` of its answer. Give nil when
  it said nothing: the page itself then [names its encoding](encodings.md).
- `address:` is where the page comes from, for the relative addresses in it. The message
  `markdownFromBytes:charset:` leaves them as they are.

The answer is nil when the page has no article. The package is
`HTML5-Article-Markdown`. The group `Article-Markdown` loads it with the packages that it
needs, and `default` loads it too.

This is a real page in Japanese: the novel 吾輩は猫である (*I Am a Cat*) by Natsume
Sōseki, in the library [Aozora Bunko](https://www.aozora.gr.jp/). The page is in
Shift_JIS, so load the group `EastAsian` as well. The server does not say the
encoding, and `charSet` answers nil:

```st
| address response |
address := 'https://www.aozora.gr.jp/cards/000148/files/789_14547.html'.
response := ZnClient new
	beBinary;
	url: address;
	get;
	response.
HTML5ArticleReader
	markdownFromBytes: response contents
	charset: response contentType charSet
	address: address
```

The Markdown starts so:

```markdown
# 吾輩は猫である

#### 一

<ruby><rb>吾輩</rb><rt>わがはい</rt></ruby>は猫である。名前はまだ無い。\
```

To have the facts about the page too, or to choose the style, do the steps one by one.
An article understands `markdown`, and a writer with your settings understands
`textOfArticle:`. Here the small signs that say how a word is read are left out. The
page has only the title and the first sentence of the same novel, and `TextEncoding`
of pharo-encoding makes its bytes:

```smalltalk
| bytes article writer |
bytes := (TextEncoding named: 'Shift_JIS') encode: '<html lang=ja><meta charset=Shift_JIS><title>吾輩は猫である</title>
	<p><ruby><rb>吾輩</rb><rp>（</rp><rt>わがはい</rt><rp>）</rp></ruby>は猫である。名前はまだ無い。'.
article := (HTML5Parser parseBytes: bytes) article.
article title. "'吾輩は猫である'"
article language. "'ja'"
article markdown lines last. "'<ruby><rb>吾輩</rb><rt>わがはい</rt></ruby>は猫である。名前はまだ無い。'"
writer := HTML5MarkdownWriter new.
writer leaveOut: 'rt, rp'; keepNoHTML.
(writer textOfArticle: article) lines. "#('# 吾輩は猫である' '' '吾輩は猫である。名前はまだ無い。')"
```

## Is it an article?

`isProbablyArticle` answers whether it is worth the time to look for an article.
It adds up the lengths of the paragraphs and stops as soon as there is enough
text, so it is much faster. Its answer can be wrong.

```smalltalk
| text |
text := String new: 600 withAll: $a.
(HTML5Parser parse: '<p>' , text) isProbablyArticle. "true"
(HTML5Parser parse: '<p class=comment>' , text) isProbablyArticle. "false"
(HTML5Parser parse: '<ul><li>One<li>Two</ul>') isProbablyArticle. "false"
```

## Settings

Make a reader to change a setting.

```smalltalk
| page reader |
page := HTML5Parser parse: '<article><p class="big note">See <a href=../map>the map</a>.
	<iframe src=https://video.example/7></iframe></article>'.
reader := HTML5ArticleReader new
	address: 'https://example.org/news/today';
	keptClasses: #('note');
	videoHosts: #('video.example').
(reader read: page) content firstElementNamed: 'p'. "<p class=""note"">"
((reader read: page) content firstElementNamed: 'a') attributeAt: 'href'. "'https://example.org/map'"
((reader read: page) content elementsNamed: 'iframe') size. "1"
```

- `address:` is where the page comes from. With it, the addresses of links,
  images and videos become absolute. Without it, they stay as they are, unless the
  page has a `base` element with an absolute address.
- `leastLength:` is how much text the reader wants, 500 characters at first. When
  it finds less, it tries again with looser rules. Take a smaller number for pages
  with short news.
- `videoHosts:` are the sites whose videos stay in the article.
  `HTML5ArticleReader usualVideoHosts` has those that are allowed at first.
- `keptClasses:` are the words that stay in the `class` attributes. At first,
  none does.

A reader has no state of a page, so you can use it again for the next one.

## How the article is found

1. **Prepare.** The reader makes a copy of the body without scripts and styles.
   Where a page has two or more line breaks after each other, a paragraph starts.
2. **Leave what is unlikely.** An element goes when it is hidden, or when its class
   or id has a word such as `sidebar`, `comment` or `footer`, and none such as
   `article` or `main`.
3. **Give points.** Each paragraph gives points to the elements around it: for
   being there, for its commas and for its length. The nearest ones get the most.
   Names such as `story` add points, and names such as `promo` take some away. Then
   the part of the text that is in links lowers the points.
4. **Choose.** The element with the most points is the article. An element around
   it takes its place when the text is in several parts of that one.
5. **Join.** The neighbours of the best element come too, when they have enough
   points, read like text or have the footnotes.
6. **Clean.** See [below](#what-is-cleaned).
7. **Try again.** When there is less text than `leastLength:`, the reader starts
   again. The second time, no name leaves out an element. The third time, names
   give no points either. The fourth time, nothing is left out for its many links.
   When no attempt finds enough, the one with the longest text wins.

Pages without a clear structure:

- **Tables for layout.** A cell counts like a paragraph. A cell with a menu goes,
  and a table with a single cell becomes a `div` or a paragraph. When the article is
  one part of such a table, `content` can have a `td` without its table. An HTML
  parser ignores such a tag.
- **Text in many small elements.** A `div` with only a line of text in it counts as
  a paragraph.
- **Languages without spaces.** No rule counts words, but characters, and the
  commas of all scripts. The fast test takes a Chinese or a Japanese character for
  three letters. The names in step 2 are English words, so a page with names in
  another language is judged by its text alone.

## What is cleaned

These stay: headings, paragraphs, lists, quotations, code, figures with their
captions, tables of data, footnotes with the links to them, and videos from the
allowed sites.

Footnotes stay in an aside or a footer too. Of such an aside or footer, only the
footnotes and the heading before them stay. The same is true for a box of links or
a form with footnotes in it.

The class, the id, the `role` or the `epub:type` must say that an element has
footnotes. Names such as `footnotes`, `post-footnotes`, `footnote-list` and
`doc-endnotes` do. Names such as `has-footnotes`, `text-and-footnotes` and
`footnotes-enabled` do not: they are often around the whole text. In these cases
the footnotes can go:

- The page gives them another name, and has them in an aside or a footer.
- They are in an element whose own name is unlikely, such as
  `<footer class="site-footer">`. It goes in step 2, with all that is in it.
- They are in an aside or a footer beside the best element of step 4, and not in
  it. Only a neighbour that says itself that it has footnotes comes too.

These go: forms and their controls, other asides and footers, buttons to share the
page, lists of links, empty elements, frames from other sites, comments, and the
attributes that only say how something looks.

These are repaired:

- **Images that a script loads later.** The address is taken from another
  attribute, such as `data-src`, or from the `noscript` element after the image.
- **Addresses.** They become absolute, as a browser completes them. An `a` element
  whose address runs a script becomes text.
- **Names of elements.** An `h1` becomes an `h2`, because the title is not in the
  content. A `font` becomes a `span`.

```smalltalk
| page content |
page := HTML5Parser parse: '<article><h1>Cats</h1><p>Cats sleep much, and they hunt at night.
	<figure><img data-src=/cat.jpg><figcaption>A cat</figcaption></figure>
	<form><input><button>Send</button></form></article>'.
content := (HTML5ArticleReader new address: 'https://example.org'; read: page) content.
(content elementsNamed: 'form') size. "0"
(content firstElementNamed: 'img') attributeAt: 'src'. "'https://example.org/cat.jpg'"
(content firstElementNamed: 'figcaption') text. "'A cat'"
```

## What the page says about itself

The reader looks in these places. The first one that has the fact wins.

| Fact | Places, in their order |
| --- | --- |
| title | JSON-LD; `dc:title`, `dcterm:title`, `dcterms:title`; `og:title`; `weibo:article:title`, `weibo:webpage:title`; `title`; `twitter:title`; `parsely-title`; the `title` element |
| author | JSON-LD; `dc:creator`, `dcterm:creator`, `dcterms:creator`; `author`; `parsely-author`; `article:author`, when it is not an address; the text; a property that is only called `author` |
| date | JSON-LD; `article:published_time`; `parsely-pub-date`; `og:published_time`; `dc:date`, `dc:date:issued`; `dcterms:date`, `dcterms:issued`, `dcterms:created`; `date`, `pubdate`, `publishdate`; the element with the `itemprop` `datePublished`; a `time` element with `pubdate`; the first `time` element |
| site | the publisher in JSON-LD; `og:site_name` |
| summary | JSON-LD; `dc:description`, `dcterm:description`, `dcterms:description`; `og:description`; `weibo:article:description`, `weibo:webpage:description`; `description`; `twitter:description`; the first paragraph with text |
| picture | JSON-LD; `og:image`, `og:image:url`, `og:image:secure_url`; `twitter:image`, `twitter:image:src`; the link `image_src`; the first image of the article |
| language | the attribute `lang` of the page, then `xml:lang`; the `http-equiv` `content-language`; JSON-LD; `dc:language`, `dcterms:language`; `og:locale` |

- JSON-LD is read when it uses schema.org and has an article in it.
- The names are those of `meta` elements, in `name` or `property`. A name with a
  point, such as `DC.title`, is the same as one with a colon. When a page has a
  `meta` element twice, the last one counts.
- The author in the text is in an element with `rel=author`, with an `itemprop` for
  the author, or with a class or id such as `byline`. This line is not in the
  content then.
- The name of the site is taken off both ends of the title. The `title` element
  often has it after a sign such as `|`, also when the page does not name its site.

## Why a part was kept or left

`explain:` answers the same article, and what became of each part of the page with
100 characters of text or more.

```smalltalk
| page explanation |
page := HTML5Parser parse: '<ul class=menu><li>' , (String new: 200 withAll: $m) , '</ul>
	<article><p>' , (String new: 600 withAll: $a) , '</article>'.
explanation := HTML5ArticleReader new explain: page.
explanation article title. "''"
(explanation left collect: [ :each | each element name -> each reason ]) first. "#ul->'Its class or its id is that of something beside an article.'"
(explanation kept collect: [ :each | each element name -> each reason ]) first. "#article->'It has the most points.'"
explanation rules. "'All the rules were used.'"
```

`rules` says whether the reader had to try again with looser rules. `body` is the
part for the whole page, and `parts` of a part are those inside it. The `element`
of a part is the one of the page.

In the inspector, each document has the pane *Article*. It shows these parts as a
tree. The parts of the article are green and the others are red, with the reason.

## What is left out

- The package opens no connection. It does not load the page, its images, or the
  next pages of a long article.
- It runs no script and reads no style sheet. Text that a script brings is not
  there, and text that a style sheet hides can stay.
- It does not make the HTML safe. See the warning at the top.
- It does not find the comments of the readers, a list of articles, prices or
  recipes.
- A date in another form than ISO 8601 stays a text. `05/06/2020` does not say
  which number is the month.
- It does not guess the language from the text.

## Readability

The rules are those of [Readability](https://github.com/mozilla/readability) by
Mozilla, which began at Arc90. It has the Apache License 2.0. This library follows
its method, and the code is written anew in Pharo. Readability changes the page
while it works, and looks at the same text again and again. This package works on a
copy, and counts each text once.

The answers differ in these points:

- The name of the site is not in the title, also when `og:title` has it.
- An author is read from a `meta` element with the property `author`, and from
  JSON-LD that has a name alone.
- The language and the date are looked for in more places.
- Text in Chinese or Japanese passes the fast test when it is shorter.
- In a table for layout, a cell with a menu goes.
- A video stays only when its own address is on an allowed site. Another attribute
  counts only while the element has no address, or has `about:blank`. The address
  of an `object` is in `data` and in the `param` elements `movie` and `src`. When it
  has more than one, all must be on allowed sites. All these addresses become
  absolute. An address in another attribute, such as `data-src`, stays as it is.
- Footnotes in an aside or a footer stay.

[Tests](testing.md#articles) says how the two are compared.

[Readability-Pharo](https://github.com/brackendev/Readability-Pharo) is another
subject with the same word. It measures how hard a text is to read, and does not
look for the article of a page.
