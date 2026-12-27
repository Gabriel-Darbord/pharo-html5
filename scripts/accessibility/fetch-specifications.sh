#!/bin/sh
# Downloads the specifications from which HTML5AriaGenerator writes the roles,
# the attributes and the languages, into scripts/accessibility/cache. The
# repository does not keep them. Only a change of version needs this script,
# and the test that compares the generated methods with them.
#
#   scripts/accessibility/fetch-specifications.sh
set -eu

cd "$(dirname "$0")"
mkdir -p cache/specifications

get() { # get <address> <file>
	curl --fail --silent --show-error --location --retry 3 \
		--output "cache/specifications/$2" "$1"
}

get https://www.w3.org/TR/2023/REC-wai-aria-1.2-20230606/ wai-aria-1.2.html
get https://www.w3.org/TR/2018/REC-graphics-aria-1.0-20181002/ graphics-aria-1.0.html
get https://www.w3.org/TR/2017/REC-dpub-aria-1.0-20171214/ dpub-aria-1.0.html
get https://www.w3.org/TR/2025/REC-dpub-aria-1.1-20250612/ dpub-aria-1.1.html
# The registry has no address for one version. Its second line has its date.
get https://www.iana.org/assignments/language-subtag-registry/language-subtag-registry language-subtag-registry
