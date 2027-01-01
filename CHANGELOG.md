# Changelog

## Unreleased

- A parser that builds the tree of the HTML Standard from any string, stream,
  file or bytes, with the parse errors and their places.
- Fragments, parsed as the content of a given element.
- The encoding of bytes, found as the standard says, with decoders for UTF-8,
  UTF-16 and all the encodings of the web that have one byte for each character.
- Chinese, Japanese and Korean pages in Shift_JIS, EUC-JP, ISO-2022-JP, GBK, gb18030,
  Big5 and EUC-KR, with the new group `EastAsian`. It loads the project pharo-encoding.
  Without the group, the error `HTML5UnsupportedEncoding` says what to load.
- Elements of SVG and MathML, templates, declarative shadow roots, processing
  instructions, and the `template` elements that fill a marked place.
- Messages to walk, search and change the tree.
- The serialization of the standard, for a node or for its content.
- The changes that let XML hold a tree.
- Inspector panes with the tree, the HTML and the parse errors.
- Search with CSS selectors: `querySelector:`, `querySelectorAll:`, `matches:` and
  `closest:`, after Selectors 4. The package `HTML5-Selectors` has them, and the
  group `Core` does not load it.
- An inspector pane with a field for a selector and the elements that it finds.
- The weight of a selector takes a time that grows with its length. Before, each level
  of `:is()`, `:not()` or `:has()` made it four times longer.
- Text and Markdown in the new package `HTML5-Markdown`, which the group `Core`
  does not load. `innerText` answers the text that a browser shows, and
  `readableText` answers wrapped lines for people. `markdown` answers CommonMark
  with the tables, the strikethrough and the task lists of GitHub.
- `HTML5MarkdownWriter` and `HTML5TextWriter`, with a style, a base for relative
  addresses, rules for the elements that a CSS selector matches, and a list of what
  the text does not say.
- Inspector panes with the text and the Markdown of a node.
- The article of a page, without what is around it: `article` answers its clean
  tree with the title, author, date, site, summary, picture and language, and
  `isProbablyArticle` says fast whether it is worth a try. The method is that of
  Readability. The package `HTML5-Article` has it, and the group `Core` does not
  load it.
- An inspector pane that shows which parts of a page are in its article, and why.
- The article of a page as Markdown in one message, from the bytes and the charset of an
  answer: `markdownFromBytes:charset:address:` of `HTML5ArticleReader`. An article
  understands `markdown`. The new package `HTML5-Article-Markdown` and its group
  `Article-Markdown` have both.
- The accessibility faults of a page: `accessibilityReport` answers each one with its
  element, the ACT rule of the W3C and what to change. The package
  `HTML5-Accessibility` has the rules that the page alone can decide, and the roles
  and the names of elements. The group `Core` does not load it.
- `assertAccessible:` for test cases, with the trait `THTML5AccessibilityAssertion`. A
  check can accept a fault that is known, with its reason. It fails too when a style
  sheet is missing that can change a fault.
- An inspector pane with the accessibility faults of a page and their elements.
- The comparison of Japanese pages with Readability does not need the Wayback Machine
  any more. The page that only the archive has is compared apart from the others.
