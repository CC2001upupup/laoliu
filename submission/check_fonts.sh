#!/bin/sh
# List the fonts of a PDF whose BaseFont has no subset prefix (ABCDEF+Name).
# These are the fonts that the PaperPlaza / PaperCept "Not subset check" hits.
#
#   check_fonts.sh figure.pdf     a figure PDF (MATLAB writes PDF 1.4, readable as is)
#   check_fonts.sh paper.tex      a paper: compiled once into a temporary folder
#                                 with \pdfobjcompresslevel=0, the project is not touched
#
# Prints nothing but "ok" when every font has a prefix.
set -e
[ $# -eq 1 ] || { echo "usage: $0 file.pdf|file.tex" >&2; exit 2; }
[ -f "$1" ] || { echo "$1: no such file" >&2; exit 2; }
case "$1" in
  *.tex)
    dir=$(cd "$(dirname "$1")" && pwd); job=$(basename "$1" .tex)
    tmp=$(mktemp -d)
    ( cd "$dir" && pdflatex -interaction=nonstopmode -output-directory="$tmp" \
        "\pdfobjcompresslevel=0 \input{$job}" >/dev/null 2>&1 ) || true
    pdf="$tmp/$job.pdf"
    [ -f "$pdf" ] || { echo "compilation produced no PDF; see $tmp/$job.log" >&2; exit 1; }
    ;;
  *)
    pdf="$1"
    if LC_ALL=C grep -a -q '/ObjStm' "$pdf"; then
      echo "$1 uses object streams, so its fonts cannot be read this way." >&2
      echo "Pass the .tex file instead, or check each figure PDF." >&2
      exit 2
    fi
    ;;
esac
hits=$(LC_ALL=C grep -a -o '/BaseFont */[A-Za-z0-9_+-]*' "$pdf" | sed 's/.*\///' | grep -v '+' | sort | uniq -c || true)
[ -z "$tmp" ] || rm -rf "$tmp"
if [ -n "$hits" ]; then
  echo "fonts without a subset prefix (count, name):"; echo "$hits"; exit 1
fi
echo "ok"
