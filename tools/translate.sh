#!/bin/sh
#
#  translate.sh TAG FILE.icn [ITRAN]
#
#  Translate one file three ways, into $WORK/TAG/<name>/:
#	u.u1, u.u2	ucode
#	ir.json		IR, optimized
#	irP.json	IR, not optimized, with error conversion (-fd)
#  with the exit status of each in u.rc, ir.rc and irP.rc.  The file is
#  only translated, never run.
#
#  ITRAN is the translator to use, by default the one in bin.
#  Translating with two translators under two tags and comparing the
#  directories (see compare.sh) shows what a change to the translator did
#  to its output.

. "$(dirname "$0")/env.sh"
tag=$1 f=$2 I=${3:-$ITRAN}
b=$(basename "$f" .icn)
O=$WORK/$tag/$(name "$f")
mkdir -p "$O"
cd "$(dirname "$f")"
front="preproc $b.icn : yylex : parse : ast_sem"
limited 300 "$I" $front : u_gen_File -out:"$O/u" >"$O/u.out" 2>"$O/u.err"
echo $? >"$O/u.rc"
limited 300 "$I" $front : ast2ir : optim -O : \
    ir_json -out:"$O/ir.json" >"$O/ir.out" 2>"$O/ir.err"
echo $? >"$O/ir.rc"
limited 300 "$I" $front : ast2ir -fd : \
    ir_json -out:"$O/irP.json" >"$O/irP.out" 2>"$O/irP.err"
echo $? >"$O/irP.rc"
exit 0
