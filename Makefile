#  Makefile for the Icon front end written in Icon
#
#	make		build the translator (bin/itran) and the interpreter
#	make test	build, then run all the tests
#	make clean	remove what was built

all:
	cd tran; $(MAKE)
	cd interp; $(MAKE)

test:	all
	cd test; $(MAKE)
	cd interp; $(MAKE) test

clean:
	cd tran; $(MAKE) clean
	cd interp; $(MAKE) clean
	cd test; $(MAKE) clean

.PHONY:	all test clean
