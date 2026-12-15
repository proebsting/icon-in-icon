#  labels.awk -- rename the labels of IR written as JSON, for comparison
#
#  usage:  awk -f labels.awk file.json
#
#  The names of labels are made from the numbers of the syntax tree's
#  nodes, and those differ between a tree that was parsed and one that was
#  read from JSON.  This names each label by the order in which it first
#  appears, so that the IR from the two can be compared: it must then be
#  identical.

{
    out = ""
    rest = $0
    while (match(rest, /"type":"Label","value":"[^"]*"/)) {
	s = substr(rest, RSTART, RLENGTH)
	if (!(s in name))
	    name[s] = "\"type\":\"Label\",\"value\":\"L" ++n "\""
	out = out substr(rest, 1, RSTART - 1) name[s]
	rest = substr(rest, RSTART + RLENGTH)
    }
    print out rest
}
