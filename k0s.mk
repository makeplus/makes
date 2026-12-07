K0S-VERSION ?= 1.37.3+k0s.0
# https://github.com/k0sproject/k0s

ifndef K0S-LOADED
K0S-LOADED := true
$(if $(MAKES),,$(error Please 'include init.mk' first))
$(eval $(call include-local))

K0S-ARCH-linux-int64 := amd64
K0S-ARCH-linux-arm64 := arm64
K0S-ARCH := $(K0S-ARCH-$(OS-ARCH))
ifeq ($(K0S-ARCH),)
$(error 'k0s' supports Linux int64 and arm64 in Makes)
endif

K0S-NAME := k0s-v$(K0S-VERSION)-$(K0S-ARCH)
K0S-DOWN := https://github.com/k0sproject/k0s/releases/download
K0S-DOWN := $(K0S-DOWN)/v$(K0S-VERSION)/$(K0S-NAME)
K0S-LOCAL := $(LOCAL-ROOT)/k0s-$(K0S-VERSION)
K0S := $(K0S-LOCAL)/bin/k0s

SHELL-DEPS += $(K0S)

override PATH := $(K0S-LOCAL)/bin:$(PATH)
export PATH

$(K0S): $(LOCAL-CACHE)/$(K0S-NAME)
	mkdir -p $(@D)
	cp $< $@
	chmod +x $@
	touch $@
	@echo

$(LOCAL-CACHE)/$(K0S-NAME):
	@echo "* Installing 'k0s' locally"
	curl+ $(K0S-DOWN) > $@

endif
