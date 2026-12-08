# The v0 track of ys (0.x releases). A shim over yamlscript.mk for
# in-1: `in-1 ys-0` installs ys-<version>, ys-0 and ys. Makefiles
# include yamlscript.mk directly.
YS-0-VERSION ?= 0.3.9
# https://github.com/yaml/yamlscript

ifndef YS-0-LOADED
YS-0-LOADED := true
$(if $(MAKES),,$(error Please 'include init.mk' first))

$(if $(filter 0.%,$(YS-0-VERSION)),,\
  $(error ys-0.mk installs 0.x versions, not '$(YS-0-VERSION)'))

YAMLSCRIPT-VERSION := $(YS-0-VERSION)
include $(MAKES)/yamlscript.mk

YS-0 := $(YS)

endif
