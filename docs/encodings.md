# Encodings

`parseBytes:` finds the encoding of a page as the standard says
([13.2.3.2 Determining the character encoding](https://html.spec.whatwg.org/multipage/parsing.html#determining-the-character-encoding)).
The first of these decides:

1. a byte order mark, for UTF-8, UTF-16LE or UTF-16BE;
2. the label that you give as `charset:`, which is what the server said. A label
   that no encoding has does not count;
3. a `meta` element or an XML declaration in the first 1024 bytes;
4. a `meta` element that comes later. The parser then starts again;
5. the default. It is windows-1252, as in browsers for most languages, and
   `defaultEncoding:` changes it.

The document knows the encoding in the end, by its name in the
[Encoding Standard](https://encoding.spec.whatwg.org/):

```smalltalk
| document |
document := HTML5Parser parseBytes: '<meta charset=UTF8><p>é' utf8Encoded.
document encoding. "'UTF-8'"
document body text. "'é'"
```

The parser does not guess an encoding from the letters in a page. The standard
permits it and advises against it.

## What can be decoded

| Encodings | Group to load |
| --- | --- |
| UTF-8, UTF-16BE, UTF-16LE | `Core` |
| windows-125x, windows-874, ISO-8859-x, KOI8-R, KOI8-U, IBM866, macintosh, x-mac-cyrillic | `Core` |
| x-user-defined, replacement | `Core` |
| Shift_JIS, EUC-JP, ISO-2022-JP, GBK, gb18030, Big5, EUC-KR | `EastAsian` |

These are all the encodings of the standard. Bytes that are wrong in their encoding
signal nothing: they become U+FFFD, as the standard says.

## Chinese, Japanese and Korean pages

Many of these pages are in UTF-8 today, and need nothing more. For the older ones,
load the group `EastAsian`. It brings
[pharo-encoding](https://github.com/Gabriel-Darbord/pharo-encoding), at a commit
that the baseline names:

```smalltalk
Metacello new
	githubUser: 'Gabriel-Darbord' project: 'pharo-html5' commitish: 'main' path: 'src';
	baseline: 'HTML5';
	load: #('default' 'EastAsian')
```

Nothing else changes. The parser finds the encoding and reads the page:

```smalltalk
| document |
document := HTML5Parser
	parseBytes: '<meta charset=shift_jis><p>' asByteArray , #[147 250 150 123 140 234].
document encoding. "'Shift_JIS'"
document body text. "'日本語'"
```

Without the group, such a page signals `HTML5UnsupportedEncoding`. The error has the
encoding, and its text says what to load:

```st
[ HTML5Parser parseBytes: bytes charset: 'sjis' ]
	on: HTML5UnsupportedEncoding
	do: [ :error | error messageText ].
"'The page is in Shift_JIS. To read it, load the group EastAsian of BaselineOfHTML5: it has the decoders for Chinese, Japanese and Korean pages'"
```

If you can decode the page yourself, parse the string.

[The article of a page](article.md#from-the-bytes-of-a-page-to-markdown) has an example
with a real page in Japanese.

The first page in one of these encodings takes a little longer, because
pharo-encoding makes the tables then. They stay in memory, and
`TextEncoding releaseTables` lets them go.

## Why the group is optional

This package has its own decoders for UTF-8, UTF-16 and the encodings with one byte
for a character. Those of Pharo have other characters for some bytes than the
standard, such as the bytes 80 to 9F, and signal an error for others.

pharo-encoding follows the standard too, and has all encodings. So there were two
ways: load it only for the encodings that are missing here, or load it always and
give up the decoders of this package. We compared them in December 2026, in Pharo 14
on Windows 11:

| | Optional group | Always pharo-encoding |
| --- | --- | --- |
| Download of the two projects, as zip files | 1.4 MB, and 5.3 MB more with the group | 6.7 MB |
| Load of `Core` from GitHub | 3.0 s, and 1.6 s more with the group | 4.6 s |
| To decode 130 pages in UTF-8, 26 MB | 0.68 s | 0.34 s |
| To decode and parse the same pages | 1.48 s | about 1.1 s |
| Code to keep here | about 24 KB of decoders and tables | none |

Always to load it would make UTF-8 faster, but each program would then download four
times more, and depend on a second project, for encodings that most pages do not
have. So the group is optional, and `default` does not load it. The decoders of this
package stay as they are, with the same text and the same speed for the pages that
they read.
