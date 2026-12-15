# An interpreter for a subset of Icon, written in Icon

> **Status:** this interpreter is a proof of concept, for a subset of
> Icon: most of the language, but not all of it.  It shows that the
> decorated syntax tree is enough to run Icon directly, and it works on
> the programs it is tested with, but it is not being developed further;
> see [What it does not do](#what-it-does-not-do) below.

This directory holds an interpreter for a subset of Icon that is itself an
Icon program.  It walks the syntax tree that the translator's front end
(`../tran`: lexer, parser, `ast_sem`) builds and decorates.  It is built
with `icont` and run by Icon.

It has two uses.

A program can link it to evaluate Icon source text while it runs:

```icon
link ieval

procedure main()
   every write(icon("(1 to 3) || !\"ab\""))
end
```

The manual page [doc/eval.md](../doc/eval.md) describes
that: compiling a string to a tree, environments and their variables,
defining procedures in the text, and letting the text use chosen globals
of the program.  The header of `ieval.icn` lists the procedures.

And it runs whole programs that keep to the subset, which checks the
front end's decorated tree by a second route: `irgen` generates code from the tree by way of the
intermediate representation, and this interprets the tree directly.

```sh
iconi prog.icn arg ...
```

## Files

| File | What it is |
|------|------------|
| `ieval.icn` | the interpreter and the procedures a program calls; its header says how it works and what it does not do |
| `iconi.icn` | runs a program of one source file |
| `iconi.sh` | becomes `iconi`: sets Icon's stack sizes and runs `iconi.icx` |
| `samples/` | `calc`, `select`, `tabulate`, `rules`: small programs that use `ieval`; each begins with a description |
| `test/` | tests; `make test` runs them |

## Building

Build `../tran` first (the top-level make does both).

```sh
make            # iconi, and ieval.u1/.u2 with the front end's files beside them
make samples    # the sample programs
make test       # the tests
```

To build a program of your own that says `link ieval`:

```sh
IPATH=/path/to/this/directory icont myprog.icn
```

Icon takes its stack sizes from the environment, and the defaults are
too small for the interpreter.  `COEXPSIZE` must be at least 100000 or
nothing will compile (the message says so); raise `MSTKSIZE` too for
anything but small expressions:

```sh
COEXPSIZE=200000 MSTKSIZE=1000000 ./myprog
```

## Tests

`test/runtest` runs

- programs written to exercise the interpreter: `control.icn` (break,
  next, return, fail and suspend in every position, variables,
  dereferencing), `tables.icn` (`?t` and `!t`), `coexp.icn`,
  `initial.icn`.  Their expected output is what the same programs write
  when translated by `icont`.
- `refresh.icn`: that `^c` is a run-time error.  Its expected output is
  written by hand, as Icon itself does the refresh
- `api.icn`, which uses the library procedures, and the four samples
- 60 programs of the main test suite (`../test`) that need nothing the
  interpreter lacks, against that suite's expected output

## What it does not do

These are the parts of Icon outside the subset, and the other ways in
which it differs from `icont`:

- **Linking.**  `link` declarations are ignored, so a program must be a
  single source file.
- **Refresh.**  `^c` is run-time error 121, "function not supported".
- **Graphics keywords.**  Using one stops the program with a message.
- **Records and procedures of the program** are not the host's, so
  `type`, `image`, `copy`, `sort`, `proc` and `args` do not treat them
  properly.
- **String invocation** finds only built-in functions and operators.
- **Places of errors.**  A run-time error is reported at a place in
  `ieval.icn`, not in the program, and `&trace` traces the interpreter.
- **Speed.**  It is tens of times slower than `icont`.

These are accepted limits, not work in hand.  The header of `ieval.icn`
and the [manual page](../doc/eval.md#limitations) say more.
