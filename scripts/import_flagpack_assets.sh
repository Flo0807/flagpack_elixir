#!/usr/bin/env bash
# Import only the reviewed assets. Keep local artwork such as SYR untouched.
set -euo pipefail

cd "$(dirname "$0")/.."
revision=6e57695337a46831d3772ab4945d7a7f8e25d5c1
source_url="https://raw.githubusercontent.com/Yummygum/flagpack-core/$revision/lib/flags/l"
flags=(CCK CIV CXR DZA ERI HRV KOR MMR MYT NZL PRK TKL VGB VIR)
stage=$(mktemp -d)
trap 'rm -r "$stage"' EXIT

for flag in "${flags[@]}"; do
  curl -fsSL --retry 3 "$source_url/$flag.svg" -o "$stage/$flag.svg"
  grep -q '<svg[^>]*viewBox="0 0 32 24"' "$stage/$flag.svg" || {
    echo "Unexpected SVG canvas for $flag" >&2
    exit 1
  }
done

cp "$stage"/*.svg assets/flags/
