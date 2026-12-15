#!/bin/sh
#
#  special test of break as an operand: the IR generator must accept it,
#  with and without the optimizer, and the program must run as ucode

T=breakrestmp
rm -f $T.* breakres.out
set -e
cp breakres.icn $T.icn
$ICONF -i $T.icn
$ICONF -P -i $T.icn
$ICONF -b $T.icn
icont -s -o $T.exe $T.u2
./$T.exe </dev/null >breakres.out
rm -f $T.*
cmp breakres.std breakres.out
