# Using the tree

- [Parse a page](#parse-a-page)
- [Parse a part of a page](#parse-a-part-of-a-page)
- [Walk the tree](#walk-the-tree)
- [Find elements](#find-elements)
- [Read an element](#read-an-element)
- [Change the tree](#change-the-tree)
- [Write HTML](#write-html)
- [Parse errors](#parse-errors)
- [Settings](#settings)
- [Templates and shadow roots](#templates-and-shadow-roots)
- [XML](#xml)
- [In the inspector](#in-the-inspector)

## Parse a page

| You have | Send to `HTML5Parser` |
| --- | --- |
| a string | `parse: aString` |
| bytes | `parseBytes: aByteArray` |
| bytes, and what the server said of them | `parseBytes: aByteArray charset: aLabelOrNil` |
| a file | `parseFile: aFileReferenceOrPath` |
| a stream of characters or bytes | `parseStream: aStream` |

Each answers an `HTML5Document`. A document always has an `html` element with a
`head`, and then a `body` or a `frameset`, whatever the page has.

```smalltalk
| document |
document := HTML5Parser parse: '<title>Two  words</title><p>One<p>Two'.
document title. "'Two words'"
document rootElement name. "#html"
document body children size. "2"
document html. "'<html><head><title>Two  words</title></head><body><p>One</p><p>Two</p></body></html>'"
```

For bytes, [Encodings](encodings.md) says how the parser finds the encoding.

To load a page from the network, use Zinc, and give the parser the bytes and the
charset of the answer. This package never opens a connection itself.

```smalltalk
| response |
response := ZnClient new
	beBinary;
	url: 'https://example.org/';
	get;
	response.
HTML5Parser parseBytes: response contents charset: response contentType charSet
```

To go from there to the text of an article in one message, see
[From the bytes of a page to Markdown](article.md#from-the-bytes-of-a-page-to-markdown).

## Parse a part of a page

What a tag means depends on what is around it. `parseFragment:in:` takes the
name of the element that the text goes into, or an element of a tree. This is
what a browser does for `innerHTML`.

```smalltalk
(HTML5Parser parseFragment: '<td>1<td>2' in: 'tr') children size. "2"
(HTML5Parser parseFragment: '<td>1<td>2' in: 'div') children size. "1"
(HTML5Parser parseFragment: '<b>x' in: 'title') text. "'<b>x'"
```

`parseFragment:` is for a text that can start with any element. Both answer an
`HTML5DocumentFragment`. To put it into a tree, add it to an element: its
children go there.

## Walk the tree

Every node knows its `parent`, `nextSibling` and `previousSibling`. Documents,
fragments and elements also have `firstChild`, `lastChild` and `children`.
`childElements` leaves out the texts and comments.

```smalltalk
| list names |
list := (HTML5Parser parse: '<ul><li>one</li> <li>two</li></ul>') firstElementNamed: 'ul'.
list children size. "3"
list childElements size. "2"
list lastChild previousSibling text. "' '"
list parent name. "#body"
names := OrderedCollection new.
list root elementsDo: [ :each | names add: each name ].
names asArray. "#(#html #head #body #ul #li #li)"
```

`childrenDo:`, `descendantsDo:` and `elementsDo:` visit nodes in the order of
the page. The kinds of nodes have the tests `isElement`, `isText`, `isComment`,
`isProcessingInstruction`, `isDocumentType`, `isDocument` and `isFragment`.

## Find elements

With a [CSS selector](selectors.md):

```smalltalk
| page |
page := HTML5Parser parse: '<ul><li>1<li class=new>2</ul>'.
(page querySelector: 'ul > li.new') text. "'2'"
(page querySelectorAll: 'li:not(.new)') size. "1"
```

The parser alone, the group `Core`, has these messages:

| Message | Answers |
| --- | --- |
| `elementById:` | the first element with this id, or nil |
| `elementsNamed:`, `firstElementNamed:` | by the name of the tag, in lowercase |
| `elementsWithClass:`, `firstElementWithClass:` | by one word of the attribute `class` |
| `elementsWithAttribute:`, `elementsWithAttribute:value:` | by an attribute |
| `elementsSelect:`, `firstElementSelect:` | by a block |

Send them to a document, a fragment or an element. They look at what is in the
receiver, not at the receiver itself.

The links of a page, and a table as an array of rows:

```smalltalk
| page rows |
page := HTML5Parser parse: '<a href=/one>1</a> <a name=x>-</a> <a href="/two?a=1&amp;b=2">2</a>
	<table id=cities><tr><th>City<th>People<tr><td>Oslo<td>700 000<tr><td>Bergen<td>290 000</table>'.
(page elementsWithAttribute: 'href') collect: [ :each | each attributeAt: 'href' ]. "#('/one' '/two?a=1&b=2')"
rows := (page elementById: 'cities') elementsNamed: 'tr'.
rows collect: [ :row | row childElements collect: [ :cell | cell text ] ]. "#(#('City' 'People') #('Oslo' '700 000') #('Bergen' '290 000'))"
```

## Read an element

```smalltalk
| image |
image := (HTML5Parser parse: '<IMG SRC=a.png Class="big red" alt="A &copy; sign" hidden>') firstElementNamed: 'img'.
image name. "#img"
image attributeAt: 'src'. "'a.png'"
image attributeAt: 'alt'. "'A © sign'"
image attributeAt: 'hidden'. "''"
image attributeAt: 'title'. "nil"
image attributeAt: 'title' ifAbsent: [ 'none' ]. "'none'"
image classes. "#('big' 'red')"
image hasClass: 'red'. "true"
image attributes asArray collect: [ :each | each name ]. "#(#src #class #alt #hidden)"
```

`text` answers all the text in a node, as `textContent` does in a browser. It
also has the text of `script` and `style` elements, and does not add spaces or
line breaks between blocks. For the text that a browser shows, for text that people
read, and for Markdown, see [Text and Markdown](markdown.md).

An element of SVG or MathML answers `#svg` or `#mathml` to `namespace`.

## Change the tree

`addChild:`, `insert:before:`, `remove` and `removeChildren` change the tree.
`attributeAt:put:` and `removeAttribute:` change an element. A node that is
added leaves the place that it had.

```smalltalk
| list |
list := (HTML5Parser parseFragment: '<ul><li>one</ul>') firstChild.
list addChild: (HTML5Element named: 'li').
list lastChild addChild: (HTML5Text with: 'two').
list lastChild attributeAt: 'class' put: 'new'.
list firstChild remove.
list html. "'<ul><li class=""new"">two</li></ul>'"
```

`copyTree` answers a copy of a node and of all that is in it. To change the tree
while you visit it, collect the nodes first.

## Write HTML

`html` writes a node with what is in it, and `innerHTML` only what is in it. They
follow the serialization of the standard, so they answer what a browser answers
for `outerHTML` and `innerHTML`. `writeHTMLOn:` writes on a stream.

```smalltalk
| paragraph |
paragraph := (HTML5Parser parse: '<p title=''"''>1 &lt; 2<br/>&nbsp;') firstElementNamed: 'p'.
paragraph html. "'<p title=""&quot;"">1 &lt; 2<br>&nbsp;</p>'"
paragraph innerHTML. "'1 &lt; 2<br>&nbsp;'"
```

The result does not always parse to the same tree again. The standard gives
examples of such trees. Text in a `script` or a `style` element is written as it
is, so do not put there what you do not trust.

## Parse errors

No page is refused, and none signals an error. What was wrong is in
`parseErrors`, in the order of the page, with the line and the column.

```smalltalk
| document |
document := HTML5Parser parse: '<!DOCTYPE html>
<p id=a id=b>x</b>'.
document parseErrors size. "2"
document parseErrors first code. "#'duplicate-attribute'"
document parseErrors first line. "2"
document parseErrors first column. "11"
```

[Parse errors](errors.md) has the codes.

## Settings

Make an instance to change a setting:

- `isScripting:` is true at first, as in a browser that runs scripts: what is in
  a `noscript` element is then one text. With false it has elements. No script
  is ever run.
- `defaultEncoding:` is for bytes that nothing says the encoding of. It is
  `windows-1252` at first.
- `allowDeclarativeShadowRoots:` is false at first. See below.

```smalltalk
(HTML5Parser new
	isScripting: false;
	parse: '<body><noscript><p>Hello</noscript>') body innerHTML. "'<noscript><p>Hello</p></noscript>'"
```

## Templates and shadow roots

What is in a `template` element is in a tree of its own, which is the `content`
of the element. A search in the page does not find it.

```smalltalk
| template |
template := (HTML5Parser parse: '<template><p>x</p></template>') firstElementNamed: 'template'.
template hasChildren. "false"
template content firstChild html. "'<p>x</p>'"
```

A page can declare a shadow root with `<template shadowrootmode=open>`. A browser
makes one when it opens a page, but not for the parser that scripts can use.
`allowDeclarativeShadowRoots: true` does it here, and `shadowRoot` of the element
answers it. `HTML5Writer` writes shadow roots when you ask for them.

## XML

`HTML5XmlCoercion applyTo: aNode` changes names, comments and characters that XML
does not allow, by the rules that the standard gives for this.

## In the inspector

Inspect a document or any other node. The pane *Tree* shows the tree with the
contents of templates, and a double click opens a node. The pane *HTML* shows the
text, and *Parse errors* the errors with their places. In the pane *Selector* you
write a [CSS selector](selectors.md) and see what it finds. The panes *Text* and
*Markdown* show the node as [text and as Markdown](markdown.md). The pane *Article*
shows which parts of a page are in [its article](article.md), and why. The panes are in the
package `HTML5-Inspector`, which the group `Core` does not load. The pane
*Accessibility* has the [accessibility faults](accessibility.md) of the page. It is in the
package `HTML5-Accessibility-Inspector`.
