#!/usr/bin/perl
# gen-predeforder.pl -- writes library/ccl_predeforder.pl: the order of clang's predefined macros in its `<built-in>' buffer
# (1.6.179), for the note `<built-in>:N: note: previous definition is here' under a #define of a predefined name.
#
#   perl module/gen-predeforder.pl > library/ccl_predeforder.pl          (CLANG names the clang, clang by default)
#
# Clang writes its predefined macros as the lines of one buffer, a `#define' a line, in the order of its InitPreprocessor
# and of the target's getTargetDefines, two empty lines after `__GCC_CONSTRUCTIVE_SIZE'; `-E -dD' prints that buffer. Which
# lines are there depends on the target, the language and its level, -O, the CPU and the feature flags, but on each machine
# one order holds them all: each set is a part of one sequence. The sets are asked of clang under every target, language,
# level and option that the compiler acts on, every CPU of library/ccl_cpus.pl and every feature flag and extension of
# library/ccl_cpuflags.pl -- aarch64's again under -rtlib=compiler-rt, where function multiversioning's macro is there
# (1.6.183) --, and merged into that sequence, each machine's apart (Linux's and Darwin's x86-64 in one, aarch64's and arm64's
# in the other). A set that the sequence does not hold stops the generator.
#
# `ccl_predef_rank(Arch, Name, Rank)': Name's place in Arch's sequence, a function-like macro by its name alone;
# `ccl_predef_blank(Arch, Rank)': an empty line's, there in every set. The line of a macro in a build's buffer is one more
# than the count of the build's predefined macros and empty lines before it (pp_predef_line/2).
use strict; use warnings;
my $C = $ENV{CLANG} || 'clang';
my $ver = `$C --version`; $ver =~ s/\n.*//s; $ver =~ s/.*version\s+(\S+).*/$1/;
my $ROOT = $0; $ROOT =~ s{/module/[^/]*$}{}; $ROOT = '.' if $ROOT eq $0;

sub dd {   # the buffer's lines of one set: a name a line, an empty line `#'
  my @a = @_; local $_;
  open(my $h, '-|', $C, @a, '-E', '-dD', '/dev/null') or die;
  my ($on, @s) = (0);
  while (<$h>) {
    chomp;
    if (/^# 1 "<built-in>" 3/) { $on = 1; next }
    if (/^# /) { $on = 0; next }
    next unless $on;
    if (/^#define (\w+)/) { push @s, $1 } elsif (/^\s*$/) { push @s, '#' } else { die "a line of no kind: $_\n" }
  }
  close $h;
  my $n = 0; for (@s) { $_ = '#' . ++$n if $_ eq '#' }   # the first empty line, the second
  die "gen-predeforder: a set of $n empty lines (@a)\n" if @s && $n != 2;   # the preprocessor counts both in every build
  return \@s;
}
sub names { my ($kind, $arch) = @_; my @n;
  open(my $f, '<', "$ROOT/library/ccl_cpus.pl") or die; while (<$f>) { push @n, $1 if /^ccl_cpu\($arch, $kind, '([^']*)'\)\./ } close $f; return @n }

my %sets = (x86_64 => [], arm64 => []);
my @langs = ('c -std=c89', 'c -std=gnu89', 'c -std=c99', 'c -std=gnu99', 'c -std=c11', 'c -std=gnu11', 'c -std=c17', 'c -std=gnu17',
  'c -std=c23', 'c -std=gnu23', 'c -std=c2y', 'c++ -std=c++98', 'c++ -std=gnu++98', 'c++ -std=c++11', 'c++ -std=c++14',
  'c++ -std=c++17', 'c++ -std=gnu++17', 'c++ -std=c++20', 'c++ -std=gnu++20', 'c++ -std=c++23', 'c++ -std=c++26');
my @opts = ('', '-O1', '-Os', '-Oz -fno-rtti -fno-exceptions');
my %targets = (x86_64 => ['x86_64-linux-gnu', 'x86_64-apple-macos13', 'x86_64h-apple-macos13', 'x86_64-apple-ios16-simulator',
    'x86_64-apple-tvos17-simulator', 'x86_64-apple-watchos10-simulator', 'x86_64-apple-ios14-macabi'],
  arm64 => ['aarch64-linux-gnu', 'arm64-apple-macos14', 'arm64e-apple-macos14', 'arm64-apple-ios16', 'arm64-apple-tvos17',
    'arm64-apple-watchos10', 'arm64-apple-xros1', 'arm64-apple-driverkit22', 'arm64-apple-ios16-simulator', 'arm64-apple-ios14-macabi',
    'aarch64-apple-darwin']);
for my $m (keys %targets) { for my $t (@{$targets{$m}}) { for my $l (@langs) { for my $o (@opts) {
  push @{$sets{$m}}, dd('-target', $t, '-x', split(' ', $l), split(' ', $o)) } } } }
for my $l ('c -std=c17', 'c++ -std=c++17') {
  push @{$sets{x86_64}}, dd('-target', 'x86_64-linux-gnu', '-x', split(' ', $l), "-march=$_") for names('march', 'x86_64');
  push @{$sets{arm64}}, dd('-target', 'aarch64-linux-gnu', '-x', split(' ', $l), "-mcpu=$_") for names('mcpu', 'aarch64');
  push @{$sets{arm64}}, dd('-target', 'arm64-apple-macos14', '-x', split(' ', $l), "-mcpu=$_") for names('mcpu', 'aarch64');
}
open(my $f, '<', "$ROOT/library/ccl_cpuflags.pl") or die;
my (%xf, %ae);
while (<$f>) {
  $xf{$1} = 1 if /^ccl_cpu_flag\(x86_64, '([^']*)'/;
  $ae{"$1+$2"} = 1 if /^ccl_arm_ext\('([^']*)', '([^']*)'/;
}
close $f;
push @{$sets{x86_64}}, dd('-target', 'x86_64-linux-gnu', '-x', 'c', $_) for sort keys %xf;
push @{$sets{x86_64}}, dd('-target', 'x86_64-linux-gnu', '-x', 'c', '-march=x86-64-v4', $_) for sort keys %xf;
push @{$sets{arm64}}, dd('-target', 'aarch64-linux-gnu', '-x', 'c', "-march=$_") for sort keys %ae;
for my $t ('aarch64-linux-gnu', 'arm64-apple-macos14') { push @{$sets{arm64}}, dd('-target', $t, '-x', 'c', '-rtlib=compiler-rt') }   # function multiversioning's macro (1.6.183)
push @{$sets{arm64}}, dd('-target', 'aarch64-linux-gnu', '-x', 'c', '-rtlib=compiler-rt', "-march=$_") for sort keys %ae;

# THE -f, -m AND OTHER FLAGS' MACROS (1.6.214; library/ccl_fflags.pl acts on them): each flag alone, and all that a build may name at
# once, which orders their macros among one another; the Android and musl triples, whose systems' macros stand among them
my @ff = ('-ffast-math', '-Ofast', '-fexceptions', '-fsanitize=address', '-fshort-enums', '-fshort-wchar', '-funsigned-char', '-fsigned-char',
  '-fstack-protector', '-fstack-protector-strong', '-fstack-protector-all', '-fcf-protection', '-fopenmp', '-fblocks', '-fno-blocks', '-pthread', '-static',
  '-mcmodel=medium', '-mcmodel=large', '-mcmodel=kernel', '-fgnu89-inline', '-fchar8_t', '-fno-char8_t', '-ffreestanding', '-fno-pic', '-fpic', '-fPIC',
  '-fms-extensions', '-fgnuc-version=0', '-fprofile-generate', '-mbranch-protection=standard', '-fdefine-target-os-macros', '-fsized-deallocation',
  '-fno-aligned-allocation', '-frelaxed-template-template-args', '-fno-constant-cfstrings', '-fopenacc', '-fno-math-errno', '-fno-asynchronous-unwind-tables');
my $all = '-ffast-math -fexceptions -fshort-enums -fshort-wchar -funsigned-char -fcf-protection -fopenmp -fblocks -pthread -fchar8_t -fms-extensions -fsized-deallocation -frelaxed-template-template-args -fopenacc -fprofile-generate -fdefine-target-os-macros';
for my $t (['x86_64', 'x86_64-linux-gnu'], ['x86_64', 'x86_64-apple-macos13'], ['x86_64', 'x86_64-linux-musl'], ['x86_64', 'x86_64-linux-android30'],
    ['arm64', 'aarch64-linux-gnu'], ['arm64', 'arm64-apple-macos14'], ['arm64', 'aarch64-linux-musl'], ['arm64', 'aarch64-linux-android30']) {
  for my $l ('c -std=gnu17', 'c -std=c23', 'c++ -std=gnu++17', 'c++ -std=c++23') {
    push @{$sets{$t->[0]}}, dd('-target', $t->[1], '-x', split(' ', $l), $_ eq '' ? () : split(' ', $_)) for '', @ff, $all,
      map { "$all $_" } ('-fstack-protector', '-fstack-protector-strong', '-fstack-protector-all', '-fgnu89-inline', '-ffreestanding', '-Ofast', '-static', '-mbranch-protection=standard', '-mcmodel=large', '-fsanitize=address') } }

print "%% ccl_predeforder.pl -- THE ORDER OF CLANG'S PREDEFINED MACROS IN ITS <built-in> BUFFER (1.6.179), clang ${ver}'s:\n";
print "%% `ccl_predef_rank(Arch, Name, Rank)' and `ccl_predef_blank(Arch, Rank)', an empty line's -- GENERATED by\n";
print "%% module/gen-predeforder.pl, never edited by hand. The preprocessor loads it at a #define of a predefined name.\n";
for my $arch ('x86_64', 'arm64') {
  my (%succ, %indeg, %first, $i);
  for my $s (@{$sets{$arch}}) {
    for my $k (0 .. $#$s) { $first{$s->[$k]} //= $i++; $indeg{$s->[$k]} //= 0 }
    for my $k (1 .. $#$s) { my ($x, $y) = ($s->[$k - 1], $s->[$k]); next if $succ{$x}{$y}++; $indeg{$y}++ }
  }
  my @ready = sort { $first{$a} <=> $first{$b} } grep { !$indeg{$_} } keys %indeg; my @order;
  while (@ready) {
    my $n = shift @ready; push @order, $n;
    for my $m (keys %{$succ{$n} || {}}) { if (!--$indeg{$m}) { @ready = sort { $first{$a} <=> $first{$b} } (@ready, $m) } }
  }
  die "gen-predeforder: no one order holds ${arch}'s sets\n" if @order != keys %indeg;
  my %rank; @rank{@order} = (0 .. $#order);
  for my $s (@{$sets{$arch}}) { for my $k (1 .. $#$s) { die "gen-predeforder: a set out of order\n" if $rank{$s->[$k]} <= $rank{$s->[$k - 1]} } }
  for my $k (0 .. $#order) {
    my $n = $order[$k];
    if ($n =~ /^#/) { print "ccl_predef_blank($arch, $k).\n" } else { print "ccl_predef_rank($arch, '$n', $k).\n" }
  }
}
