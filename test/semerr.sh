#!/bin/sh
#
#  special test of the errors that the ast_sem translator phase reports

#  try 'expression' [iconf option]
try() {
    echo "--- $1${2:+ (iconf $2)}"
    printf '%s\n' "procedure main()" "   local e" "   $1" "end" >semerrtmp.icn
    $ICONF ${2:--i} semerrtmp.icn 2>&1
    echo "exit status $?"
}

#  tryprog 'line' 'line' ... [-b]	try a whole program
tryprog() {
    : >semerrtmp.icn
    opt=-i
    note=
    for line; do
	if [ "$line" = -b ]; then
	    opt=-b
	    note=" (iconf -b)"
	else
	    echo "$line" >>semerrtmp.icn
	fi
    done
    echo "--- $(tr '\n' ';' <semerrtmp.icn)$note"
    $ICONF $opt semerrtmp.icn 2>&1
    echo "exit status $?"
}

(
try 'next'
try 'break'
try 'while e do { e := 1; break break }'
try 'e := create return'
try 'e := create fail'
try 'e := create suspend 1'
try 'e := create { e := create 1; return }'
try 'e := write{1, return}'
# a create expression cannot exit or continue a loop outside it
try 'while e do { e := create break; next }'
try 'while e do e := create next'
try 'while e do write{1, break}'
try 'while e do { e := create break; next }' -b
# the ucode generator relies on the same checks
try 'break' -b
try 'e := create return' -b
try 'e := create suspend 1' -b
# these are valid
try 'while e do { e := create while e do break; next }'
try 'e := create 1; return e'
try 'repeat while e do break break'
try 'while e do { e := create while e do break; next }' -b
# redeclarations
tryprog 'procedure main(a, a)' 'end'
tryprog 'procedure main()' 'local a, a' 'end'
tryprog 'procedure main()' 'static a' 'static a' 'end'
tryprog 'procedure main(a)' 'local a' 'end'
tryprog 'procedure main()' 'local a' 'static a' 'end'
tryprog 'record r(a, b, a)' 'procedure main()' 'end'
tryprog 'procedure p()' 'end' 'procedure p()' 'end'
tryprog 'procedure p()' 'end' 'record p(a)'
tryprog 'record r(a)' 'record r(b)'
tryprog 'procedure main(a, a)' 'break' 'end'
tryprog 'procedure main(a, a)' 'end' -b
tryprog 'procedure main(a)' 'static a' 'end' -b
tryprog 'record r(a)' 'record r(b)' -b
tryprog 'invocable foo' 'procedure main()' 'end'
tryprog 'invocable foo' 'procedure main()' 'end' -b
tryprog 'invocable all, "foo", "-":1' 'procedure main()' 'end'
# which keywords are valid is left to the code generator: here, that of ucode
tryprog 'procedure main()' 'write(&bogus)' 'end' -b
tryprog 'procedure main()' '&bogus' 'end' -b
tryprog 'procedure main()' 'write(&bogus)' 'end'
# these are valid
try 'while e do { e := create while e do break; next }'
tryprog 'global p, g, g' 'procedure p(g)' 'end' 'global p, g' 'record r(p, g)'
tryprog 'procedure write(x)' 'local p' 'end' 'procedure p(write)' 'end' -b
) >semerr.out
rm -f semerrtmp.icn semerrtmp.json semerrtmp.u1 semerrtmp.u2
cmp semerr.std semerr.out
