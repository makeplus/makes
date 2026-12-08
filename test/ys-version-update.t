#!/usr/bin/env perl

# The ys-0 and ys-1 modules follow their own release track of
# yaml/yamlscript, while yamlscript.mk follows the newest release.

use strict;
use warnings;
use Test::More;
use File::Temp qw(tempdir);
use File::Copy qw(copy);
use Cwd qw(abs_path getcwd);

my $root = getcwd();
my $tmp = tempdir(CLEANUP => 1);
my $ys = $ENV{YS} or die "Run through make test\n";
$ys = abs_path($ys);

sub write_file {
    my ($path, $text) = @_;
    open my $fh, '>', $path or die "$path: $!";
    print {$fh} $text;
    close $fh or die "$path: $!";
}

sub read_file {
    my ($path) = @_;
    open my $fh, '<', $path or die "$path: $!";
    local $/;
    return <$fh>;
}

copy("$root/util/check-versions", "$tmp/check-versions") or die $!;
copy("$root/util/version-update", "$tmp/version-update") or die $!;
my $code = read_file("$root/util/check-versions");
my ($missing) = $code =~ /missing =::\n(.*?)\n\ndefn/s;
for my $name ($missing =~ /^- (\S+)/mg) {
    write_file("$tmp/$name.mk", "# https://example.test/$name\n");
}
write_file("$tmp/Makefile", "version-check:\n\t\@'$ys' check-versions\n");
mkdir "$tmp/bin" or die $!;

# The Java check always runs; serve it a page with its current version.
write_file("$tmp/bin/curl", <<'CURL');
#!/usr/bin/env perl
use strict;
use warnings;
exit 0 if grep { $_ eq '-fsIL' } @ARGV;
print "<h3>Java SE Development Kit 27.0.1.0.3 downloads</h3>\n";
CURL
write_file("$tmp/bin/git", <<'GIT');
#!/usr/bin/env perl
use strict;
use warnings;
die "unexpected git @ARGV" unless "@ARGV[0,1]" eq 'ls-remote --tags';
print "abc\trefs/tags/$_\n" for split ' ', $ENV{YS_TAGS};
GIT
chmod 0755, "$tmp/bin/curl", "$tmp/bin/git" or die $!;
local $ENV{PATH} = "$tmp/bin:$ENV{PATH}";
chdir $tmp or die $!;

my $url = 'https://github.com/yaml/yamlscript';

sub check_update {
    my ($label, $tags, $old, $expected) = @_;
    write_file('java.mk', "JAVA-VERSION ?= 27.0.1.0.3\n");
    for my $file (sort keys %$old) {
        my $var = uc($file =~ s/\.mk$//r) . '-VERSION';
        write_file($file, "$var ?= $old->{$file}\n# $url\n");
    }
    local $ENV{YS_TAGS} = join ' ', @$tags;
    my $output = `'$ys' version-update 2>&1`;
    is($?, 0, "$label: version-update succeeds") or diag $output;
    for my $file (sort keys %$expected) {
        my ($version) = read_file($file) =~ /-VERSION \?= (\S+)/;
        is($version, $expected->{$file}, "$label: $file");
    }
}

my @tags = qw(0.3.8 0.3.9 1.0.0-alpha.0 1.0.0-alpha.1);
check_update('each module follows its track', \@tags,
    {
        'ys-0.mk' => '0.3.8',
        'ys-1.mk' => '1.0.0-alpha.0',
        'yamlscript.mk' => '0.3.8',
        'libys.mk' => '0.3.8',
    },
    {
        'ys-0.mk' => '0.3.9',
        'ys-1.mk' => '1.0.0-alpha.1',
        'yamlscript.mk' => '0.3.9',
        'libys.mk' => '0.3.9',
    });

check_update('a release beats its own prereleases', [@tags, '1.0.0'],
    {'ys-1.mk' => '1.0.0-alpha.1', 'yamlscript.mk' => '0.3.9'},
    {'ys-1.mk' => '1.0.0', 'yamlscript.mk' => '1.0.0'});

check_update('a released track skips prereleases',
    [@tags, '1.0.0', '1.0.1-alpha.0'],
    {'ys-0.mk' => '0.3.9', 'ys-1.mk' => '1.0.0'},
    {'ys-0.mk' => '0.3.9', 'ys-1.mk' => '1.0.0'});

check_update('all current', \@tags,
    {'ys-0.mk' => '0.3.9', 'ys-1.mk' => '1.0.0-alpha.1'},
    {'ys-0.mk' => '0.3.9', 'ys-1.mk' => '1.0.0-alpha.1'});

my $skipped = `'$ys' check-versions --skipped 2>&1`;
is($?, 0, 'skipped report succeeds');
unlike($skipped, qr/^ys-[01]\.mk/m, 'the ys modules are not skipped');

chdir $root or die $!;
done_testing;
