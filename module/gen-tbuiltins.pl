#!/usr/bin/perl
# gen-tbuiltins.pl -- writes the tables of clang's builtins of a machine (1.6.214): library/ccl_ia32.pl and library/ccl_ia32x.pl, x86-64's
# `__builtin_ia32_*', and library/ccl_neon.pl, aarch64's `__builtin_neon_*' and `__builtin_arm_*': each one's prototype, the target
# features that it needs, the constants that its arguments take and the LLVM IR that clang writes for it.
#
#   perl module/gen-tbuiltins.pl x86_64|aarch64 DIR     (CLANG names the clang, clang by default, and OPT its opt, that of clang's own
#                                                        directory; DIR holds the files; STATE names a file that keeps the answers of the
#                                                        constants)
#
# The names are those that clang's own intrinsics headers write, and on x86-64 those that its library holds. The prototypes are clang's,
# from -ast-dump of a call of each with no argument; an argument that must be a constant is one that clang refuses as a variable, its
# values those of 0 to 255 that clang takes -- NEON's last one, the code of its vector type, those that <arm_neon.h> writes --; and the IR
# is clang's for each such value, its loads and its store of the operands left out. The IRs of one shape are one body: a number that
# changes with the constants is written {C,B,W,...}, C and W for each bit B that is set of the constants' number (the first argument's
# value and 256 times the second's), and a body stands under the numbers that it serves. A call whose IR has a branch, or no fit, is
# named on the error output and left out. The file of x86's 512 bit and masked forms is apart (ccl_ia32x.pl): a program of SSE or AVX
# loads the first alone.
use strict; use warnings;
my $C = $ENV{CLANG} || 'clang';  my $M = $ARGV[0] || ''; die "usage: gen-tbuiltins.pl x86_64|aarch64 DIR\n" unless $M =~ /^(x86_64|aarch64)$/; my $ARM = $M eq 'aarch64'; my $DIR = $ARGV[1] || '.';
my $ver = `$C --version`; $ver =~ s/\n.*//s; $ver =~ s/.*version\s+(\S+).*/$1/;
my $res = `$C -print-resource-dir`; chomp $res; my $OPT = $ENV{OPT} || "$res/../../../bin/opt";   # clang's own version's
my $T = $ENV{TMPDIR} || '/tmp'; $T .= "/gen-tb.$$"; mkdir $T or die;
my @TR = ('-target', "$M-linux-gnu");
# every feature that a flag names, but those that change the code generation of all
my $ROOT = $0; $ROOT =~ s{/module/[^/]*$}{}; $ROOT = '.' if $ROOT eq $0; my @F;
open(my $fh, '<', "$ROOT/library/ccl_cpuflags.pl") or die;
while (<$fh>) { last if $ARM; next unless /^ccl_cpu_flag\(x86_64, '(-m([^']*))'/; my ($f, $n) = ($1, $2); next if $n =~ /^no-|^x87|retpoline|lvi|general|speculative|seses|vzeroupper|apx|^avx10|^sse$|^mmx$/; push @F, $f }
close $fh; if ($ARM) { my @x = qw(aes sha2 sha3 sm4 dotprod fp16 fp16fml bf16 i8mm rdm lse fcma jscvt rcpc3 faminmax lut fp8 fp8fma fp8dot4 fp8dot2 f16mm f8f16mm f8f32mm crc memtag rng ls64 mops pauth);   # those that this clang knows
  while (1) { my $f = '-march=armv8.7-a' . join('', map { "+$_" } @x); my ($e) = grep { /unsupported argument '\+/ } `$C -target aarch64-linux-gnu $f -fsyntax-only -x c /dev/null 2>&1`; if ($e && $e =~ /'\+(\w+)'/) { my $b = $1; @x = grep { $_ ne $b } @x; next } push @F, $f; last } }
my %names; my %codes; my $NM = $ARM ? '__builtin_(?:neon|arm)_\\w+' : '__builtin_ia32_\\w+';
for my $h ($ARM ? map { "$res/include/$_.h" } ('arm_neon', 'arm_acle') : glob("$res/include/*.h")) { open(my $f, '<', $h) or die; while (<$f>) { $names{$1} = 1 while /\b($NM)/g;
    while (/\b(__builtin_neon_\w+)\(/g) { my ($n, $p, $d) = ($1, pos, 1); my $q = $p; while ($d && $q < length) { my $c = substr($_, $q, 1); $d++ if $c eq '('; $d-- if $c eq ')'; $q++ } my $as = substr($_, $p, $q - $p - 1); $codes{$n}{$1} = 1 if $ARM && $as =~ /, (\d+)$/ } } close $f }
# ... and those that no header writes (`__builtin_ia32_pause'), out of the strings of clang's library, which holds the names with no
# prefix from `aadd32' on, the builtins that a header declares as functions (`_mm_pause') before it; a name that is none is dropped
# below, by clang's own word
my ($so) = $ARM ? () : glob("$res/../../libclang-cpp.so*"); my %maybe;
if ($so) { open(my $h, '-|', "strings -n 5 $so") or die; my @l = <$h>; close $h; chomp @l; my ($at) = grep { $l[$_] eq 'aadd32' } 0 .. $#l;
  if (defined $at) { for (@l[$at .. ($at + 3500 > $#l ? $#l : $at + 3500)]) { $maybe{"__builtin_ia32_$_"} = 1 if /^[a-z][a-z0-9_]+$/ } for (@l[$at - 60 .. $at - 1]) { $maybe{$_} = 1 if /^(?:_mm_\w+|_m_\w+|__rdtsc)$/ } } }
for my $n (keys %maybe) { delete $maybe{$n} if $names{$n} }
if (%maybe) { my @m = sort keys %maybe; my $f = put('m.c', join('', map { "void f$_(void) { $m[$_](); }\n" } 0 .. $#m)); my %no;
  for (sh($C, @TR, '-fsyntax-only -ferror-limit=0', @F, $f, '2>&1')) { $no{$1} = 1 if /m\.c:(\d+):\d+: error: (?:use of unknown builtin|call to undeclared function|this builtin is only available on 32-bit)/ }
  $names{$m[$_]} = 1 for grep { !$no{$_ + 1} } 0 .. $#m }
my @N = sort keys %names;
sub put { my ($f, $t) = @_; open(my $h, '>', "$T/$f") or die; print $h $t; close $h; return "$T/$f" }
sub sh { my @a = @_; open(my $h, '-|', "@a") or die; my @l = <$h>; close $h; chomp @l; return @l }

# ---- the prototypes
my (%ret, %par);
{ my $s = join('', map { "void f(void) { $_(); }\n" =~ s/f\(void\)/f_$_(void)/r } @N); my $f = put('p.c', $s);
  my @ast = sh($C, @TR, '-fsyntax-only -ferror-limit=0 -Xclang -ast-dump', $f, '2>/dev/null');   # clang dies on a call of some NEON ones with no argument: each name alone then
  if (!grep { /FunctionDecl .* implicit/ } @ast) { for my $n (@N) { my $g = put('p1.c', "void f(void) { $n(); }\n"); push @ast, grep { /FunctionDecl .* implicit/ } sh($C, @TR, '-fsyntax-only -Xclang -ast-dump', $g, '2>/dev/null') } }
  for (@ast) {
    next unless /FunctionDecl .* implicit (?:used )?(\w+) '(.*)' extern/; my ($n, $t) = ($1, $2); next if $t =~ /__mfp8|__clang_sv|\.\.\./;
    $t =~ s/ __attribute__\(\((?:nothrow|const|pure|noreturn)[^)]*\)\)//g; $t =~ s/ noexcept.*$//;
    # the parameters are the last parenthesis of the type
    my $d = 0; my $i = length($t) - 1; for (; $i >= 0; $i--) { my $c = substr($t, $i, 1); $d++ if $c eq ')'; $d-- if $c eq '('; last if $d == 0 }
    my ($r, $p) = (substr($t, 0, $i), substr($t, $i + 1, length($t) - $i - 2)); $r =~ s/\s+$//;
    my (@ps, $cur); $cur = ''; $d = 0; for my $c (split //, $p) { $d++ if $c eq '('; $d-- if $c eq ')'; if ($c eq ',' && $d == 0) { push @ps, $cur; $cur = '' } else { $cur .= $c } } push @ps, $cur if $cur ne '';
    s/^\s+|\s+$//g for @ps; @ps = () if @ps == 1 && $ps[0] eq 'void';
    $ret{$n} = $r; $par{$n} = [@ps] } }
@N = grep { exists $ret{$_} } @N;
my %left; my %tcode;   # a type's code: v(N, E), or C's own words
sub code { my ($t) = @_; my $o = $t; my $q = '';
  if ($t =~ /^(const )?(volatile )?__attribute__\(\(__vector_size__\((\d+) \* sizeof\(([^)]*)\)\)\)\) ([^*]*?)\s*(\*?)$/) { my ($c, $n, $e, $p) = ($1, $3, $4, $6); my $v = "v($n, " . base($e) . ")"; $v = $c ? "pc($v)" : "p($v)" if $p; return $v }
  if ($t =~ /^(const )?(volatile )?([^*]*?)\s*\*$/) { my $e = $3; $e =~ s/ const$//; return $1 ? 'pc(' . base($e) . ')' : 'p(' . base($e) . ')' }
  return base($t) }
sub base { my ($e) = @_; $e =~ s/^const //; my %m = ('float' => 'float', 'double' => 'double', '_Float16' => '_Float16', '__bf16' => '__bf16', '__fp16' => '_Float16', 'char' => 'char', 'signed char' => 'schar', 'unsigned char' => 'uchar', 'short' => 'short',
    'unsigned short' => 'ushort', 'int' => 'int', 'unsigned int' => 'uint', 'long' => 'long', 'unsigned long' => 'ulong', 'long long' => 'llong', 'unsigned long long' => 'ullong', 'void' => 'void', '_Bool' => '\'_Bool\'', '__size_t' => 'ulong', '__ptrdiff_t' => 'long', '__int128' => 'int128', 'unsigned __int128' => 'uint128');
  return $m{$e} // die "gen-tbuiltins: a type of no kind: $e\n" }
sub isptr { $_[0] =~ /\*$/ }

# ---- a function that calls NAME: its operands through pointers, one an argument a line
my @INC = $ARM ? () : ('-include', 'x86intrin.h');   # the builtins that a header declares
sub fn { my ($n, $id, $k) = @_; my @p = @{$par{$n}}; my (@ps, @as);
  for my $i (0 .. $#p) { my $t = $p[$i];
    if (defined $k->{$i}) { push @as, $k->{$i}; next }
    if (isptr($t)) { my $u = $t; push @ps, "__typeof__($t) p$i"; push @as, "p$i" } else { push @ps, "__typeof__($t) *p$i"; push @as, "*p$i" } }
  my $r = $ret{$n}; push @ps, "__typeof__($r) *r" if $r ne 'void';
  return "void $id(" . (join(', ', @ps) || 'void') . ") { " . ($r ne 'void' ? '*r = ' : '') . "$n(\n" . join(",\n", @as) . "); }\n" }

# ---- the functions of a file that clang takes: the numbers of those with no error, and an error's words
sub check { my ($jobs) = @_; my (@ok, @why); my $CH = 20000;
  for (my $b = 0; $b < @$jobs; $b += $CH) { my $e = $b + $CH - 1; $e = $#$jobs if $e > $#$jobs; my ($s, $l, @at) = ('', 1);
    for my $j ($b .. $e) { my $t = fn($jobs->[$j][0], "f$j", $jobs->[$j][1]); my $c = () = $t =~ /\n/g; $at[$_] = $j for $l .. $l + $c - 1; $s .= $t; $l += $c; $ok[$j] = 1 }
    my $f = put('v.c', $s); for (sh($C, @TR, @INC, '-fsyntax-only -ferror-limit=0', @F, $f, '2>&1')) { if (/v\.c:(\d+):\d+: error: (.*)/ && defined $at[$1]) { $ok[$at[$1]] = 0; $why[$at[$1]] //= $2 } } }
  return (\@ok, \@why) }
use Storable qw(store retrieve); my $state = $ENV{STATE} // ''; my $st = $state ne '' && -f $state ? retrieve($state) : undef;
# ---- the arguments that must be constants: the fewest of the integers whose constants clang takes
my %const; my %vals;
if ($st) { %const = %{$st->[0]}; %vals = %{$st->[1]}; %left = %{$st->[2]}; @N = grep { !$left{$_} } @N }
else { my @left = @N; my %code0 = map { my $n = $_; my ($c) = sort { $a <=> $b } keys %{$codes{$n} || {}}; ($n => defined $c ? { $#{$par{$n}} => $c } : {}) } @N;   # NEON's type code, one that the header writes
  my ($ok, $why) = check([map { [$_, $code0{$_}] } @left]); for (0 .. $#left) { $const{$left[$_]} = { map { $_ => 1 } keys %{$code0{$left[$_]}} } if $ok->[$_] && %{$code0{$left[$_]}} } @left = map { $left[$_] } grep { !$ok->[$_] } 0 .. $#left;
  for my $size (1 .. 3) { my @jobs;
    for my $n (@left) { my @i = grep { !isptr($par{$n}[$_]) && !defined $code0{$n}{$_} && $par{$n}[$_] !~ /vector_size|float|double|bf16|fp16/i } 0 .. $#{$par{$n}}; my @sets = ([]);
      for (1 .. $size) { my @t; for my $q (@sets) { for my $i (@i) { push @t, [@$q, $i] if !@$q || $i > $q->[-1] } } @sets = @t }
      for my $q (@sets) { my @as = ({ %{$code0{$n}} }); for my $i (@$q) { @as = map { my $a = $_; map { { %$a, $i => $_ } } (0, 1, 4, 8) } @as } push @jobs, map { [$n, $_] } @as } }
    my ($ok) = check(\@jobs); for my $j (0 .. $#jobs) { my ($n, $k) = @{$jobs[$j]}; $const{$n} //= { map { $_ => 1 } keys %$k } if $ok->[$j] }
    @left = grep { !$const{$_} } @left }
  $left{$_} = 'no constant is taken' for @left; @N = grep { !$left{$_} } @N }
# ---- the values that each takes
if (!$st) { my @cn = grep { $const{$_} } @N; my @jobs;
  for my $n (@cn) { my @i = sort { $a <=> $b } keys %{$const{$n}}; for my $i (@i) { my @c = sort { $a <=> $b } keys %{$codes{$n} || {}}; if (@c && $i == $#{$par{$n}}) { $vals{$n}{$i}{$_} = 1 for @c; next }
    for my $v (0 .. 255) { for my $w (@i > 1 ? (@c ? @c : (0, 1, 4, 8)) : (0)) { push @jobs, [$n, $i, $v, { map { $_ => ($_ == $i ? $v : $w) } @i }] } } } }
  my ($ok) = check([map { [$_->[0], $_->[3]] } @jobs]); for my $j (0 .. $#jobs) { my ($n, $i, $v) = @{$jobs[$j]}; $vals{$n}{$i}{$v} = 1 if $ok->[$j] } }
store([\%const, \%vals, \%left], $state) if $state ne '' && !$st;
# ---- the features
my %feat;
{ my @jobs; for my $n (@N) { my $k = {}; if ($const{$n}) { for my $i (keys %{$const{$n}}) { my @v = sort { $a <=> $b } keys %{$vals{$n}{$i} || {}}; $k->{$i} = @v ? $v[0] : 0 } } push @jobs, [$n, $k] }
  my ($ok) = check(\@jobs); my $s = "void f(void) {\n" . join('', map { my $t = fn($jobs[$_][0], 'f', $jobs[$_][1]); $t =~ s/^void f\((.*?)\) \{ (?=\S*(?: = )?\w+\(\n)//s; my $ps = $1; $ps = $ps eq 'void' ? '' : join('', map { "$_; " } split /, (?=__typeof__)/, $ps); "{ $ps$t" } grep { $ok->[$_] } 0 .. $#jobs) . "}\n";   # an error of the read would keep all from the code generation, and one of a function's the next functions
  my $f = put('t.c', $s); for (sh($C, @TR, @INC, '-c -o /dev/null -ferror-limit=0', $f, '2>&1')) { $feat{$1} = $2 if /error: '(\w+)' needs target feature (\S+)/ } }
# ---- the IR
my %body; my %decl;
{ my @jobs;
  for my $n (@N) { my @i = sort { $a <=> $b } keys %{$const{$n} || {}}; my @combos = ({});
    my $none = 0; for my $i (@i) { my @v = sort { $a <=> $b } keys %{$vals{$n}{$i} || {}}; $none = 1 unless @v; @combos = map { my $c = $_; map { { %$c, $i => $_ } } @v } @combos; }
    if ($none) { $left{$n} = 'no constant is taken'; next }
    if (@i > 2 || @combos > 4096) { $left{$n} = 'too many constants'; next }
    push @jobs, [$n, $_, \@i] for @combos }
  { my @m = grep { @{$jobs[$_][2]} > 1 } 0 .. $#jobs; my ($ok) = check([map { [$jobs[$_][0], $jobs[$_][1]] } @m]); my %no = map { $m[$_] => 1 } grep { !$ok->[$_] } 0 .. $#m; @jobs = map { $jobs[$_] } grep { !$no{$_} } 0 .. $#jobs }   # a lane that a type has not
  my $CH = 8000; for (my $b = 0; $b < @jobs; $b += $CH) { my $e = $b + $CH - 1; $e = $#jobs if $e > $#jobs; my ($s, $l, @at) = ('', 1);
    for my $j ($b .. $e) { next if $left{$jobs[$j][0]}; my $t = fn($jobs[$j][0], "f$j", $jobs[$j][1]); my $c = () = $t =~ /\n/g; $at[$_] = $j for $l .. $l + $c - 1; $s .= $t; $l += $c } my $f = put('i.c', $s);
    my ($cur, @ls);
    for (sh($C, @TR, @INC, '-O1 -Xclang -disable-llvm-passes -Xclang -relaxed-aliasing -S -emit-llvm -o -', @F, $f, "2>$T/i.err |", $OPT, '-S -passes=mem2reg')) {
      if (/^define .*? \@f(\d+)\((.*)\)/) { $cur = $1; @ls = (); next }
      if (/^\}/ && defined $cur) { take($jobs[$cur], [@ls]); undef $cur; next }
      if (defined $cur) { push @ls, $_ if /\S/; next }
      if (/^(declare .*? \@([\w.]+)\(.*?\))(?: |$)/) { my ($d, $n) = ($1, $2); $d =~ s/ (?:immarg|noundef|captures\(\w+\)|readonly|writeonly|nocapture|dead_on_unwind|noalias)(?=[,) ])//g; $decl{$n} = $d } }
    # an error of the code generation, a feature that no flag here gives: its builtin goes, and the chunk is asked again
    open(my $ef, '<', "$T/i.err"); my $bad = 0; while (<$ef>) { if (/i\.c:(\d+):\d+: error: (.*)/ && defined $at[$1]) { $left{$jobs[$at[$1]][0]} = $2; $bad = 1 } } close $ef; if ($bad) { $b -= $CH; next } } }
sub take { my ($j, $ls) = @_; my ($n, $k, $i) = @$j; my @p = @{$par{$n}}; my (%m, $np); $np = 0;
  my @out; my $res = '';
  for my $x (0 .. $#p) { next if defined $k->{$x}; $m{'%' . $np} = isptr($p[$x]) ? "%a$x" : "\@$x"; $np++ } my $rp = $ret{$n} ne 'void' ? '%' . $np : ''; my $nt = 0;
  for my $l (@$ls) { my $s = $l; $s =~ s/^\s+//; $s =~ s/, !(?!\{)[\w.]+ !\d+//g; $s =~ s/ #\d+//g; $s =~ s/\bnoundef //g; next if $s =~ /^ret void/;
    if ($s =~ /^(?:br|switch|unreachable|\d+:)/) { $left{$n} = 'a branch'; return }
    if ($s =~ /^(%\w+) = load [^,]*, ptr (%\w+)(?:, align \d+)?$/) { my ($d, $w) = ($1, $m{$2} // ''); if ($w =~ s/^\@/%a/) { $m{$d} = $w; next } }
    if ($rp && $s =~ /^store (.*), ptr \Q$rp\E(?:, align \d+)?$/) { my $v = $1; $v =~ s/(%\w+)/$m{$1} \/\/ $1/ge; $res = $v; next }
    if ($s =~ /^(%\w+) = /) { $nt++; $m{$1} = "%t$nt" }
    $s =~ s/(%\d+)\b/$m{$1} \/\/ $1/ge; push @out, $s }
  push @out, "= $res" if $rp; my $key = 0; my $sh = 0; for my $x (@$i) { $key += $k->{$x} << $sh; $sh += 8 }
  my $t = join("\n", @out); $t =~ s/<(\d+) x (i\d+)> zeroinitializer/"<$1 x $2> <" . join(', ', ("$2 0") x $1) . '>'/ge if $t =~ /shufflevector/; $t =~ s/<(\d+) x (i\d+)> splat \((i\d+ -?\d+)\)/"<$1 x $2> <" . join(', ', ($3) x $1) . '>'/ge if $t =~ /shufflevector/;
  $body{$n}{$key} = $t }
# ---- one body for the IRs of one shape
sub ranges { my @v = sort { $a <=> $b } @_; my @r; for my $v (@v) { if (@r && $r[-1][1] == $v - 1) { $r[-1][1] = $v } else { push @r, [$v, $v] } } return join(', ', map { $_->[0] == $_->[1] ? $_->[0] : "$_->[0]-$_->[1]" } @r) }
sub fit { my ($ks, $vs) = @_;   # the number at each key: C and the weights of the bits, or nothing
  my %v; @v{@$ks} = @$vs; my @k = @$ks; my $k0 = $k[0]; my $all = 0; $all |= $_ ^ $k0 for @k; my %w;
  my ($c); my @bits = grep { $all >> $_ & 1 } 0 .. 15;
  for my $b (@bits) { my $f; for my $k (@k) { if (exists $v{$k ^ (1 << $b)}) { my ($hi, $lo) = $k >> $b & 1 ? ($k, $k ^ (1 << $b)) : ($k ^ (1 << $b), $k); $f = $v{$hi} - $v{$lo}; last } } return unless defined $f; $w{$b} = $f }
  $c = $v{$k0}; for my $b (@bits) { $c -= $w{$b} if $k0 >> $b & 1 }
  for my $k (@k) { my $s = $c; for my $b (@bits) { $s += $w{$b} if $k >> $b & 1 } return unless $s == $v{$k} }
  my @w = grep { $w{$_} } @bits; return @w ? '{' . join(',', $c, map { ($_, $w{$_}) } @w) . '}' : $c }
sub bodies { my ($n) = @_; my $bd = $body{$n}; my %sh; my @r;
  for my $k (sort { $a <=> $b } keys %$bd) { my (@h, $t); $t = $bd->{$k}; $t =~ s/\b(i\d+) (-?\d+)\b(?!\.)/push @h, $2; "$1 \0"/ge; push @{$sh{$t}}, [$k, \@h] }
  for my $t (sort { $sh{$a}->[0][0] <=> $sh{$b}->[0][0] } keys %sh) { push @r, fitall($t, $sh{$t}) or do { $left{$n} = 'no fit'; return } }
  return @r }
sub fitall { my ($t, $g) = @_; my @ks = map { $_->[0] } @$g; my $nh = @{$g->[0][1]}; my @f; my $ok = 1;
  for my $h (0 .. $nh - 1) { my $x = fit(\@ks, [map { $_->[1][$h] } @$g]); if (!defined $x) { $ok = 0; last } push @f, $x }
  if ($ok) { my $u = $t; my $i = 0; $u =~ s/\0/$f[$i++]/g; return ([ranges(@ks), $u]) }
  return () if @$g < 2; my $m = int(@$g / 2);   # two halves, each its own
  my @a = fitall($t, [@$g[0 .. $m - 1]]); my @b = fitall($t, [@$g[$m .. $#$g]]); return (@a && @b) ? (@a, @b) : () }
# ---- the files
sub q1 { my $s = $_[0]; $s =~ s/\\/\\\\/g; $s =~ s/'/\\'/g; return "'$s'" }
my %fh; my $TB = $ARM ? 'ccl_neon' : 'ccl_ia32'; my @XS = $ARM ? ('') : ('', 'x'); for my $x (@XS) { open($fh{$x}, '>', "$DIR/$TB$x.pl") or die; my $f = $fh{$x};
  print $f "%% $TB$x.pl -- clang's " . ($ARM ? 'aarch64' : 'x86') . " builtins" . ($x ? ', the 512 bit and the masked forms' : '') . ", written by module/gen-tbuiltins.pl from clang $ver; never edited (1.6.214).\n"
    . "%% $TB$x(Name, Result, Parameters, Features, Constants, Bodies): the types v(N, E), p(T), pc(T) or a word; Features clang's\n%% words of what it needs; Constants c(I, Values) for each argument, from 0, that must be one; Bodies b(Numbers, Lines), the\n%% lines of LLVM IR, %aI an operand, %tJ a value, {C,B,W,...} a number by the constants' bits, `= T V' the result.\n%% $TB${x}_decl(Name, Line): the intrinsic's declaration.\n"; }
my (%cnt, %need); $cnt{$_} = 0 for '', 'x';
for my $n (@N) { my @b = $left{$n} ? () : bodies($n); next unless @b; my $x = !$ARM && (($feat{$n} // '') =~ /avx512|avx10|amx/ || $n =~ /512|mask/) ? 'x' : ''; $cnt{$x}++;
  my @cs = map { my $i = $_; "c($i, [" . ranges(keys %{$vals{$n}{$i}}) . "])" } sort { $a <=> $b } keys %{$const{$n} || {}};
  for my $q (@b) { $need{$x}{$1} = 1 while $q->[1] =~ /\@(llvm[\w.]+)/g }
  my $cl = "$TB$x('$n', " . code($ret{$n}) . ", [" . join(', ', map { code($_) } @{$par{$n}}) . "], " . q1($feat{$n} // '') . ", [" . join(', ', @cs) . "], [" . join(', ', map { 'b([' . $_->[0] . '], [' . join(', ', map { q1($_) } split /\n/, $_->[1]) . '])' } @b) . "]).\n"; print {$fh{$x}} (length($cl) > 7801 ? "% cocolint: Z1 -- never in a store: the library loads this table from its file, a fact a builtin\n" : '') . $cl }
for my $x (@XS) { print {$fh{$x}} "$TB${x}_decl(" . q1($_) . ", " . q1($decl{$_} // die "no declaration of $_") . ").\n" for sort keys %{$need{$x} || {}}; close $fh{$x} }
printf STDERR "clang %s: %d names, %d and %d done\n", $ver, scalar @N, $cnt{''}, $cnt{x} // 0; print STDERR "left: $_: $left{$_}\n" for sort keys %left;
system('rm', '-rf', $T) unless $ENV{KEEP};
