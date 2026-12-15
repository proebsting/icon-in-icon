#!/bin/sh
#
#  special test of translating from a syntax tree saved as JSON
#  (saves the tree of gener.icn, plain and decorated; the IR from each must
#  be the IR from the source, but for the names of labels, and the program built from the ucode of the
#  decorated one must run)

T=astreadtmp
rm -f $T.* astread.out
set -e
cp gener.icn $T.icn
$ICONF -i $T.icn
awk -f ../tools/labels.awk $T.json >$T.direct
for k in -a -A; do
    $ICONF $k $T.icn
    $ICONF -i $T.json
    awk -f ../tools/labels.awk $T.json | cmp $T.direct -
done
$ICONF -A $T.icn
$ICONF -b $T.json
icont -s -o $T.exe $T.u2
./$T.exe </dev/null >astread.out
rm -f $T.*
cmp astread.std astread.out
