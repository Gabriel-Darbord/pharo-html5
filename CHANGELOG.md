# Changelog

## Unreleased

- A parser that builds the tree of the HTML Standard from any string, stream,
  file or bytes, with the parse errors and their places.
- Fragments, parsed as the content of a given element.
- The encoding of bytes, found as the standard says, with decoders for UTF-8,
  UTF-16 and all the encodings of the web that have one byte for each character.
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
