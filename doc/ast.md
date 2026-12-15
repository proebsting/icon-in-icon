# The syntax tree

```sh
iconf -a f.icn      # writes the syntax tree of f.icn to f.json
iconf -A f.icn      # writes it decorated by ast_sem
iconf -b f.json     # writes the ucode, from either file
iconf -i f.json     # writes the IR, from either file (and over it)
```

The phases are `ast_json`, `json_ast` and `ast_sem`.
`tran/ast_json.icn` describes the JSON form and
`tran/icon-ast.schema.json` is its schema; the member names are the
field names of the records in `tran/ast.icn`.

`ast_sem` fills in the "semantics" of every expression.  Its header
(`tran/ast_sem.icn`) is the reference; this is what is recorded.

For every expression:

| Member | What it says |
|--------|--------------|
| `used_as` | whether the context may want a variable |
| `boundedness` | whether the context can resume it |
| `needs` | `"nothing"`, `"success"` or `"value"`: what the context uses of its outcome |
| `results` | `"none"`, `"one"`, `"at_most_one"` or `"any_number"` |
| `yields` | whether a result can be a variable |
| `reachable` | whether it can ever be evaluated |
| `escapes` | the ways control can leave it otherwise: break, fail, next, return, suspend |

And for particular kinds of node:

| Node | What is recorded |
|------|------------------|
| an identifier | its scope, the kind of global it is, and its declaration |
| a loop, `break`, `next`, `return` and a scanning expression | the loop a break or next is aimed at, the breaks that exit each loop, and the scanning expressions that are left |
| a `create`, and `p{...}` | the local names the co-expression copies |
| a procedure | the globals and undeclared names it uses, the names used as variables, and the names that appear in a create |

The rules are conservative and know nothing of a run-time system: a
call may produce any number of results, and a keyword that is not of
the Icon language is assumed to be able to do anything.  Which keywords
are valid is left to the code generator.


