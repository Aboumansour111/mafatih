#!/bin/bash
# OCR the Sahifa PDF page by page (Arabic, tessdata_best ara). Output: docs/audit/sahifa_ocr/p<NNN>.txt (PDF page number).
# Usage: TESSDATA_PREFIX=<dir with ara.traineddata> tools/audit/ocr_sahifa.sh [first] [last] [jobs]
# ara.traineddata: https://github.com/tesseract-ocr/tessdata_best/raw/main/ara.traineddata
# OCR output is a READING AID: before copying any word into the app, compare it with the page image.
cd "$(dirname "$0")/../.."
PDF=docs/audit/sources/sahifa-mahdawiya-2026-03.pdf; OUT=docs/audit/sahifa_ocr; mkdir -p $OUT
F=${1:-1}; L=${2:-$(pdfinfo $PDF | awk '/^Pages/{print $2}')}; J=${3:-$(nproc)}
seq $F $L | xargs -P $J -I{} bash -c '
  n=$(printf %03d {}); [ -s '$OUT'/p$n.txt ] && exit 0
  t=$(mktemp -d); pdftoppm -f {} -l {} -r 300 -gray -png '$PDF' $t/pg >/dev/null 2>&1
  tesseract $t/pg*.png '$OUT'/p$n -l ara --psm 4 >/dev/null 2>&1; rm -rf $t'
echo done $(ls $OUT | wc -l) pages
