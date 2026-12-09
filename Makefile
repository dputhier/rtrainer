MAKEFILE=Makefile
VERSION=0.2.8

.PHONY: help

#------------------------------------------------------------------
# Targets
#------------------------------------------------------------------


help:
	@echo ""
	@echo "- Available targets:"
	@echo ""
	@perl -ne 'if(	/^(\w+):/){print "\t",$$1,"\n"}' $(MAKEFILE)
	@echo ""
	@echo ""

clean:
	@rm -f src/*.o src/*.so; rm -f rtrainer.Rcheck/dbfmcl/libs/dbfmcl.so; rm -rf ./dbfmcl.Rcheck; rm -rf ..Rcheck, rm -rf ./..Rcheck/
	@rm -rf /tmp/dbfmcl; rm -rf *dbf_out.txt; rm -rf *mcl_out.txt  rm -rf ./rtrainer.Rcheck
	@rm -f tests/testthat/Rplot*; rm -rf tests/testthat/_snaps
	@rm -f *~
	@rm -rf `ls -d inst/tutorials/*/*_files`
	@rm -f inst/tutorials/*/*html

check: clean
	@rm -rf /tmp/rtrainer; mkdir -p /tmp/rtrainer; cp -r ./* /tmp/rtrainer; cd /tmp/rtrainer; \
	rm -f src/*.o src/*.so; rm -f rtrainer.Rcheck/dbfmcl/libs/dbfmcl.so; \
	cd ..; R CMD build rtrainer; R CMD check rtrainer_$(VERSION).tar.gz

run_example:
	@echo "devtools::run_examples(pkg = '.')" | R --slave

test_tutorials: install
	@if [ "$(QUIET)" = "1" ]; then \
		Rscript tests/test_all_tutorials_quiet.R; \
	else \
		Rscript tests/test_all_tutorials.R; \
	fi

test_tutorial: install
	@if [ -z "$(TUTORIAL)" ]; then \
		echo "Error: Please specify TUTORIAL variable"; \
		echo "Usage: make test_tutorial TUTORIAL=<name_or_number>"; \
		echo "Example: make test_tutorial TUTORIAL=02_vectors"; \
		echo "Example: make test_tutorial TUTORIAL=2"; \
		exit 1; \
	fi
	@Rscript tests/test_single_tutorial.R $(TUTORIAL)

list_tutorials:
	@Rscript tests/list_tutorials.R

checkfast: clean
	@rm -rf /tmp/rtrainer; mkdir -p /tmp/rtrainer; cp -r ./* /tmp/rtrainer; cd /tmp/rtrainer; \
	rm -f src/*.o src/*.so; rm -f rtrainer.Rcheck/dbfmcl/libs/dbfmcl.so; \
	R CMD check --no-install .

doc:
	@echo ">>> Creating a package documentation"
	@echo "library(roxygen2); roxygen2::roxygenise()" | R --slave

install:
	@echo ">>> Installing..."
	@rm -f src/*.o src/*.so
	@echo "if(!require('devtools')){install.packages('devtools')}; devtools::install(reload = FALSE)" | R --slave

build_docker:
	cd inst/docker; docker build -t puthier/rtrainer:$(VERSION) .

all: doc install check test
