#!/bin/sh
#
#  roundtrip.sh FILE.icn -- check that one file survives being written as
#  JSON and read back, as a syntax tree and as IR.  The results go to
#  $WORK/rt/<name>/ and one line is written: the name, then "ok" or the
#  checks that failed.
#
#  Syntax tree (ast_json, json_ast):
#	plain-roundtrip, sem-roundtrip
#		the plain and the decorated tree are unchanged by
#		write, read, write
#	redecorate
#		decorating the tree that was read gives the decorated tree
#	ir-plain, ir-sem, ucode1, ucode2
#		the optimized IR made from each tree that was read, and the
#		ucode from the decorated one, are those made directly
#		(but for the names of labels: see labels.awk)
#		(ucode1 is expected to fail for a file that has p{e1,e2}
#		or a call of {} or (): icont places a line and column
#		record at the comma of the one, and generates other code
#		of the same effect for the other, and the parser's notes
#		of these are not in the tree.)
#  IR (ir_json, json_ir):
#	ir-roundtrip, irP-roundtrip
#		the optimized and the unoptimized IR are unchanged by
#		write, read, write
#	ir-late
#		the unoptimized IR, optimized after reading, is the IR
#		optimized directly
#
#  plain.json and sem.json are left for validate.py, ir.json and irP.json
#  for sitecheck.py, joincheck.py and validate.py.

. "$(dirname "$0")/env.sh"
f=$1
b=$(basename "$f" .icn)
n=$(name "$f")
O=$WORK/rt/$n
I=$ITRAN
mkdir -p "$O"
cd "$(dirname "$f")"
front="preproc $b.icn : yylex : parse"
if ! $I $front : ast_json -out:"$O/plain.json" 2>"$O/err"; then
    echo "$n SKIP (does not parse)"
    exit 0
fi
r=""
# same FILE1 FILE2 CHECK -- note CHECK as failed unless the files agree
same() {
    cmp -s "$O/$1" "$O/$2" || r="$r $3"
}

$I $front : ast_sem : ast_json -pretty -out:"$O/sem.json" 2>>"$O/err"
$I json_ast "$O/plain.json" : ast_json -out:"$O/plain2.json" 2>>"$O/err"
$I json_ast "$O/sem.json" : ast_json -pretty -out:"$O/sem2.json" 2>>"$O/err"
$I json_ast "$O/plain.json" : ast_sem : ast_json -pretty -out:"$O/sem3.json" 2>>"$O/err"
same plain.json plain2.json plain-roundtrip
same sem.json sem2.json sem-roundtrip
same sem.json sem3.json redecorate

$I $front : ast_sem : ast2ir : optim -O : ir_json -out:"$O/ir.json" 2>>"$O/err"
$I json_ast "$O/plain.json" : ast_sem : ast2ir : optim -O : \
    ir_json -out:"$O/ir2.json" 2>>"$O/err"
$I json_ast "$O/sem.json" : ast2ir : optim -O : \
    ir_json -out:"$O/ir3.json" 2>>"$O/err"
for x in ir ir2 ir3; do
    awk -f "$ROOT/tools/labels.awk" "$O/$x.json" >"$O/$x.lab"
done
same ir.lab ir2.lab ir-plain
same ir.lab ir3.lab ir-sem

$I $front : ast_sem : u_gen_File -out:"$O/ud" >/dev/null 2>>"$O/err"
$I json_ast "$O/sem.json" : u_gen_File -out:"$O/uj" >/dev/null 2>>"$O/err"
same ud.u1 uj.u1 ucode1
same ud.u2 uj.u2 ucode2

$I json_ir "$O/ir.json" : optim -O : ir_json -out:"$O/ir4.json" 2>>"$O/err"
$I $front : ast_sem : ast2ir : ir_json -out:"$O/irP.json" 2>>"$O/err"
$I json_ir "$O/irP.json" : ir_json -out:"$O/irP2.json" : optim -O : \
    ir_json -out:"$O/ir5.json" 2>>"$O/err"
same ir.json ir4.json ir-roundtrip
same irP.json irP2.json irP-roundtrip
same ir.json ir5.json ir-late
(cd "$O" && rm -f plain2.json sem[23].json ir[2345].json irP2.json *.lab)

echo "$n ${r:-ok}"
