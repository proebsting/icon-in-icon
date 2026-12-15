#  tran/Makefile -- for building the translator
#
#  To build it, and put it in ../bin:	make

ICONT = icont -u -s

.SUFFIXES: .icn .u2
.icn.u2:	; $(ICONT) -c $<

LEXSRC = \
	do_ops.icn \
	preprocessor.icn \
	lexer.icn

PARSESRC = \
	ast.icn \
	ast_json.icn \
	ast_sem.icn \
	json_ast.icn \
	parse.icn

IRSRC = \
	ir.icn \
	ir_json.icn \
	json_ir.icn \
	irgen.icn \
	optimize.icn

OUTSRC = \
	gen_ucode.icn \
	gen_symbolic.icn \
	gen_dot.icn

TRANSRC = \
	dump.icn \
	$(LEXSRC)  \
	$(PARSESRC) \
	$(IRSRC) \
	$(OUTSRC) \
	itran_main.icn

TRANOBJ = $(TRANSRC:.icn=.u2)


all:	../bin/itran

../bin/itran:	$(TRANOBJ)
	$(ICONT) -o itran $(TRANOBJ)
	mv itran ../bin/itran


# do_ops.icn is generated

do_ops.icn: oplexgen
	./oplexgen > do_ops.icn

oplexgen: oplexgen.icn
	$(ICONT) -o oplexgen oplexgen.icn


clean:
	rm -f *.u[12] do_ops.icn oplexgen itran ../bin/itran
