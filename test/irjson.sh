#!/bin/sh
#
#  special test of the JSON form of the intermediate representation:
#  that it conforms to tran/icon-ir.schema.json, that reading it back
#  loses nothing, and that documents which are not acceptable are refused

SCHEMA=../tran/icon-ir.schema.json
T=irjsontmp

rm -f irjson.out $T*
set -e
icont -u -s -o $T.chk schemachk.icn
cp nextctl.icn $T.icn

# try 'what it shows' command...	run a command that should fail
try() {
    echo "$1:"
    shift
    if "$@" 2>&1 | sed 's/^.*\.json: //'; then :; fi
}

(
$ICONF -i $T.icn
mv $T.json $T.opt.json
$ICONF -P -i $T.icn
mv $T.json $T.unopt.json

./$T.chk $SCHEMA $T.opt.json $T.unopt.json | sed "s/$T\.//"

# written, read and written again
for k in opt unopt; do
    $ITRAN json_ir $T.$k.json : ir_json -out:$T.again.json
    cmp $T.$k.json $T.again.json && echo "$k: unchanged by reading and writing"
done

# optimized after it is read
$ITRAN json_ir $T.unopt.json : optim -O : ir_json -out:$T.again.json
cmp $T.opt.json $T.again.json && echo "unopt: optimized as if never written"

# the optimizer leaves optimized procedures alone
$ITRAN json_ir $T.opt.json : optim -O : ir_json -out:$T.again.json
cmp $T.opt.json $T.again.json && echo "opt: not optimized twice"

# "suspends" is of the code as it is written: the optimizer removes the
# suspend of "gone", which cannot be reached, but not that of "kept"
cat >$T.s.icn <<'EOF'
procedure gone()
   return 1
   suspend 2
end
procedure kept()
   suspend 2
end
EOF
for o in "-P" ""; do
    $ICONF $o -i $T.s.icn
    echo "suspends${o:+ ($o)}:" \
        `grep -o '"name":"[gk][a-z]*","paramList\|"suspends":[a-z0-9]*' $T.s.json |
            sed 's/"name":"//; s/",.*//; s/"suspends"://'`
done
$ITRAN json_ir $T.s.json : ir_json -out:$T.again.json
cmp $T.s.json $T.again.json && echo "suspends: unchanged by reading and writing"

# documents that are refused
sed 's/"version":1,/"version":2,/' $T.opt.json >$T.bad1.json
try 'another version' $ITRAN json_ir $T.bad1.json
sed '1,/"type":"Goto",/s/"type":"Goto",/"type":"Goto","extra":1,/' \
    $T.opt.json >$T.bad2.json
try 'an unknown member' $ITRAN json_ir $T.bad2.json
# (where the first Goto is depends on how the translator was built)
try 'an unknown member, to the schema' ./$T.chk $SCHEMA $T.bad2.json |
    sed 's/List\[[0-9]*\]/List[N]/g'
sed 's/"revision":1,/"revision":2,/' $T.bad2.json >$T.bad3.json
$ITRAN json_ir $T.bad3.json : ir_json -out:$T.again.json
cmp $T.opt.json $T.again.json &&
    echo "a later revision: the unknown member is ignored"
sed '1,/"type":"Goto",/s/"type":"Goto",/"type":"Gotoo",/' $T.opt.json >$T.bad4.json
try 'an unknown instruction' $ITRAN json_ir $T.bad4.json
$ICONF -a $T.icn
try 'a syntax tree' $ITRAN json_ir $T.json
cp $T.opt.json $T.json
try 'ucode from IR' $ICONF -b $T.json
) >irjson.out
rm -f $T*
cmp irjson.std irjson.out
