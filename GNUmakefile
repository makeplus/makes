M := .
include $M/init.mk

export MAKES_LOCAL_DIR := $(ROOT)/local

include $M/bpan.mk
include $M/perl.mk
include $M/yamlscript.mk
include $M/clean.mk

export YS

TARGETS := $(wildcard *.mk)
TARGETS := $(TARGETS:%.mk=%)
TARGETS := \
  $(filter-out \
    agents \
    clean \
    claude \
    docker \
    docker-or-podman \
    git \
    help \
    init \
    local \
    podman \
    shell \
   ,$(TARGETS))
SHELL-TARGETS := $(TARGETS:%=%-shell)

TEST-MAKEFILES := $(wildcard test/*/Makefile)
TEST-DIRS := $(TEST-MAKEFILES:%/Makefile=%)
TEST-NAMES := $(TEST-DIRS:test/%=%)
CLEAN-TARGETS := $(TEST-NAMES:%=clean-%)

MAKES-CLEAN += $(CLEAN-TARGETS)
MAKES-REALCLEAN += ./local/

v ?=
t ?= test/*.t test/*/*.t


test: $(BPAN) $(PERL) $(YS)
	prove -r$(if $(v), -v,) $t

rev:
	git rev-parse HEAD

clean:: local-chmod $(CLEAN-TARGETS)

$(CLEAN-TARGETS):
	@$(MAKE) -s -C test/$(@:clean-%=%) clean

version-check:
	util/check-versions

version-update:
ifdef push
	git pull --rebase --autostash $(remote) main
endif
	$Q $(MAKE) --no-pr -f makefile.mk shell WITH=yamlscript CMD='util/version-update'
ifdef push
	git add .
	git diff --cached --quiet || git commit -m 'Update versions'
	git push $(remote) HEAD:main
endif

version-update-skipped:
	util/check-versions --skipped

remote ?= origin
git-push:
	$(eval HTTPS-URL := $(shell git remote get-url $(remote)))
	$(eval SSH-URL := $(subst https://github.com/,git@github.com:,$(HTTPS-URL)))
	git push $(SSH-URL) $(shell git rev-parse --abbrev-ref HEAD)

shell:
ifndef WITH
	@echo "WITH=... not specified for 'make shell'"
	@exit 1
endif
	$Q $(MAKE) --no-pr -f makefile.mk shell

$(SHELL-TARGETS):
	$Q $(MAKE) --no-pr -f makefile.mk shell WITH='$(if $(WITH),$(WITH) )$(@:%-shell=%)'

ifdef BPAN_TEST_RUNNING
TEST-TARGETS := $(TARGETS:%=%-test)

$(TEST-TARGETS):
	@$(MAKE) --no-pr -f makefile.mk shell WITH='$(@:%-test=%)'
endif
