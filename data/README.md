# Data of the standards

The files of this folder are not ours. `scripts/fetch-data.sh` downloads them,
and nobody changes them by hand.

| File | From | Used for |
| --- | --- | --- |
| `entities.json` | the [HTML Standard](https://html.spec.whatwg.org/entities.json) | The named character references, such as `&copy;`. |
| `encoding/encodings.json` | the [Encoding Standard](https://encoding.spec.whatwg.org/encodings.json) | The labels of each encoding, such as `latin1` for windows-1252. |
| `encoding/index-*.txt` | the [Encoding Standard](https://encoding.spec.whatwg.org/#indexes) | The characters of the encodings that have one byte for each character. |

The direction of characters, for `:dir()`, has no file here. It is in the methods
`leftToRightRanges` and `rightToLeftRanges` of `HTML5Directionality class`, from
the [Unicode Character Database](https://www.unicode.org/ucd/) 18.0.0, under the
[Unicode License](https://www.unicode.org/license.txt).

Copyright © WHATWG (Apple, Google, Mozilla, Microsoft). The text of these
standards is under the
[Creative Commons Attribution 4.0 International License](https://creativecommons.org/licenses/by/4.0/).
Where a part of them goes into source code, that part is under the
[BSD 3-Clause License](https://opensource.org/licenses/BSD-3-Clause) instead.
So it is for the methods that hold this data: `HTML5NamedReferences class >> data`
has the names and their characters, and `HTML5Encoding class >> labels` and
`tables` have the encodings.
