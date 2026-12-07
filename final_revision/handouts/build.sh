#!/bin/sh
set -eu
cd "$(dirname "$0")"
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
for language in zh-CN en; do
    perl -0777 -pe 's/^```math\n(.*?)\n```/\$\$$1\$\$/msg; s/\\gt\s/>/g; s/\\lt\s/</g' "revision.$language.md" > "$tmpdir/revision.$language.md"
    pandoc "$tmpdir/revision.$language.md" -o "revision.$language.pdf" --pdf-engine=xelatex
done
