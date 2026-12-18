#!/usr/bin/perl
# gen-attrs.pl -- writes library/ccl_attrs.pl: clang's attribute names, for the words of -Wunknown-attributes (1.6.167).
#
#   perl module/gen-attrs.pl > library/ccl_attrs.pl          (CLANG names the clang, clang by default; a Linux box)
#
# Three things are asked of clang 23 itself, none is written by hand:
#   1. THE SPELLINGS. clang corrects an unknown name against every spelling of every attribute, in the order of its own
#      sorted list (AttributeSpellingList.inc, which no installed file holds). The list is read out of libclang-cpp.so:
#      the array of pointers that holds `aarch64_vector_pcs', then `abi_tag', is followed both ways while its strings
#      stay in order. The scopes' list is found the same way, by `clang', then `gnu'.
#   2. WHAT IS KNOWN. Each spelling is written before an object and before a function, as `__attribute__((N))' and as
#      `[[N]]' and `[[S::N]]' under each scope, in C and in C++, for x86-64 and for aarch64; a name of which clang says
#      `unknown attribute' before both is unknown, and one that it takes before either is known -- the table says no
#      word that clang does not say. A name of the form `__x__' is known as `x' alone, as clang normalizes it before
#      it looks.
#   3. WHAT clang MAY SUGGEST. The nearest spelling is suggested only where `__has_attribute', `__has_c_attribute' or
#      `__has_cpp_attribute' answers for it, so each is asked of every spelling and scope.
# And the words of -Wignored-attributes that a subject gives: `'N' attribute ignored' where the six subjects that are
# probed -- a file's object, a function, a block's object, a parameter, a member and a typedef -- all say it; and for a
# file's object and for a function, `'N' attribute only applies to ...' and a calling convention that the target does not
# have, where every probed form of the subject -- the attribute before the declaration, before the name, after a `*' and
# after the declarator; an object of an integer, a floating and a pointer type, an array, with and without an initializer;
# a declaration and a definition, results and parameters of three kinds -- says that one word and no other, and where a
# function's word names no function, no result and no parameter: the driver says it of such forms alone.
use strict; use warnings;

my $clang = $ENV{CLANG} || 'clang';
my $tmp = $ENV{TMPDIR} || '/tmp'; my $base = "$tmp/gen-attrs.$$";
my @archs = (['x86_64', 'x86_64-unknown-linux-gnu'], ['aarch64', 'aarch64-unknown-linux-gnu']);
my @langs = (['c', '-std=c23', 'c'], ['cpp', '-std=c++26', 'cpp']);

sub lib_path {
    return $ENV{CLANG_CPP_LIB} if $ENV{CLANG_CPP_LIB};
    my $bin = `sh -c 'command -v $clang'`; chomp $bin; my $real = `readlink -f $bin`; chomp $real;
    (my $dir = $real) =~ s{/bin/[^/]*$}{/lib};
    my @c = sort glob("$dir/libclang-cpp.so*"); die "gen-attrs: no libclang-cpp.so under $dir\n" unless @c;
    my $p = `readlink -f $c[-1]`; chomp $p; return $p;
}

# the sorted runs of strings that an array of pointers in the library names, by one anchor pair each
sub runs {
    my ($path, @anchors) = @_;
    open(my $fh, '<:raw', $path) or die "gen-attrs: $path: $!\n"; local $/; my $d = <$fh>; close $fh;
    substr($d, 0, 4) eq "\x7fELF" or die "gen-attrs: $path is no ELF file\n";
    my ($class, $data) = unpack('CC', substr($d, 4, 2)); ($class == 2 && $data == 1) or die "gen-attrs: an ELF64 little-endian file is needed\n";
    my $shoff = unpack('Q<', substr($d, 0x28, 8)); my ($shentsize, $shnum, $shstrndx) = unpack('S<S<S<', substr($d, 0x3A, 6));
    my @secs;
    for my $i (0 .. $shnum - 1) {
        my ($name, $type, $flags, $addr, $off, $size) = unpack('L<L<Q<Q<Q<Q<', substr($d, $shoff + $i * $shentsize, 40));
        push @secs, { name => $name, type => $type, addr => $addr, off => $off, size => $size };
    }
    my $stro = $secs[$shstrndx]{off};
    for my $s (@secs) { my $o = $stro + $s->{name}; my $e = index($d, "\0", $o); $s->{n} = substr($d, $o, $e - $o); }
    my @load = grep { $_->{type} != 8 && $_->{addr} } @secs;
    my $v2o = sub { my $v = shift; for my $s (@load) { return $s->{off} + $v - $s->{addr} if $v >= $s->{addr} && $v < $s->{addr} + $s->{size}; } return undef; };
    my %rel;
    for my $s (grep { $_->{n} eq '.rela.dyn' } @secs) {
        for (my $i = 0; $i < $s->{size} / 24; $i++) {
            my ($off, $info, $add) = unpack('Q<Q<q<', substr($d, $s->{off} + $i * 24, 24));
            $rel{$off} = $add if ($info & 0xffffffff) == 8;      # R_X86_64_RELATIVE
        }
    }
    my $slot = sub { my $a = shift; return $rel{$a} if exists $rel{$a}; my $o = $v2o->($a); return undef unless defined $o; return unpack('Q<', substr($d, $o, 8)); };
    my $str = sub {
        my $v = $slot->(shift); return undef unless defined $v && $v;
        my $o = $v2o->($v); return undef unless defined $o;
        my $e = index($d, "\0", $o); return undef if $e < 0 || $e - $o > 80;
        my $s = substr($d, $o, $e - $o); return $s =~ /^[\x20-\x7e]+$/ ? $s : undef;
    };
    my @out;
    for my $an (@anchors) {
        my ($first, $second) = @$an; my $at;
        for my $a (sort { $a <=> $b } keys %rel) {
            my $s = $str->($a); next unless defined $s && $s eq $second;
            my $p = $str->($a - 8); if (defined $p && $p eq $first) { $at = $a; last; }
        }
        die "gen-attrs: no table holds `$first', then `$second'\n" unless defined $at;
        my ($lo, $hi) = ($at, $at);
        while (1) { my $p = $str->($lo - 8); last unless defined $p && $p lt $str->($lo); $lo -= 8; }
        while (1) { my $n = $str->($hi + 8); last unless defined $n && $n gt $str->($hi); $hi += 8; }
        my @names; for (my $a = $lo; $a <= $hi; $a += 8) { push @names, $str->($a); }
        push @out, \@names;
    }
    return @out;
}

sub run_clang {
    my ($args, $src, $suffix, $want) = @_;
    my $f = "$base.$suffix"; open(my $o, '>', $f) or die "gen-attrs: $f: $!\n"; print $o $src; close $o;
    my $cmd = "$clang @$args $f " . ($want eq 'out' ? '2>/dev/null' : '2>&1 >/dev/null');
    my $r = `$cmd`; unlink $f; return $r;
}

my ($names, $scopes) = runs(lib_path(), ['aarch64_vector_pcs', 'abi_tag'], ['clang', 'gnu']);
my @ident = grep { /^[A-Za-z_][A-Za-z0-9_]*$/ } @$names;
my @keys = ('g', map { "b:$_" } ('', @$scopes));
sub written { my ($key, $n) = @_; return "__attribute__(($n))" if $key eq 'g'; my $s = substr($key, 2); return $s eq '' ? "[[$n]]" : "[[${s}::$n]]"; }
# a name that clang normalizes before it looks is known by its short form alone
sub normal { my ($key, $n) = @_; return ($key eq 'g' || $key eq 'b:' || $key eq 'b:gnu' || $key eq 'b:clang') && length($n) >= 4 && $n =~ /^__.*__$/; }

my (%known, %has, %ignored, %on);
for my $ar (@archs) {
    my ($arch, $triple) = @$ar;
    for my $lg (@langs) {
        my ($lang, $std, $suffix) = @$lg;
        # what clang may suggest
        my $src = ''; my $fn = $lang eq 'c' ? '__has_c_attribute' : '__has_cpp_attribute';
        for my $n (@ident) {
            $src .= "#if __has_attribute($n)\nH g $n\n#endif\n";
            for my $s ('', @$scopes) { my $q = $s eq '' ? $n : "${s}::$n"; $src .= "#if $fn($q)\nH b:$s $n\n#endif\n"; }
        }
        for my $l (split /\n/, run_clang(['-target', $triple, $std, '-E', '-P'], $src, $suffix, 'out')) {
            $has{"$2\t$1"}{"$lang $arch"} = 1 if $l =~ /^H (\S+) (\S+)$/;
        }
        # what clang knows: no `unknown attribute' before an object and before a function
        for my $subject (0, 1) {
            my @at; $src = '';
            for my $n (@ident) { for my $key (@keys) { push @at, [$key, $n]; $src .= written($key, $n) . ($subject ? ' void k' . scalar(@at) . "(void);\n" : ' int k' . scalar(@at) . ";\n"); } }
            my %unknown;
            for my $l (split /\n/, run_clang(['-target', $triple, $std, '-fsyntax-only', '-ferror-limit=0'], $src, $suffix, 'err')) {
                $unknown{$1} = 1 if $l =~ /^[^:]*:(\d+):\d+: warning: unknown attribute /;
            }
            for my $i (0 .. $#at) { my ($key, $n) = @{$at[$i]}; next if normal($key, $n) || $unknown{$i + 1}; $known{"$n\t$key"}{"$lang $arch"} = 1; }
        }
        # the two words that no subject changes, in GNU's syntax
        my @forms = ('<A> int k<N>;', '<A> void k<N>(void);', 'void k<N>(void) { <A> int v = 0; (void)v; }', 'void k<N>(<A> int p);', 'struct k<N> { <A> int m; };', 'typedef <A> int k<N>;');
        my %said;
        for my $fi (0 .. $#forms) {
            my @at; $src = '';
            for my $n (@ident) { next if normal('g', $n); push @at, $n; my $line = $forms[$fi]; my $k = scalar(@at); $line =~ s/<A>/__attribute__(($n))/; $line =~ s/<N>/$k/; $src .= "$line\n"; }
            my %first;
            for my $l (split /\n/, run_clang(['-target', $triple, $std, '-fsyntax-only', '-ferror-limit=0'], $src, $suffix, 'err')) {
                $first{$1} //= "$2: $3" if $l =~ /^[^:]*:(\d+):\d+: (warning|error): (.*)$/;
            }
            for my $i (0 .. $#at) { $said{$at[$i]}[$fi] = $first{$i + 1} // ''; }
        }
        for my $n (keys %said) {
            my @w = @{$said{$n}};
            $ignored{$n}{"$lang $arch"} = 1 if !grep { $_ ne "warning: '$n' attribute ignored [-Wignored-attributes]" } @w;
        }
        # the words that a file's object and a function give, one and the same in every form of the subject
        my %sforms = (
            object   => ['<A> int k<N>;', 'int <A> k<N>;', 'int k<N> <A>;', '<A> extern const char *k<N>;', '<A> unsigned k<N>[2];', 'static double k<N> <A> = 1;',
                         'static const char * <A> k<N> = 0;'],
            function => ['<A> void k<N>(void);', 'void <A> k<N>(void);', 'void k<N>(void) <A>;', '<A> int k<N>(int a) { return a; }', '<A> static int *k<N>(int a, char *b);',
                         'int * <A> k<N>();', 'static inline int k<N>(void) <A>;'],
        );
        for my $sub (sort keys %sforms) {
            my %words;
            for my $form (@{$sforms{$sub}}) {
                my @at; $src = '';
                for my $n (@ident) { next if normal('g', $n); push @at, $n; my $line = $form; my $k = scalar(@at); $line =~ s/<A>/__attribute__(($n))/; $line =~ s/<N>/$k/; $src .= "$line\n"; }
                my %all;
                for my $l (split /\n/, run_clang(['-target', $triple, $std, '-fsyntax-only', '-ferror-limit=0'], $src, $suffix, 'err')) {
                    push @{$all{$1}}, "$2: $3" if $l =~ /^[^:]*:(\d+):\d+: (warning|error): (.*)$/;
                }
                for my $i (0 .. $#at) { push @{$words{$at[$i]}}, join("\n", @{$all{$i + 1} // []}); }
            }
            for my $n (keys %words) {
                my @w = @{$words{$n}}; next if grep { $_ ne $w[0] } @w;
                next unless $w[0] =~ /^warning: '\Q$n\E' (attribute only applies to [^;'\n]*|calling convention is not supported for this target) \[-Wignored-attributes\]$/;
                my $words = $1; next if $sub eq 'function' && $words =~ /function|routine|return|parameter|argument/ && $words !~ /^attribute only applies to parameters$/;
                next if $sub eq 'object' && $words =~ /calling|pointer|variable|type/ && $words !~ /^attribute only applies to local variables$/ && $words !~ /typedefs/;
                $on{"$n\t$sub\t$words"}{"$lang $arch"} = 1;
            }
        }
    }
}

# one fact a name and key, its languages and machines merged where all agree
my @all = map { my $a = $_->[0]; map { "$_->[0] $a" } @langs } @archs;
sub where {
    my ($h, $full) = @_; my @w;
    my @on = grep { ($h->{$_} // 0) == $full } @all;
    return () unless @on; return (['any', 'any']) if @on == @all;
    my %left = map { $_ => 1 } @on;
    for my $lg (@langs) { my $l = $lg->[0]; next if grep { !$left{"$l $_->[0]"} } @archs; push @w, [$l, 'any']; delete $left{"$l $_->[0]"} for @archs; }
    for my $ar (@archs) { my $a = $ar->[0]; next if grep { !$left{"$_->[0] $a"} } @langs; push @w, ['any', $a]; delete $left{"$_->[0] $a"} for @langs; }
    for my $k (@all) { push @w, [split / /, $k] if $left{$k}; }
    return @w;
}
sub atom { my $s = shift; return $s if $s =~ /^[a-z][A-Za-z0-9_]*$/; $s =~ s/(['\\])/\\$1/g; return "'$s'"; }
sub key { my $k = shift; return 'g' if $k eq 'g'; return 'b(' . atom(substr($k, 2)) . ')'; }

my $version = `$clang --version`; $version =~ s/\n.*//s;
print "%% ccl_attrs.pl -- clang's attribute names, generated by module/gen-attrs.pl from $version: not edited by hand.\n";
print "%% ccl_attr_name_row(I, Ns): every spelling of every attribute in clang's own order, the candidates of its nearest name,\n";
print "%% sixty a row in the rows' order (a clause of them all is past the store's page);\n";
print "%% ccl_attr_scopes(Ss): the scopes that it corrects a scope to; ccl_attr_known(Name, Key, Lang, Arch): no `unknown\n";
print "%% attribute' is said of Name under Key -- g, GNU's syntax, or b(Scope), the brackets' with a scope or '' --; and\n";
print "%% ccl_attr_has(Name, Key, Lang, Arch): clang may suggest Name there. Lang is c, cpp or any, Arch x86_64, aarch64 or any.\n";
print "%% ccl_attr_ignored(Name, Lang, Arch): `'Name' attribute ignored' on every subject, an attribute of another language;\n";
print "%% ccl_attr_on(Name, Subject, Lang, Arch, Words): before Subject -- object, a file's, or function -- clang says `'Name' Words'.\n";
for (my $i = 0; $i < @$names; $i += 60) { my $j = $i + 59; $j = $#$names if $j > $#$names; print "ccl_attr_name_row(" . ($i / 60) . ", [" . join(', ', map { atom($_) } @$names[$i .. $j]) . "]).\n"; }
print "ccl_attr_scopes([" . join(', ', map { atom($_) } @$scopes) . "]).\n";
for my $k (sort keys %known) { my ($n, $key) = split /\t/, $k; for my $w (where($known{$k}, 1)) { print "ccl_attr_known(" . atom($n) . ", " . key($key) . ", $w->[0], $w->[1]).\n"; } }
for my $k (sort keys %has) { my ($n, $key) = split /\t/, $k; for my $w (where($has{$k}, 1)) { print "ccl_attr_has(" . atom($n) . ", " . key($key) . ", $w->[0], $w->[1]).\n"; } }
for my $n (sort keys %ignored) { for my $w (where($ignored{$n}, 1)) { print "ccl_attr_ignored(" . atom($n) . ", $w->[0], $w->[1]).\n"; } }
for my $k (sort keys %on) { my ($n, $sub, $words) = split /\t/, $k; for my $w (where($on{$k}, 1)) { print "ccl_attr_on(" . atom($n) . ", $sub, $w->[0], $w->[1], " . atom($words) . ").\n"; } }
