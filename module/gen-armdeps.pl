#!/usr/bin/perl
# gen-armdeps.pl -- writes library/ccl_armdeps.pl: which aarch64 extensions a `noEXT' of -march= and -mcpu= takes away with it
# (1.6.214), as clang's own driver answers for `-march=armv8-a+E+noX', each pair of library/ccl_cpuflags.pl's extensions asked.
#
#   perl module/gen-armdeps.pl > library/ccl_armdeps.pl          (CLANG names the clang, clang by default)
#
# `ccl_arm_deps(X, Es)': the extensions E that are off after `+E+noX', X itself the first. An extension that stands in X's list needs
# X, so that `+E' turns X on too (dr_arm_exts_on/3).
use strict; use warnings;
my $C = $ENV{CLANG} || 'clang'; my $ver = `$C --version`; $ver =~ s/\n.*//s; $ver =~ s/.*version\s+(\S+).*/$1/;
my $ROOT = $0; $ROOT =~ s{/module/[^/]*$}{}; $ROOT = '.' if $ROOT eq $0;
my (%on); open(my $f, '<', "$ROOT/library/ccl_cpuflags.pl") or die; while (<$f>) { $on{$1} = 1 if /^ccl_arm_ext\('armv8-a', '([^']*)'/ && $1 !~ /^no/ } close $f;
my @E = sort keys %on;
sub feats { my ($m) = @_; my %s; local $_; open(my $h, '-|', "$C --target=aarch64-linux-gnu -march=$m -### -c -x c /dev/null 2>&1") or die; while (<$h>) { while (/"-target-feature" "\+([^"]*)"/g) { $s{$1} = 1 } } close $h; return \%s }
my $base = feats('armv8-a'); my %own; $own{$_} = feats("armv8-a+$_") for @E;
print "%% ccl_armdeps.pl -- the extensions that `noEXT' takes away on aarch64, written by module/gen-armdeps.pl from clang $ver; never edited (1.6.214)\n";
for my $x (@E) { my @d;
  for my $e (@E) { next if $e eq $x; my $s = feats("armv8-a+$e+no$x"); push @d, $e if grep { !$s->{$_} } keys %{$own{$e}} }
  # the base's own features that noX takes away are no fault of E's
  my $nb = feats("armv8-a+no$x"); my @gone = grep { !$nb->{$_} } keys %$base;
  if (@gone) { my %g = map { $_ => 1 } @gone; @d = grep { my $e = $_; my $s = feats("armv8-a+$e+no$x"); scalar grep { !$s->{$_} && !$g{$_} } keys %{$own{$e}} } @d }
  print "ccl_arm_deps('$x', [" . join(', ', map { "'$_'" } $x, @d) . "]).\n" }
