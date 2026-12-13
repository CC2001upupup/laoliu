#!/bin/sh
# Rewrite a PDF (a MATLAB figure, or a whole compiled paper) with Ghostscript so
# that every font is subset-embedded under a prefixed name (ABCDEF+Name).
# The page size is kept and vector content stays vector.
#
#   fix_pdf.sh in.pdf out.pdf
#
# Never overwrites: out.pdf must not exist. Replace the original yourself after
# looking at the result, and keep a copy of the original.
set -e
[ $# -eq 2 ] || { echo "usage: $0 in.pdf out.pdf" >&2; exit 2; }
[ -f "$1" ] || { echo "$1: no such file" >&2; exit 2; }
[ ! -e "$2" ] || { echo "$2 exists; not overwriting" >&2; exit 2; }
command -v gs >/dev/null 2>&1 || { echo "Ghostscript (gs) not found" >&2; exit 2; }
gs -q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dCompatibilityLevel=1.4 \
   -dPDFSETTINGS=/prepress -dEmbedAllFonts=true -dSubsetFonts=true \
   -dAutoRotatePages=/None -dDownsampleColorImages=false \
   -dDownsampleGrayImages=false -dDownsampleMonoImages=false \
   -sOutputFile="$2" "$1"
echo "wrote $2"
