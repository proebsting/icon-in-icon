# The intermediate representation

The translator (`tran/`) turns each procedure into an intermediate
representation, the IR, of labeled chunks of instructions
(`tran/ir.icn`).  The stages are run as a pipeline by `iconf -i`:

```
preproc : yylex : parse : ast_sem : ast2ir : optim -O : ir_json
```

### Sites

Calls, operators and keywords are carried out by the run-time system,
and some of them are generators that can be asked for another result.
The IR gives a name to each invocation that may be resumed, so that it
does not presume how a suspended invocation is represented:

```
ir_Site(id, tmp)
    The name of one invocation that may be resumed.

ir_Call, ir_OpFunction, ir_Key (..., lhs, ..., failLabel, site)
    Put the result in lhs, or go to failLabel.  site is null if the
    invocation cannot be resumed.

ir_ResumeSite(coord, lhs, site, failLabel)
    Put the next result of the invocation named by site in lhs, or go
    to failLabel if there is none.
```

The rules for sites:

- A site appears in exactly one invoking instruction and in at most one
  `ir_ResumeSite`.  It is not a value: it cannot be moved, passed as an
  argument or assigned.

- An `ir_ResumeSite` is reached only after its site's invocation has
  produced a result.  Each execution of the invoking instruction begins
  the site afresh.

- A keyword is resumed with `ir_ResumeSite` unless the Icon language
  says it has no further result: of its keywords only `&allocated`,
  `&collections`, `&features`, `&regions` and `&storage` are
  generators.  A keyword that is not of the language, such as a
  graphics keyword or one that a run-time system adds, is treated as a
  generator; resuming one that is not simply fails.

- An invocation with no site, or with a site that is in no
  `ir_ResumeSite`, is never resumed.  After optimization about half of
  all sites are like that.

- With `-f`, an operation that can raise a run-time error is taken to be
  able to fail, and so to resume its operands.  Without it fewer sites
  are ever resumed, and the IR must not be used for a program that sets
  `&error`.

- An `ir_ResumeSite` has the same failLabel as its invocation, where
  the invocation has one.  (The optimizer removes an invocation's
  failLabel when failing would only go on to the next instruction.)

- The id is unique within the procedure.  The tmp is a temporary that
  is free for the code generator's use while the site may be resumed;
  a code generator may ignore it.

Labels are not marked as an expression's "start" or "resume".  Going
back into an expression for another result is an ordinary transfer to a
label; only the generators of the run-time system have sites.

### Joins, flags and cuts

An alternation, an `if`, a `case`, and a loop that is left by `break`
all have several places that can produce the construct's result, and
resuming the construct must go back to the one that did.  The IR used
to say this with a label held in a temporary and a jump through it.  It
now says it as a call and a return:

```
ir_Join(id, successLabel, tmp)
    The name of a place where several paths deliver a result.

ir_Deliver(coord, join, resumeLabel)
    Go to the join's successLabel; when the join is resumed, go on at
    resumeLabel.

ir_ResumeJoin(coord, join)
    Go to the resumeLabel of the Deliver that last reached the join.
```

Repeated alternation, `|e`, only has to remember whether `e` produced a
result the last time it was started, and uses a flag:

```
ir_Flag(id, tmp)
ir_ClearFlag(coord, flag)
ir_SetFlag(coord, flag)
ir_GotoIf(coord, flag, thenLabel, elseLabel)
```

Where control leaves an expression that will not be resumed, the IR
says which joins and sites are thereby finished:

```
ir_Cut(coord, joinList, siteList)
    None of these will be resumed from here on, unless it is first
    delivered to or invoked again.
```

A Cut is generated where a bounded expression succeeds, at `break` and
`next`, where a case clause is selected, and where a limitation reaches
its limit.  Nothing is generated where an expression fails, since what
is inside it has then failed too.  Nothing need be done at a Cut by a code
generator for which abandoning a generator needs no action; a code
generator that keeps state for a join or a suspended invocation can
release it there.

The rules:

- A join's successLabel is the target of that join's Delivers and of
  nothing else.

- An `ir_ResumeJoin` is reached only after a Deliver to its join, with
  no Cut that names the join in between.  An `ir_GotoIf` is reached
  only after its flag has been cleared or set.

- `ir_Deliver`, `ir_ResumeJoin` and `ir_GotoIf` end their chunks.

- A join or a flag is not a value.  Its id is unique within the
  procedure, and its tmp is free for the code generator's use, as a
  site's is.

It follows that the code from a join's successLabel to its ResumeJoin
or to a Cut that names it is entered only at the successLabel (a
Deliver to another join inside it being a call that comes back at the
Deliver's resumeLabel).  A code generator can therefore treat that code
as a nested function, or keep a stack of resumeLabels, or hold one
label per join in a variable.  As the code is generated now, each join
has one `ir_ResumeJoin` and each flag one `ir_GotoIf`, but that is not
a rule.  `tools/joincheck.py` checks the rules and the single entry.

### The IR as JSON, as text and as a graph

The IR can be written as JSON and read back:

```sh
iconf -i f.icn      # writes the IR of f.icn, optimized, to f.json
iconf -P -i f.icn   # writes it without optimizing it
iconf -fd -i f.icn  # writes it for a back end that supports &error
```

The translator phases are `ir_json` and `json_ir`.  `tran/ir_json.icn`
describes the form, which has a version and a revision as the syntax
tree's does, and `tran/icon-ir.schema.json` is a JSON Schema for it.
A document need not have come from this front end; it has to obey the
rules above.

`tools/` has scripts that check the translator against the Icon program
library; see [tools/README.md](../tools/README.md).

To look at the IR of a file as text or as a graph, replace `ir_json` in
the pipeline:

```sh
# text
itran preproc f.icn : yylex : parse : ast_sem : ast2ir : optim -O : symbolic_File

# a graph for each procedure; needs Graphviz
itran preproc f.icn : yylex : parse : ast_sem : ast2ir : optim -O : dot_File | dot -Tsvg
```

Set `BLKSIZE`, `STRSIZE` and `COEXPSIZE` in the environment as
`bin/iconf` does when running `bin/itran` directly.  In the graph a
dotted arc marked "resumes" joins each `ir_ResumeSite` to its
invocation, an arc marked "deliver" goes from each `ir_Deliver` to its
join's successLabel, and dashed arcs marked "resume" go from an
`ir_ResumeJoin` to the places it may go on at.
