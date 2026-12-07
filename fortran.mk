FPM-VERSION ?= 0.14.0
# The GCC version in the names of the pre-built fpm binaries
FPM-GCC ?= 14
# https://github.com/fortran-lang/fpm

ifndef FORTRAN-LOADED
FORTRAN-LOADED := true
$(if $(MAKES),,$(error Please 'include init.mk' first))
$(eval $(call include-local))
ifndef GCC-LOADED
include $(MAKES)/gcc.mk
endif


# FPM installation
ifeq ($(OS-NAME),windows)
FPM := $(LOCAL-BIN)/fpm.exe
FPM-EXT := .exe
else
FPM := $(LOCAL-BIN)/fpm
FPM-EXT :=
endif
FPM-DOWN := https://github.com/fortran-lang/fpm/releases/download/v$(FPM-VERSION)

# Platforms with pre-built binaries
FPM-OA-linux-int64 := linux-x86_64
FPM-OA-macos-int64 := macos-x86_64
FPM-OA-windows-int64 := windows-x86_64

SHELL-DEPS += $(FPM)

ifdef FPM-OA-$(OS-ARCH)
# Use pre-built binary
FPM-NAME := fpm-$(FPM-VERSION)-$(FPM-OA-$(OS-ARCH))-gcc-$(FPM-GCC)$(FPM-EXT)

$(FPM): $(LOCAL-CACHE)/$(FPM-NAME)
	cp $< $@
	chmod +x $@
	touch $@
	@echo

$(LOCAL-CACHE)/$(FPM-NAME):
	@echo "* Installing 'fpm' locally"
	curl+ $(FPM-DOWN)/$(FPM-NAME) > $@

else
# Build from source
FPM-SRC := fpm-$(FPM-VERSION).F90

$(FPM): $(GFORTRAN) $(LOCAL-CACHE)/$(FPM-SRC)
	@echo "* Building 'fpm' from source"
	gfortran -o $@ $(LOCAL-CACHE)/$(FPM-SRC)
	touch $@
	@echo

$(LOCAL-CACHE)/$(FPM-SRC):
	curl+ $(FPM-DOWN)/$(FPM-SRC) > $@

endif

endif
