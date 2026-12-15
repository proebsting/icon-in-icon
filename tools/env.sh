#  env.sh -- settings shared by the scripts in this directory (sourced)
#
#  ICONLIB	the root of an Icon source distribution, which has the
#		directories ipl and tests (required)
#  WORK		a directory for the results (required)

: ${ICONLIB:?set ICONLIB to the root of an Icon source distribution}
: ${WORK:?set WORK to a directory for the results}
ROOT=$(cd "$(dirname "$0")/.." && pwd)
ITRAN=$ROOT/bin/itran

# storage regions for itran, as in bin/iconf, and room for deep trees
export BLKSIZE=6000000 STRSIZE=1000000 COEXPSIZE=1000000 MSTKSIZE=20000000
# where $include finds the library's files
export LPATH="$ICONLIB/ipl/incl $ICONLIB/ipl/gincl"

# name FILE -- a name for the results of FILE: directory-basename
name() {
    echo "$(basename "$(dirname "$1")")-$(basename "$1" .icn)"
}

# limited SECONDS COMMAND... -- run a command, but not for longer
limited() {
    perl -e 'alarm(shift); exec(@ARGV)' "$@"
}
