# test: tests of the translator

`make`, or `./runtest`, runs all the tests; `./runtest name...` runs some.
They need `icont` and Icon, and one of them `python3`.

- A test that is only an Icon program, `name.icn`, is translated to ucode
  by `iconf -b`, linked by `icont` and run by Icon, and its output
  compared with `name.std`.
- A test with a script, `name.sh`, checks one phase or form:

| Test | What it checks |
|------|----------------|
| `tpp` | the preprocessor, and its messages |
| `astjson`, `astsem` | the syntax tree as JSON, plain and decorated |
| `bounded` | which operands can be resumed, in the tree and in the IR |
| `astread` | that a tree read back gives the same IR, and a working program |
| `astschema` | the tree's JSON Schema |
| `semerr` | the errors found by the static analysis |
| `icont` | that the programs of `icont/` give the ucode `icont` gives |
| `irjson` | the IR as JSON: its schema, reading it back, what is refused |
| `ircheck` | that the IR of every test program obeys the rules of `ir.icn` |
| `dotdump` | the IR drawn as graphs |
| `breakres` | `break` as an operand |

The IR is not executed by any test here; that is for a back end to do.

`addtest` adds a test, with what `icont` makes of it as the expected
output.  A comment `#SRC:` in a program says where it came from.
