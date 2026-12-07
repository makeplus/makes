LEIN-VERSION ?= 2.13.0
# https://codeberg.org/leiningen/leiningen/tags

ifndef LEIN-LOADED
LEIN-LOADED := true
$(if $(MAKES),,$(error Please 'include init.mk' first))
$(eval $(call include-local))
include $(MAKES)/clojure.mk
include $(MAKES)/maven.mk

LEIN-CMDS := \
  help \
  classpath \
  repl \
  version \

export LEIN_HOME := $(LOCAL-HOME)
export LEIN_JVM_OPTS := \
  -XX:+TieredCompilation \
  -XX:TieredStopAtLevel=1 \
  $(MAVEN-OPTS)

LEIN-SRC := https://codeberg.org/leiningen/leiningen/raw/tag/$(LEIN-VERSION)
# The GitHub mirror of the same tag has the completion files, but its lein
# script is a development snapshot. The fallback below sets the release
# version and the checksum of its jar, which makes it the released script.
LEIN-SRC-ALT := https://raw.githubusercontent.com/technomancy/leiningen
LEIN-SRC-ALT := $(LEIN-SRC-ALT)/$(LEIN-VERSION)
LEIN-DOWN := $(LEIN-SRC)/bin/lein
LEIN-DOWN-ALT := $(LEIN-SRC-ALT)/bin/lein
LEIN-JAR-SHA256 := \
  5f5231f06c3c7924e3241e3dfa52885577fb44ddf8a9ea373d2c5e2f27217565

LEIN-LOCAL := $(LOCAL-ROOT)/lein-$(LEIN-VERSION)
LEIN := $(LEIN-LOCAL)/bin/lein
LEIN-COMP-BASH := $(LOCAL-SHARE)/bash-completion/completions/lein
LEIN-COMP-ZSH := $(LOCAL-SHARE)/zsh/site-functions/_lein
LEIN-COMP := $(LEIN-COMP-BASH) $(LEIN-COMP-ZSH)
LEIN-COMP-DOWN := $(LEIN-SRC)
LEIN-COMP-DOWN-ALT := $(LEIN-SRC-ALT)

SHELL-DEPS += $(LEIN) $(LEIN-COMP)

override PATH := $(LEIN-LOCAL)/bin:$(PATH)
export PATH


$(LEIN):: $(CLOJURE) $(MAVEN)
	@$(ECHO) "* Installing 'lein' locally"
	$Q mkdir -p $(LEIN-LOCAL)/bin
	$Q curl+ $(LEIN-DOWN) > $@ || { \
	  curl+ $(LEIN-DOWN-ALT) > $@ && \
	  perl -pi -e "s/^(export LEIN_VERSION=).*/\$$1\"$(LEIN-VERSION)\"/; \
	    s/^(export LEIN_CHECKSUM=).*/\$$1'$(LEIN-JAR-SHA256)'/" $@; }
	$Q chmod +x $@
	@$(ECHO)

$(LEIN-COMP-BASH):
	$Q mkdir -p $(@D)
	$Q curl+ $(LEIN-COMP-DOWN)/bash_completion.bash > $@ || \
	  curl+ $(LEIN-COMP-DOWN-ALT)/bash_completion.bash > $@

$(LEIN-COMP-ZSH):
	$Q mkdir -p $(@D)
	$Q curl+ $(LEIN-COMP-DOWN)/zsh_completion.zsh > $@ || \
	  curl+ $(LEIN-COMP-DOWN-ALT)/zsh_completion.zsh > $@

endif
