# icon-in-icon

The front end of a compiler for the
[Icon programming language](https://www2.cs.arizona.edu/icon/), written
in Icon, and an interpreter for a subset of Icon, also written in Icon.

It does what a compiler does before it generates code for some machine:
it preprocesses, scans and parses a program, analyzes it, and writes it
in one of the forms below.  It knows nothing of any particular back end.
A back end reads the tree or the IR as JSON, or is linked with it as one
more phase.

## What it writes

The syntax tree:

- **AST**, as JSON: plain (`iconf -a`), or decorated with the results of
  the static analysis (`iconf -A`).  See [doc/ast.md](doc/ast.md)
  and its [JSON Schema](tran/icon-ast.schema.json).

Intermediate forms:

- **IR**, the intermediate representation, as JSON: optimized
  (`iconf -i`) or not (`iconf -i -P`).  See [doc/ir.md](doc/ir.md)
  and its [JSON Schema](tran/icon-ir.schema.json).
- **Ucode**, the same as `icont -c` writes, for Icon's own linker
  (`iconf -b`).  See [doc/icont.md](doc/icont.md).

Others, for people to read and not for generating code:

- **Symbolic IR**, a listing of the IR as text (phase `symbolic_File`).
- **Dot**, the IR as graphs for Graphviz (phase `dot_File`).
- **Phase dump**, whatever passes between two phases, such as tokens or
  tree nodes (phase `echo`).
- **Preprocessed source**, which is still Icon (`iconf -E`).

Those given as a phase have no `iconf` option; see [Use](#use) for how to
run them with `itran`.

## Building

It needs Version 9 of Icon (`icont` and `iconx` in the search path) and
a POSIX shell.  It is tested with Icon 9.5.25a on macOS.

```sh
make            # builds bin/itran and interp/iconi
make test       # runs all the tests (one of them needs python3)
```

## Use

```sh
bin/iconf -E f.icn      # preprocess, to standard output
bin/iconf -a f.icn      # syntax tree, to f.json
bin/iconf -A f.icn      # syntax tree decorated by the static analysis
bin/iconf -b f.icn      # ucode, to f.u1 and f.u2: the same as icont -c
bin/iconf -i f.icn      # optimized IR, to f.json
bin/iconf -h            # the other options
```

`iconf` runs `bin/itran`, whose arguments are a pipeline of phases:

```
preproc : yylex : parse : ast_sem : u_gen_File                    ucode
preproc : yylex : parse : ast_sem : ast2ir : optim -O : ir_json   IR
```

`iconf` sets the sizes of Icon's stacks and heaps for it.  If you run
`itran` yourself you must do so: with Icon's default stack for
co-expressions it can loop for ever.  For example, to list the optimized
IR as text:

```sh
export BLKSIZE=6000000 STRSIZE=1000000 COEXPSIZE=1000000
bin/itran preproc f.icn : yylex : parse : ast_sem : ast2ir : optim -O : symbolic_File
```

And `interp/iconi prog.icn arg ...` interprets a program.  The front end
takes the whole language, but **the interpreter runs only a subset of
it**: most of Icon, but not linking, refresh of co-expressions or
graphics, among [other things](interp/README.md#what-it-does-not-do).

## Contents

| Directory | What it holds |
|-----------|---------------|
| [tran](tran/README.md) | the front end: a table of its files and phases |
| `bin` | `iconf`, and `itran` when it is built |
| [interp](interp/README.md) | the interpreter for a subset of Icon, which a program can also link to evaluate Icon text as it runs |
| [test](test/README.md) | tests of the translator; those of the interpreter are in `interp/test` |
| [tools](tools/README.md) | checks of the translator against the Icon program library |
| `doc` | [ast.md](doc/ast.md), the syntax tree; [ir.md](doc/ir.md), the IR; [icont.md](doc/icont.md), agreement with `icont`; [eval.md](doc/eval.md), evaluating Icon text at run time |

## Origin

This was the front end of Jcon, the Java implementation of Icon by Gregg
Townsend and Todd Proebsting, as it stood in December 2026 (commit
`ef8cd16` of its repository).  It is now separate from Jcon and shares
nothing with it but this history, and the licence: see
[COPYRIGHT](COPYRIGHT).
