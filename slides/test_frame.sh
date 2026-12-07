#!/bin/zsh
# Test-compile one or more frames against a deck's own preamble, then render PNGs.
#
# Usage: test_frame.sh <deck.tex> <frames.tex> <outdir>
#   deck.tex   the real deck; everything up to \begin{document} is reused as the preamble
#   frames.tex a file holding only \begin{frame}...\end{frame} blocks
#   outdir     a NEW folder (in the scratchpad) for the .pdf, .log and p01.png, p02.png, ...
#
# Prints the overfull/underfull/error lines from the log; no output there means clean.
# Graphics paths are resolved from the deck's folder, so figures/... keeps working.
set -e
deck=${1:A}; frames=${2:A}; out=${3:A}
here=${0:A:h}
mkdir -p "$out"
tex="$out/test.tex"
sed -n '1,/\\begin{document}/p' "$deck" > "$tex"
cat "$frames" >> "$tex"
print '\n\\end{document}' >> "$tex"
cd "${deck:h}"
export PATH=/Library/TeX/texbin:$PATH
for i in 1 2; do pdflatex -interaction=nonstopmode -output-directory "$out" "$tex" >/dev/null || true; done
grep -n -i "overfull\|underfull \\\\vbox\|^!" "$out/test.log" || print "clean: no overfull/underfull/errors"
swift "$here/render.swift" "$out/test.pdf" "$out" >/dev/null 2>&1 && print "rendered: $(ls $out/p*.png | wc -l | tr -d ' ') page(s) in $out"
