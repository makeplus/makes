K0SCTL-VERSION ?= 0.35.0
# https://github.com/k0sproject/k0sctl

ifndef K0SCTL-LOADED
K0SCTL-LOADED := true
$(if $(MAKES),,$(error Please 'include init.mk' first))
$(eval $(call include-local))

K0SCTL-OA-linux-int64 := linux-amd64
K0SCTL-OA-linux-arm64 := linux-arm64
K0SCTL-OA-macos-int64 := darwin-amd64
K0SCTL-OA-macos-arm64 := darwin-arm64
K0SCTL-OA := $(K0SCTL-OA-$(OS-ARCH))
ifeq ($(K0SCTL-OA),)
$(error 'k0sctl' supports Linux and macOS int64 and arm64 in Makes)
endif

K0SCTL-NAME := k0sctl-$(K0SCTL-OA)
K0SCTL-CACHE := k0sctl-$(K0SCTL-VERSION)-$(K0SCTL-OA)
K0SCTL-DOWN := https://github.com/k0sproject/k0sctl/releases/download
K0SCTL-DOWN := $(K0SCTL-DOWN)/v$(K0SCTL-VERSION)/$(K0SCTL-NAME)
K0SCTL-LOCAL := $(LOCAL-ROOT)/k0sctl-$(K0SCTL-VERSION)
K0SCTL := $(K0SCTL-LOCAL)/bin/k0sctl

SHELL-DEPS += $(K0SCTL)

override PATH := $(K0SCTL-LOCAL)/bin:$(PATH)
export PATH

$(K0SCTL): $(LOCAL-CACHE)/$(K0SCTL-CACHE)
	mkdir -p $(@D)
	cp $< $@
	chmod +x $@
	touch $@
	@echo

$(LOCAL-CACHE)/$(K0SCTL-CACHE):
	@echo "* Installing 'k0sctl' locally"
	curl+ $(K0SCTL-DOWN) > $@

endif
