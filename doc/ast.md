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

## Empty expressions and absent clauses

The grammar lets an expression be left out in many places: `f(x,)`,
`[,]`, `x[]`, `{e;}`, `return`, `break`, `suspend`, and between the
semicolons of `;;`.  Each such place has an `Empty` node (`a_Empty` in
`tran/ast.icn`), which produces the null value.  Its `coord` is where the
expression would have begun: the token that follows.  Since it is an
expression, it has semantics like any other.

A member that is `null` is a clause that is absent: a missing `else`,
`do`, `initial`, `by` or `default`.  The two are not the same.  If
`if e then x` has no `else` and `e` fails, the `if` fails; an `else`
whose expression is empty produces the null value.

The procedure body follows the book's grammar, in which semicolons
separate expressions.  A semicolon before `end`, which the line break
there usually gives, leaves an `Empty` as the last expression; and `end`
may follow the last expression directly, as in
`procedure f(); write(3) end`, which `icont` refuses.

`()` and `{}` are not omitted expressions: each is an expression whose
value is null (a `Mutual` with no expressions, and a `Compound` holding
one `Empty`).  So `[()]` is a list of one element and `f(())` passes one
argument.  `icont` differs here: see `doc/icont.md`.

## Semantics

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

`boundedness` combines the context with `results`.  In the statement
`x := f() + 1` nothing can resume `f()`, since neither the operations nor
the `1` can fail, and it is `"bounded"`; in `x := f() + g()` the failure
of `g()` resumes `f()`, which is `"unbounded"`.  Neither member counts
run-time errors.  If a back end supports `&error`, which turns an error
into failure, it must allow for an error in `f() + 1` resuming `f()`.

The rules are conservative and know nothing of a run-time system: a
call may produce any number of results, and a keyword that is not of
the Icon language is assumed to be able to do anything.  Which keywords
are valid is left to the code generator.

## Versions of the JSON form

A reader must refuse a version it does not know (`tran/ast.icn` gives the
rule for raising the version and the revision).

| Version | Change |
|---------|--------|
| 1 | The first. |
| 2 | An expression that is left out is an `Empty` node, where version 1 had `null`; `null` now means only an absent clause.  The members that change are the elements of `nexprList` and `exprList` (in `ProcBody`, `Compound`, `Mutual`, `ListConstructor`, `Arglist` and `CoexpList`), `Binop.right` (for `x[]`), and the `expr` of `Return`, `Suspend` and `Break`.  A procedure body that ends with a semicolon, as one does when `end` is on a line of its own, now has an `Empty` as its last expression.  Node numbers change accordingly. |
