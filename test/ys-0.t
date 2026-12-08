#!/usr/bin/env bash

# shellcheck disable=SC1091
source test/init

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

cat > "$work/Makefile" <<MAKE
M := $ROOT
MAKES_LOCAL_DIR := $work/local
include \$(M)/init.mk
include \$(M)/ys-0.mk
include \$(M)/ys-0.mk

inspect:
	@printf '%s\n' \\
	  'ys=\$(YS)' \\
	  'track=\$(YS-0)' \\
	  'version=\$(YAMLSCRIPT-VERSION)' \\
	  'download=\$(YAMLSCRIPT-DOWN)' \\
	  'count=\$(words \$(filter \$(YS),\$(SHELL-DEPS)))'
MAKE

ver=$(perl -ne 'print $1 if /^YS-0-VERSION \?= (\S+)/' "$ROOT/ys-0.mk")
alt=0.3.6
down=https://github.com/yaml/yamlscript/releases/download

out=$(make --no-print-directory -f "$work/Makefile" \
  OS-NAME=linux ARCH-NAME=int64 inspect)
has "$out" "ys=$work/local/bin/ys-$ver" \
  'The default version installs into the local bin'
has "$out" "track=$work/local/bin/ys-$ver" \
  'YS-0 names the same executable as YS'
has "$out" "version=$ver" \
  'The track version becomes the yamlscript.mk version'
has "$out" "download=$down/$ver/ys-$ver-linux-x64.tar.xz" \
  'Linux downloads the tar.xz release asset'
has "$out" 'count=1' 'Repeated includes add ys only once'

out=$(make --no-print-directory -f "$work/Makefile" \
  OS-NAME=macos ARCH-NAME=arm64 inspect)
has "$out" "download=$down/$ver/ys-$ver-macos-arm64.tar.xz" \
  'macOS arm64 downloads its tar.xz release asset'

out=$(make --no-print-directory -f "$work/Makefile" \
  OS-NAME=windows ARCH-NAME=int64 inspect)
has "$out" "ys=$work/local/bin/ys-$ver.exe" \
  'Windows installs an exe'
has "$out" "download=$down/$ver/ys-$ver-windows-x64.zip" \
  'Windows downloads the zip release asset'

out=$(make --no-print-directory -f "$work/Makefile" \
  OS-NAME=linux ARCH-NAME=int64 YS-0-VERSION=$alt inspect)
has "$out" "ys=$work/local/bin/ys-$alt" \
  'A version override selects another executable'
has "$out" "download=$down/$alt/ys-$alt-linux-x64.tar.xz" \
  'A version override selects another release asset'

if out=$(make --no-print-directory -f "$work/Makefile" \
  OS-NAME=linux ARCH-NAME=int64 YS-0-VERSION=1.0.0-alpha.1 inspect 2>&1); then
  fail 'A version of another major is rejected'
else
  has "$out" "ys-0.mk installs 0.x versions, not '1.0.0-alpha.1'" \
    'A version of another major is rejected'
fi

done-testing
