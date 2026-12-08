# The v1 track of ys (1.x releases). A shim over yamlscript.mk for
# in-1: `in-1 ys-1` installs ys-<version>, ys-1 and ys. Makefiles
# include yamlscript.mk directly.
#
# A prerelease binary (1.0.0-alpha.N) runs only when
# YS_USE_UNSTABLE_VERSION names its exact version. This module does not
# set it; the user opts in.
YS-1-VERSION ?= 1.0.0-alpha.1
# https://github.com/yaml/yamlscript

ifndef YS-1-LOADED
YS-1-LOADED := true
$(if $(MAKES),,$(error Please 'include init.mk' first))

$(if $(filter 1.%,$(YS-1-VERSION)),,\
  $(error ys-1.mk installs 1.x versions, not '$(YS-1-VERSION)'))

YAMLSCRIPT-VERSION := $(YS-1-VERSION)
include $(MAKES)/yamlscript.mk

YS-1 := $(YS)

endif
