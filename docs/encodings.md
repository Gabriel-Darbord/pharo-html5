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

| Encodings | Decoder |
| --- | --- |
| UTF-8, UTF-16BE, UTF-16LE | yes |
| windows-125x, windows-874, ISO-8859-x, KOI8-R, KOI8-U, IBM866, macintosh, x-mac-cyrillic | yes |
| x-user-defined, replacement | yes |
| GBK, gb18030, Big5, EUC-JP, ISO-2022-JP, Shift_JIS, EUC-KR | no |

A page in an encoding without a decoder signals `HTML5UnsupportedEncoding`, which
has the encoding and its name. If you can decode the page yourself, parse the
string.

```smalltalk
[ HTML5Parser parseBytes: #[ 60 112 62 ] charset: 'sjis' ]
	on: HTML5UnsupportedEncoding
	do: [ :error | error encoding name ]. "'Shift_JIS'"
```

Bytes that are wrong in their encoding signal nothing: they become U+FFFD, as the
standard says.

This package has its own decoders. Those of Pharo have other characters for some
bytes than the standard, such as the bytes 80 to 9F, and signal an error for
others.
