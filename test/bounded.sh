#!/bin/sh
#
#  special test of which operands can be resumed
#
#  Each line below has one generator, the keyword &features, in a different
#  place.  For each the test shows
#	what the tree says of it:  b(ounded) or u(nbounded)
#	whether the IR ever resumes it, and whether the IR made with -fd
#	    does, in which a run-time error is a failure:  r(esumed) or -
#	    (where the line has another generator, it may be that one)

T=boundedtmp
rm -f $T* bounded.out
cat >$T.icn <<'EOF2'
procedure p(x, y)
   &features
   x := &features
   x := &features + 1
   x := &features + y
   x := y + &features
   x := &features + g()
   x := g() + &features
   x := (&features > 1)
   x := -&features
   x := \&features
   x := *&features + 1
   x := &features.a
   x := &features[1]
   x[1] := &features
   x.a := &features
   &pos := &features
   x ||:= &features
   x <:= &features
   x :=: (y := &features)
   x <- &features
   x := (y <- &features)
   x := [&features, 1]
   x := [&features, g()]
   x := (&features & 1)
   x := (&features, g())
   x := (&features ? 1)
   x := (&features ? g())
   x := ("a" ? &features)
   x := (&features ? x := 2) + 1
   x := &features \ 2
   x := 3 \ &features
   x := |&features
   x := (&features | 1)
   x := if y then &features
   x := if &features then y
   x := case &features of { 1: 2 }
   x := case y of { &features: 2 }
   x := case y of { 1: &features }
   x := {&features; 1}
   x := {1; &features}
   x := (repeat break &features)
   x := (y = 1) + (while x do break &features)
   x := create &features
   x := g(&features)
   every x := &features
   every x := 1 to 3 do y := &features
   not (x := &features)
   suspend &features
   return -&features
end
EOF2

$ICONF -A $T.icn
#  in this form each member is on a line of its own
awk '/"id":"features"/ { seen = 1 }
    seen && /"line":/ { line = $0; sub(/.*"line":/, "", line); sub(/,.*/, "", line) }
    seen && /"boundedness":/ {
	print line, ($0 ~ /"bounded"/ ? "b" : "u")
	seen = 0
    }' $T.json >$T.tree

#  print the lines of the sites that are resumed
resumed() {
    tr '{' '\n' <$T.json |
    awk '/"type":"ResumeSite"/ { seen = 1; next }
	seen && /"type":"Coordinate"/ {
	    sub(/.*"line":/, ""); sub(/,.*/, ""); print
	    seen = 0
	}' | sort -u
}
$ICONF -i $T.icn
resumed >$T.ir
$ICONF -fd -i $T.icn
resumed >$T.irf

awk '
    FILENAME ~ /tree$/ { tree[$1] = $2; next }
    FILENAME ~ /ir$/   { ir[$1] = 1; next }
    FILENAME ~ /irf$/  { irf[$1] = 1; next }
    /&features/ {
	print tree[FNR], (FNR in ir ? "r" : "-"), (FNR in irf ? "r" : "-"), $0
    }' $T.tree $T.ir $T.irf $T.icn >bounded.out
rm -f $T*
cmp bounded.std bounded.out
