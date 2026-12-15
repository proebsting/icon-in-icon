#!/bin/sh
#
#  special test that the IR of every test program obeys the rules that
#  tran/ir.icn states, optimized and not, with and without error
#  conversion, as the checkers in ../tools judge it
#
#  This needs python3; without it the test is skipped.

if command -v python3 >/dev/null 2>&1; then
    :
else
    echo "   python3 not found; ircheck test skipped"
    exit 0
fi

T=irchecktmp.d
rm -rf $T ircheck.out
mkdir $T
for F in *.icn; do
    B=`basename $F .icn`
    cp $F $T/
    [ -r $B.dat ] && cp $B.dat $T/
done
(
cd $T
N=0
for F in *.icn; do
    B=`basename $F .icn`
    # tpp*.icn are tests of the preprocessor's errors, and their parts
    case $B in tpp*) continue;; esac
    for OPT in "-i" "-P -i" "-fd -i" "-P -fd -i"; do
	../$ICONF $OPT $F || echo "$B: not translated with $OPT"
	mv $B.json "$B`echo $OPT | tr -d ' '`.json"
    done
done
for C in sitecheck joincheck nestcheck varcheck; do
    if python3 -I ../../tools/$C.py *.json >$C.tmp 2>&1; then
	echo "$C: ok"
    else
	echo "$C: FAILED"
	cat $C.tmp
    fi
done
) >ircheck.out 2>&1
rm -rf $T
cmp ircheck.std ircheck.out
