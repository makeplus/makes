#!/usr/bin/env perl
use strict;
use warnings;
use Test::More;
use File::Temp qw(tempdir);
use Cwd qw(getcwd abs_path);

my $root = getcwd();
my $tmp = tempdir(CLEANUP => 1);
sub write_file {
    my ($file, $text) = @_;
    open my $fh, '>', $file or die "$file: $!";
    print {$fh} $text;
    close $fh or die $!;
}
write_file("$tmp/module.mk", <<"MAKE");
include $root/init.mk
include $root/k0s.mk
include $root/k0s.mk
inspect:
	\@echo '\$(K0S-DOWN) \$(K0S) \$(SHELL-DEPS)'
MAKE
for my $pair (['int64', 'amd64'], ['arm64', 'arm64']) {
    my ($arch, $asset) = @$pair;
    my $out = `make -s -f '$tmp/module.mk' OS-NAME=linux ARCH-NAME=$arch K0S-VERSION=1.2.3+k0s.10 inspect 2>&1`;
    is($?, 0, "$arch includes successfully twice");
    like($out, qr{download/v1\.2\.3\+k0s\.10/k0s-v1\.2\.3\+k0s\.10-$asset},
        "$arch versioned download");
    like($out, qr{k0s-1\.2\.3\+k0s\.10/bin/k0s}, 'versioned binary');
}
for my $platform ('macos arm64', 'linux unknown') {
    my ($os, $arch) = split / /, $platform;
    my $out = `make -s -f '$tmp/module.mk' OS-NAME=$os ARCH-NAME=$arch inspect 2>&1`;
    isnt($?, 0, "$platform rejected");
    like($out, qr/supports Linux int64 and arm64/, 'clear error');
}

my $ys = abs_path($ENV{YS} or die 'Run through make test');
open my $fh, '<', 'util/check-versions' or die $!;
my $code = do { local $/; <$fh> };
# Isolate the real selection functions without querying unrelated projects.
$code =~ s/defn main\(mode=nil\):.*?\nmissing =::/defn main():\n  say: ipc\/sh-out('bash' '-c' cmd('k0s.mk' '1.2.3+k0s.9' 'https:\/\/github.com\/k0sproject\/k0s'))\n\nmissing =::/s;
write_file("$tmp/check", $code);
mkdir "$tmp/bin" or die $!;
write_file("$tmp/bin/git", <<'GIT');
#!/usr/bin/env perl
print "abc\trefs/tags/$_\n" for qw(
 v1.2.3+k0s.9 v1.2.3+k0s.10 v1.2.4+k0s.0
 v1.2.5-rc.1+k0s.0 v1.2.6+k0s.0-rc.1 v9.0.0
);
GIT
chmod 0755, "$tmp/bin/git";
local $ENV{PATH} = "$tmp/bin:$ENV{PATH}";
my $out = `'$ys' '$tmp/check' 2>&1`;
is($?, 0, 'checker runs') or diag $out;
is($out, "1.2.3+k0s.9\n1.2.3+k0s.10\n1.2.4+k0s.0\n",
    'numeric ordering and prerelease exclusion preserve suffix');
open $fh, '<', 'util/version-update' or die $!;
$code = do { local $/; <$fh> };
$code =~ s/defn main\(\):.*?\ndefn parse-updates/defn main():\n  apply-update: +['k0s.mk' '1.2.3+k0s.9' '1.2.3+k0s.10']\n\ndefn parse-updates/s;
write_file("$tmp/update", $code);
write_file("$tmp/k0s.mk", "K0S-VERSION ?= 1.2.3+k0s.9\n");
chdir $tmp or die $!;
$out = `'$ys' '$tmp/update' 2>&1`;
is($?, 0, 'updater runs') or diag $out;
open $fh, '<', 'k0s.mk' or die $!;
is(<$fh>, "K0S-VERSION ?= 1.2.3+k0s.10\n", 'writes full version');
chdir $root or die $!;
SKIP: {
    skip 'Use slow=1 for installation test', 2 unless $ENV{slow};
    my $out = `make -s k0s-shell CMD='k0s version' 2>&1`;
    is($?, 0, 'installs and runs');
    like($out, qr/v\d+\.\d+\.\d+\+k0s\.\d+/, 'reports version');
}
done_testing;
