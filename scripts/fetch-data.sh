#!/bin/sh
# Downloads the files of others that this repository keeps, at the versions
# written here, into data/ and tests/. Only a change of version needs it.
# After it, `git status` tells whether a file has changed.
#
#   scripts/fetch-data.sh
set -eu

WPT=8746bafe086e036b5e5be028ac200e4a595ef3d0
HTML5LIB=c5495c539ca8a79c3c5107f5f14010bcff9a35d5
TURNDOWN=207d76e2f837489d587e051f6e0cb6dba10f8302

cd "$(dirname "$0")/.."

get() { # get <address> <file>
	mkdir -p "$(dirname "$2")"
	curl --fail --silent --show-error --location --retry 3 --output "$2" "$1"
}

# The named character references. The HTML Standard has no address for the file
# at one commit; its sha256 when it was taken was
# d741d877ac77c4194c4ad526b5b4a19aef8dfe411ab840a466891cdbb9f362e6
get https://html.spec.whatwg.org/entities.json data/entities.json

# The labels of the encodings, and the tables of those that have one byte for
# each character. ISO-8859-8-I has the table of ISO-8859-8.
encoding=https://encoding.spec.whatwg.org
get $encoding/encodings.json data/encoding/encodings.json
for name in ibm866 \
	iso-8859-2 iso-8859-3 iso-8859-4 iso-8859-5 iso-8859-6 iso-8859-7 \
	iso-8859-8 iso-8859-10 iso-8859-13 iso-8859-14 iso-8859-15 iso-8859-16 \
	koi8-r koi8-u macintosh x-mac-cyrillic windows-874 \
	windows-1250 windows-1251 windows-1252 windows-1253 windows-1254 \
	windows-1255 windows-1256 windows-1257 windows-1258
do
	get $encoding/index-$name.txt data/encoding/index-$name.txt
done

# The tree construction tests.
wpt=https://raw.githubusercontent.com/web-platform-tests/wpt/$WPT
get $wpt/LICENSE.md tests/wpt/LICENSE.md
get $wpt/html/syntax/parsing/resources/README.md tests/wpt/README.md
# One listing gives the names: the API of GitHub answers the whole directory.
curl --fail --silent --show-error --location \
	"https://api.github.com/repos/web-platform-tests/wpt/contents/html/syntax/parsing/resources?ref=$WPT" |
	grep -o '"name": *"[^"]*\.dat"' | cut -d'"' -f4 |
	while read -r name; do
		get "$wpt/html/syntax/parsing/resources/$name" "tests/wpt/$name"
	done

# The tokenizer tests and the encoding tests.
html5lib=https://raw.githubusercontent.com/html5lib/html5lib-tests/$HTML5LIB
get $html5lib/LICENSE tests/html5lib-tests/LICENSE
for name in README.md contentModelFlags.test domjs.test entities.test \
	escapeFlag.test namedEntities.test numericEntities.test \
	pendingSpecChanges.test test1.test test2.test test3.test test4.test \
	unicodeChars.test unicodeCharsProblematic.test xmlViolation.test
do
	get $html5lib/tokenizer/$name tests/html5lib-tests/tokenizer/$name
done
for name in test-yahoo-jp.dat tests1.dat tests2.dat scripted/tests1.dat; do
	get $html5lib/encoding/$name tests/html5lib-tests/encoding/$name
done

# The cases of Turndown, from HTML to Markdown.
turndown=https://raw.githubusercontent.com/mixmark-io/turndown/$TURNDOWN
get $turndown/LICENSE tests/turndown/LICENSE
get $turndown/test/index.html tests/turndown/index.html
