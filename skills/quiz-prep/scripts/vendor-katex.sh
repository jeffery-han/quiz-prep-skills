#!/bin/sh
# Copy KaTeX into <dir>/quiz-assets/katex/ so pages in <dir> render offline (Safari file:// blocks ../).
# Usage:  sh vendor-katex.sh <assessment-dir> [katex-version]
set -e
dir=${1:?usage: vendor-katex.sh <dir> [version]}; v=${2:-0.16.11}
dest="$dir/quiz-assets/katex"; mkdir -p "$dest"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://registry.npmjs.org/katex/-/katex-$v.tgz" | tar -xz -C "$tmp"
cp -R "$tmp/package/dist/katex.min.css" "$tmp/package/dist/katex.min.js" "$tmp/package/dist/fonts" "$dest/"
mkdir -p "$dest/contrib" && cp "$tmp/package/dist/contrib/auto-render.min.js" "$dest/contrib/"
echo "KaTeX $v -> $dest"
