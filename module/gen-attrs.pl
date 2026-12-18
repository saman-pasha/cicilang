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

# CLANG DIES ON SOME OF THESE LINES (clang 23: `__attribute__((swift_attr))' before `int *k();', `swift_async_error' and
# `swift_error' with an argument): the lines after such a one had no answer, and 1.6.167's table held no word of a subject
# for a name after `swift_async_error'. ask_lines asks again from the line after the one that the stack dump names and
# tells that line `crash'; a death that names no line stops the generator.
sub ask_lines {
    my ($args, $lines, $suffix, $cols) = @_;
    my %out; my $from = 0; my $f = "$base.$suffix";
    while ($from < @$lines) {
        open(my $o, '>', $f) or die "gen-attrs: $f: $!\n"; print $o join("\n", @$lines[$from .. $#$lines]), "\n"; close $o;
        my $r = `$clang @$args $f 2>&1 >/dev/null`; my $crash;
        for my $l (split /\n/, $r) {
            if ($l =~ /^[^:]*:(\d+):(\d+): (warning|error|note): (.*)$/) { push @{$out{$from + $1 - 1}}, ($cols ? "$2:" : '') . "$3: $4"; next; }
            $crash //= $from + $1 - 1 if $l =~ /^\d+\.\s+\Q$f\E:(\d+):\d+: /;
        }
        if (!defined $crash) { die "gen-attrs: clang died and named no line\n" if $r =~ /Stack dump|PLEASE submit a bug report/; last; }
        $out{$crash} = ['crash']; $from = $crash + 1;
    }
    unlink $f; return \%out;
}
sub plain { my $w = shift; return [grep { !/^note: / } @{$w // []}]; }

my (%known, %has, %ignored, %ignbut, %on, %args, %pairs, %gcc, %mode, %msg, @msgs);
sub msg_id { my $t = shift; $msg{$t} //= do { push @msgs, $t; scalar(@msgs) }; return $msg{$t}; }
# the forms of an attribute's arguments: none, an empty list, one, two and three whole numbers, one, two and three strings,
# a string and a number, a number and a string
my @aforms = (['b', ''], ['e', '()'], ['1', '(1)'], ['2', '(1, 2)'], ['3', '(1, 2, 3)'], ['s', '("s")'], ['ss', '("s", "t")'], ['sss', '("s", "t", "u")'], ['sn', '("s", 1)'], ['ns', '(1, "s")']);
# the words of an argument list that the table takes: a count's, a kind's and a subject's
sub arg_word {
    my ($w, $sub) = @_;
    return 1 if $w =~ /^error: '%N' attribute takes (no arguments|one argument|at least \d+ arguments?|no more than \d+ arguments?)$/;
    return 1 if $w =~ /^error: '%N' attribute requires exactly \d+ arguments$/;
    return 1 if $w =~ /^error: expected string literal as argument of '%N' attribute$/;
    return 1 if $w =~ /^error: '%N' attribute requires an integer constant$/;
    if ($w =~ /^(?:error|warning): '%N' (attribute only applies to [^;'\n]*?|calling convention is not supported for this target)(?: \[-Wignored-attributes\])?$/) {
        my $words = $1;
        return 0 if $sub eq 'function' && $words =~ /function|routine|return|parameter|argument/ && $words !~ /^attribute only applies to parameters$/;
        return 0 if $sub eq 'object' && $words =~ /calling|pointer|variable|type/ && $words !~ /^attribute only applies to local variables$/ && $words !~ /typedefs/ && $words !~ /^attribute only applies to functions$/;
        return 0 if $sub !~ /^(object|function)$/ && $words =~ /calling|pointer|type/ && $words !~ /typedefs/;
        return 1;
    }
    return 0;
}
my %sforms = (
    object   => ['<A> int k<N>;', 'int <A> k<N>;', 'int k<N> <A>;', '<A> extern const char *k<N>;', '<A> unsigned k<N>[2];', 'static double k<N> <A> = 1;',
                 'static const char * <A> k<N> = 0;', 'unsigned k<N>[2] <A>;', 'typedef int t<N>; <A> t<N> k<N>;', 'struct s<N> { int m; }; struct s<N> k<N> <A>;',
                 'typedef char *t<N>; t<N> <A> k<N>;'],
    function => ['<A> void k<N>(void);', 'void <A> k<N>(void);', 'void k<N>(void) <A>;', '<A> int k<N>(int a) { return a; }', '<A> static int *k<N>(int a, char *b);',
                 'int * <A> k<N>();', 'static inline int k<N>(void) <A>;', 'typedef int t<N>; <A> t<N> k<N>(void);', 'struct s<N> { int m; }; struct s<N> *k<N>(void) <A>;'],
    # the subjects that 1.6.169 adds: a block's object of automatic storage, a parameter, a member that is no bit-field, a
    # typedef, a record at its key and after its body, an enumeration, an enumerator and a label
    local    => ['void k<N>(void) { <A> int v; }', 'void k<N>(void) { int <A> v; }', 'void k<N>(void) { int v <A>; }', 'void k<N>(void) { <A> const char *v = 0; }',
                 'void k<N>(void) { unsigned v[2] <A>; }', 'int k<N>(int a) { if (a) { <A> double v = 1; } return a; }', 'void k<N>(void) { for (;;) { char * <A> v; } }',
                 'typedef int t<N>; void k<N>(void) { <A> t<N> v; }'],
    param    => ['void k<N>(<A> int p);', 'void k<N>(int <A> p);', 'void k<N>(int p <A>);', 'void k<N>(int a, <A> const char *p) { }', 'static int k<N>(char *p <A>, int b);',
                 'void k<N>(int a, unsigned p[2] <A>);', 'int k<N>(double <A> p) { return 0; }', 'typedef int t<N>; void k<N>(t<N> p <A>);', 'void k<N>(int <A>);', 'void k<N>(<A> int, char *b);'],
    member   => ['struct k<N> { <A> int m; };', 'struct k<N> { int <A> m; };', 'struct k<N> { int m <A>; };', 'struct k<N> { int a; <A> const char *m; };',
                 'union k<N> { unsigned m[2] <A>; int b; };', 'struct k<N> { int a; double m <A>; int c; };', 'struct k<N> { char * <A> m; };', 'typedef int t<N>; struct k<N> { t<N> m <A>; };'],
    typedef  => ['typedef <A> int k<N>;', '<A> typedef int k<N>;', 'typedef int k<N> <A>;', 'typedef int <A> k<N>;', 'typedef const char * <A> k<N>;', 'typedef unsigned k<N>[2] <A>;',
                 'typedef double k<N> <A>;', 'void k<N>(void) { typedef int v <A>; }'],
    record   => ['struct <A> k<N> { int m; };', 'struct k<N> { int m; } <A>;', 'union <A> k<N> { int m; char c; };', 'struct <A> k<N> { char *a; double b; };',
                 'union k<N> { int m; char c; } <A>;'],
    enum     => ['enum <A> k<N> { a<N> };', 'enum k<N> { a<N> } <A>;', 'enum <A> k<N> { a<N> = 1, b<N> };'],
    enumerator => ['enum k<N> { a<N> <A> };', 'enum k<N> { a<N> <A> = 3, b<N> };', 'enum k<N> { c<N>, a<N> <A> };'],
    label    => ['void k<N>(void) { l: <A>; }', 'int k<N>(int a) { if (a) goto l; l: <A>; return a; }', 'void k<N>(void) { { m: <A>; } }',
                 'void k<N>(void) { <A> l: ; }', 'int k<N>(int a) { <A> l: a++; return a; }'],
    # ... a bit-field, and a block's object of static storage
    bitfield => ['struct k<N> { int m : 3 <A>; };', 'struct k<N> { <A> int m : 3; };', 'struct k<N> { int a; unsigned <A> m : 2; int c; };',
                 'union k<N> { unsigned char m : 1 <A>; int b; };'],
    slocal   => ['void k<N>(void) { static int v <A>; }', 'void k<N>(void) { <A> static int v; }', 'void k<N>(void) { static const char * <A> v = 0; }',
                 'int k<N>(int a) { if (a) { static double v <A> = 1; } return a; }', 'void k<N>(void) { static <A> unsigned v[2]; }'],
);
# ... and in C++ a namespace's and a linkage specification's
my %cppforms = (
    object   => ['namespace n<N> { <A> int k<N>; }', 'extern "C" { int k<N> <A>; }', 'namespace n<N> { namespace { static double k<N> <A> = 1; } }'],
    function => ['namespace n<N> { <A> void k<N>(void); }', 'extern "C" { void k<N>(void) <A>; }', 'namespace n<N> { namespace { <A> int k<N>(int a) { return a; } } }'],
);
# WHEN A WORD IS SAID (1.6.169): a list before two declarators is each one's, and clang says a declaration attribute's word of
# each and a type attribute's once; a type attribute's word comes before every declaration attribute's of its declaration.
# `order' has the name after `cold' (`common' before a function), whose word of the subject is known: the name's words before
# it are the type's. `two' has two declarators.
my %mforms = (
    object   => { order => '__attribute__((cold, <X>)) int k<N>;', mark => "warning: 'cold' attribute only applies to functions [-Wignored-attributes]", two => '<A> int k<N>, j<N>;' },
    local    => { order => 'void k<N>(void) { __attribute__((cold, <X>)) int v; }', mark => "warning: 'cold' attribute only applies to functions [-Wignored-attributes]", two => 'void k<N>(void) { <A> int v, w; }' },
    member   => { order => 'struct k<N> { __attribute__((cold, <X>)) int m; };', mark => "warning: 'cold' attribute only applies to functions [-Wignored-attributes]", two => 'struct k<N> { <A> int m, n; };' },
    typedef  => { order => 'typedef __attribute__((cold, <X>)) int k<N>;', mark => "warning: 'cold' attribute only applies to functions [-Wignored-attributes]", two => 'typedef <A> int k<N>, j<N>;' },
    param    => { order => 'void k<N>(__attribute__((cold, <X>)) int p);', mark => "warning: 'cold' attribute only applies to functions [-Wignored-attributes]" },
    function => { order => '__attribute__((common, <X>)) void k<N>(void);', mark => "warning: 'common' attribute only applies to variables [-Wignored-attributes]" },
);
my %pforms = (
    function => ['__attribute__((<A>, <B>)) void k<N>(void);', '__attribute__((<A>)) __attribute__((<B>)) void k<N>(void);', '__attribute__((<A>)) void k<N>(void) __attribute__((<B>));',
                 'void k<N>(void) __attribute__((<A>, <B>));', '__attribute__((<A>, <B>)) int k<N>(int a) { return a; }'],
    object   => ['__attribute__((<A>, <B>)) int k<N>;', '__attribute__((<A>)) __attribute__((<B>)) int k<N>;', '__attribute__((<A>)) int k<N> __attribute__((<B>));', 'int k<N> __attribute__((<A>, <B>));',
                 'static int k<N> __attribute__((<A>, <B>)) = 1;'],
);
for my $ar (@archs) {
    my ($arch, $triple) = @$ar;
    for my $lg (@langs) {
        my ($lang, $std, $suffix) = @$lg; my @sy = ('-target', $triple, $std, '-fsyntax-only', '-ferror-limit=0');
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
            my (@at, @lines);
            for my $n (@ident) { for my $key (@keys) { push @at, [$key, $n]; push @lines, written($key, $n) . ($subject ? ' void k' . scalar(@at) . "(void);" : ' int k' . scalar(@at) . ";"); } }
            my $got = ask_lines(\@sy, \@lines, $suffix, 0);
            for my $i (0 .. $#at) { my ($key, $n) = @{$at[$i]}; next if normal($key, $n) || grep { /^warning: unknown attribute / } @{$got->{$i} // []}; $known{"$n\t$key"}{"$lang $arch"} = 1; }
        }
        # the two words that no subject changes, in GNU's syntax
        my @forms = ('<A> int k<N>;', '<A> void k<N>(void);', 'void k<N>(void) { <A> int v = 0; (void)v; }', 'void k<N>(<A> int p);', 'struct k<N> { <A> int m; };', 'typedef <A> int k<N>;');
        my %said;
        for my $fi (0 .. $#forms) {
            my (@at, @lines);
            for my $n (@ident) { next if normal('g', $n); push @at, $n; my $line = $forms[$fi]; my $k = scalar(@at); $line =~ s/<A>/__attribute__(($n))/; $line =~ s/<N>/$k/g; push @lines, $line; }
            my $got = ask_lines(\@sy, \@lines, $suffix, 0);
            for my $i (0 .. $#at) { $said{$at[$i]}[$fi] = plain($got->{$i})->[0] // ''; }
        }
        for my $n (keys %said) {
            my @w = @{$said{$n}};
            $ignored{$n}{"$lang $arch"} = 1 if !grep { $_ ne "warning: '$n' attribute ignored [-Wignored-attributes]" } @w;
        }
        # ... but for the forms of arguments with which a subject says another word: `counted_by()' in C++ is clang's
        # `argument required after attribute'
        {   my @ign = grep { $ignored{$_}{"$lang $arch"} } sort keys %said; my %bad;
            for my $fi (0 .. $#forms) {
                my (@at, @lines);
                for my $n (@ign) { for my $af (@aforms) { next if $af->[0] eq 'b'; push @at, [$n, $af->[0]]; my $line = $forms[$fi]; my $k = scalar(@at); $line =~ s/<A>/__attribute__(($n$af->[1]))/; $line =~ s/<N>/$k/g; push @lines, $line; } }
                next unless @lines; my $got = ask_lines(\@sy, \@lines, $suffix, 0);
                for my $i (0 .. $#at) { my ($n, $a) = @{$at[$i]}; my @w = @{$got->{$i} // []}; $bad{"$n\t$a"} = 1 unless @w == 1 && $w[0] eq "warning: '$n' attribute ignored [-Wignored-attributes]"; }
            }
            $ignbut{$_}{"$lang $arch"} = 1 for keys %bad;
        }
        # the names that GCC knows: clang says `GCC does not allow 'N' attribute in this position on a function definition'
        # of each in a list after a definition's parameters (its ParsedAttr::isKnownToGCC), and of no other
        {   my @gforms = ('int k<N>(int a) <A> { return a; }', 'static void k<N>(void) <A> { }'); my %gsaid;
            for my $fi (0 .. $#gforms) {
                my (@at, @lines);
                for my $n (@ident) { next if normal('g', $n); push @at, $n; my $line = $gforms[$fi]; my $k = scalar(@at); $line =~ s/<A>/__attribute__(($n))/; $line =~ s/<N>/$k/g; push @lines, $line; }
                my $got = ask_lines(\@sy, \@lines, $suffix, 0);
                for my $i (0 .. $#at) { my $n = $at[$i]; $gsaid{$n}++ if grep { $_ eq "warning: GCC does not allow '$n' attribute in this position on a function definition [-Wgcc-compat]" } @{$got->{$i} // []}; }
            }
            for my $n (keys %gsaid) { $gcc{$n}{"$lang $arch"} = 1 if $gsaid{$n} == @gforms; }
        }
        # the words that a file's object and a function give, one and the same in every form of the subject: of the name
        # alone, and of the name with each form of arguments
        my %bare_ok;
        for my $sub (sort keys %sforms) {
            my (%words, %full);
            for my $form (@{$sforms{$sub}}, ($lang eq 'cpp' ? @{$cppforms{$sub} // []} : ())) {
                my (@at, @lines);
                for my $n (@ident) { next if normal('g', $n); for my $af (@aforms) {
                    push @at, [$n, $af->[0]]; my $line = $form; my $k = scalar(@at); $line =~ s/<A>/__attribute__(($n$af->[1]))/; $line =~ s/<N>/$k/g; push @lines, $line; } }
                my $got = ask_lines(\@sy, \@lines, $suffix, 0);
                for my $i (0 .. $#at) { my ($n, $a) = @{$at[$i]}; push @{$full{"$n\t$a"}}, join("\n", @{$got->{$i} // []}); push @{$words{$n}}, join("\n", @{plain($got->{$i})}) if $a eq 'b'; }
            }
            for my $n (keys %words) {
                my @w = @{$words{$n}}; next if grep { $_ ne $w[0] } @w;
                $bare_ok{$sub}{$n} = 1 if $w[0] eq '' && !grep { $_ ne '' } @{$full{"$n\tb"}};
                next unless $w[0] =~ /^warning: '\Q$n\E' (attribute only applies to [^;'\n]*|calling convention is not supported for this target) \[-Wignored-attributes\]$/;
                my $words = $1; next if $sub eq 'function' && $words =~ /function|routine|return|parameter|argument/ && $words !~ /^attribute only applies to parameters$/;
                next if $sub eq 'object' && $words =~ /calling|pointer|variable|type/ && $words !~ /^attribute only applies to local variables$/ && $words !~ /typedefs/;
                next if $sub !~ /^(object|function)$/ && $words =~ /calling|pointer|type/ && $words !~ /typedefs/;   # a word that the subject's type may change
                $on{"$n\t$sub\t$words"}{"$lang $arch"} = 1;
            }
            if (my $mf = $mforms{$sub}) {
                my (@at, @ol, @tl);
                for my $k (sort keys %full) {
                    my ($n, $a) = split /\t/, $k; my @w = @{$full{$k}}; next if $w[0] eq '' || $w[0] =~ /^crash$/m || grep { $_ ne $w[0] } @w;
                    next if $n eq 'cold' || $n eq 'common' || $n eq 'hot'; my ($af) = grep { $_->[0] eq $a } @aforms;
                    push @at, [$n, $a, $w[0]]; my $kk = scalar(@at);
                    my $o = $mf->{order}; $o =~ s/<X>/$n$af->[1]/; $o =~ s/<N>/$kk/g; push @ol, $o;
                    if ($mf->{two}) { my $t2 = $mf->{two}; $t2 =~ s/<A>/__attribute__(($n$af->[1]))/; $t2 =~ s/<N>/$kk/g; push @tl, $t2; }
                }
                my $og = ask_lines(\@sy, \@ol, $suffix, 0); my $tg = $mf->{two} ? ask_lines(\@sy, \@tl, $suffix, 0) : {};
                for my $i (0 .. $#at) {
                    my ($n, $a, $w) = @{$at[$i]}; next if $w !~ /\n/ && $w =~ /^error: expected string literal as argument of /;   # the parse's own word
                    my $o = join("\n", @{$og->{$i} // []}); my $when = $o eq "$w\n$mf->{mark}" ? 'early' : $o eq "$mf->{mark}\n$w" ? 'late' : 'odd';
                    my $many = 'each';
                    if ($mf->{two}) { my $t2 = join("\n", @{$tg->{$i} // []}); $many = $t2 eq "$w\n$w" ? 'each' : $t2 eq $w ? 'once' : 'odd'; }
                    my $m = ($when eq 'odd' || $many eq 'odd') ? 'odd' : $when eq 'late' ? ($many eq 'each' ? '' : 'odd') : ($many eq 'once' ? 'type' : 'types');
                    $mode{"$n\t$sub\t$a\t$m"}{"$lang $arch"} = 1 if $m ne '';
                }
            }
            for my $k (keys %full) {
                my ($n, $a) = split /\t/, $k; my @w = @{$full{$k}}; next if $w[0] eq '' || $w[0] =~ /^crash$/m || grep { $_ ne $w[0] } @w;
                my @ws = map { my $x = $_; $x =~ s/'\Q$n\E'/'%N'/g; $x } split /\n/, $w[0];
                next if grep { !arg_word($_, $sub) } @ws; next if $a eq 'b' && grep { !/^error: / } @ws;
                $args{"$n\t$sub\t$a\t" . join(' ', map { msg_id($_) } @ws)}{"$lang $arch"} = 1;
            }
        }
        # two attributes on one declaration, each alone taken with no word: the words of the ordered pair, the same in each
        # form of the two lists, and which of the two each word stands at
        for my $sub (sort keys %pforms) {
            my @ok = grep { $bare_ok{$sub}{$_} } @ident; my (%pw, %at0, %und);
            {   # the two as `__a__' and `__b__': which of them a word names as it is written
                my (@at, @lines);
                for my $a (@ok) { for my $b (@ok) { next if $a eq $b; push @at, [$a, $b]; my $line = $pforms{$sub}[0]; my $k = scalar(@at); $line =~ s/<A>/__${a}__/; $line =~ s/<B>/__${b}__/; $line =~ s/<N>/$k/g; push @lines, $line; } }
                my $got = ask_lines(\@sy, \@lines, $suffix, 0);
                for my $i (0 .. $#at) { my ($a, $b) = @{$at[$i]}; $und{"$a\t$b"} = $got->{$i} if $got->{$i}; }
            }
            for my $fi (0 .. $#{$pforms{$sub}}) {
                my (@at, @lines);
                for my $a (@ok) { for my $b (@ok) { next if $a eq $b; push @at, [$a, $b]; my $line = $pforms{$sub}[$fi]; my $k = scalar(@at); $line =~ s/<A>/$a/; $line =~ s/<B>/$b/; $line =~ s/<N>/$k/g; push @lines, $line; } }
                my $got = ask_lines(\@sy, \@lines, $suffix, 1);
                for my $i (0 .. $#at) {
                    my ($a, $b) = @{$at[$i]}; my @w = @{$got->{$i} // []}; next unless @w || $pw{"$a\t$b"};
                    $pw{"$a\t$b"}[$fi] = join("\n", map { my $x = $_; $x =~ s/^\d+://; $x } @w);
                    $at0{"$a\t$b"} = [map { /^(\d+):/; $1 == 16 ? 'a' : $1 == 16 + length($a) + 2 ? 'b' : '?' } @w] if $fi == 0;
                }
            }
            for my $k (keys %pw) {
                my ($a, $b) = split /\t/, $k; my @w = map { $_ // '' } @{$pw{$k}}[0 .. $#{$pforms{$sub}}]; next if $w[0] eq '' || $w[0] =~ /^crash$/m || grep { $_ ne $w[0] } @w;
                my @ws = split /\n/, $w[0]; my @at = @{$at0{$k} // []}; next if @at != @ws || grep { $_ eq '?' } @at;
                my @items; my @u = @{$und{$k} // []}; next if @u != @ws;
                for my $i (0 .. $#ws) {
                    my $x = $ws[$i]; my $mb = $u[$i] =~ /'__\Q$b\E__'/ ? '%b' : '%B'; my $ma = $u[$i] =~ /'__\Q$a\E__'/ ? '%a' : '%A';
                    (my $back = $u[$i]) =~ s/'__(\Q$a\E|\Q$b\E)__'/'$1'/g; next if $back ne $ws[$i];   # the same word but for the spelling
                    $x =~ s/'\Q$b\E'/'$mb'/g; $x =~ s/'\Q$a\E'/'$ma'/g;
                    last unless $x =~ /^(error|warning|note): (.*?)( \[-W[a-z-]+\])?$/; my ($lv, $text, $fl) = ($1, $2, $3 // '');
                    last unless $text =~ /^'%[AaBb]' and '%[AaBb]' attributes are not compatible$|^conflicting attribute is here$|^[a-z_0-9]+ and [a-z_0-9]+ attributes are not compatible$|^'%[AaBb]' attribute ignored$/;
                    push @items, "p($lv, $at[$i], " . atom($text) . ", " . atom($fl) . ")";
                }
                next if @items != @ws;
                $pairs{"$a\t$b\t$sub\t" . join(', ', @items)}{"$lang $arch"} = 1;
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
print "%% ccl_attr_ignored_but(Name, Forms, Lang, Arch): but with these forms of arguments, of which a subject says another word;\n";
print "%% ccl_attr_on(Name, Subject, Lang, Arch, Words): before Subject -- object, a file's, function, local, a block's object of\n";
print "%% automatic storage, param, member, typedef, record, enum, enumerator or label -- clang says `'Name' Words';\n";
print "%% ccl_attr_gcc(Name, Lang, Arch): GCC knows Name, and clang says so of a list after a definition's parameters;\n";
print "%% ccl_attr_msg(Id, Level, Before, After, Flag), a word of an attribute's arguments around the name;\n";
print "%% ccl_attr_args(Name, Subject, Forms, Lang, Arch, Ids): the words of Name before Subject with each of the forms of arguments;\n";
print "%% ccl_attr_mode(Name, Subject, Forms, Lang, Arch, Mode): when the words of Name with these forms are said -- type, before the\n";
print "%% declaration attributes' words and once for all the declarators; types, before them and of each declarator; odd, in an order\n";
print "%% or a number that the probes did not settle; no row, with the declaration attributes' and of each declarator;\n";
print "%% ccl_attr_pair(A, B, Subject, Lang, Arch, Words): the words of B after A on one declaration, p(Level, At, Text, Flag).\n";
for (my $i = 0; $i < @$names; $i += 60) { my $j = $i + 59; $j = $#$names if $j > $#$names; print "ccl_attr_name_row(" . ($i / 60) . ", [" . join(', ', map { atom($_) } @$names[$i .. $j]) . "]).\n"; }
print "ccl_attr_scopes([" . join(', ', map { atom($_) } @$scopes) . "]).\n";
for my $k (sort keys %known) { my ($n, $key) = split /\t/, $k; for my $w (where($known{$k}, 1)) { print "ccl_attr_known(" . atom($n) . ", " . key($key) . ", $w->[0], $w->[1]).\n"; } }
for my $k (sort keys %has) { my ($n, $key) = split /\t/, $k; for my $w (where($has{$k}, 1)) { print "ccl_attr_has(" . atom($n) . ", " . key($key) . ", $w->[0], $w->[1]).\n"; } }
for my $n (sort keys %ignored) { for my $w (where($ignored{$n}, 1)) { print "ccl_attr_ignored(" . atom($n) . ", $w->[0], $w->[1]).\n"; } }
{ my %rows;
  for my $k (sort keys %ignbut) { my ($n, $a) = split /\t/, $k; for my $w (where($ignbut{$k}, 1)) { push @{$rows{"$n\t$w->[0]\t$w->[1]"}}, ($a =~ /^\d$/ ? "n($a)" : $a); } }
  for my $k (sort keys %rows) { my ($n, $l, $ar) = split /\t/, $k; print "ccl_attr_ignored_but(" . atom($n) . ", [" . join(', ', @{$rows{$k}}) . "], $l, $ar).\n"; } }
for my $k (sort keys %on) { my ($n, $sub, $words) = split /\t/, $k; for my $w (where($on{$k}, 1)) { print "ccl_attr_on(" . atom($n) . ", $sub, $w->[0], $w->[1], " . atom($words) . ").\n"; } }
for my $n (sort keys %gcc) { for my $w (where($gcc{$n}, 1)) { print "ccl_attr_gcc(" . atom($n) . ", $w->[0], $w->[1]).\n"; } }
for my $i (0 .. $#msgs) { my $m = $msgs[$i]; $m =~ /^(error|warning): (.*?)'%N'(.*?)( \[-W[a-z-]+\])?$/ or die "gen-attrs: $m\n"; print "ccl_attr_msg(" . ($i + 1) . ", $1, " . atom($2) . ", " . atom($3) . ", " . atom($4 // '') . ").\n"; }
{ my %rows;   # the forms of one name, subject and words together, a row a language and a machine
  for my $k (sort keys %args) { my ($n, $sub, $a, $ids) = split /\t/, $k; for my $w (where($args{$k}, 1)) { push @{$rows{"$n\t$sub\t$ids\t$w->[0]\t$w->[1]"}}, ($a =~ /^\d$/ ? "n($a)" : $a); } }
  for my $k (sort keys %rows) { my ($n, $sub, $ids, $l, $ar) = split /\t/, $k; $ids =~ s/ /, /g; print "ccl_attr_args(" . atom($n) . ", $sub, [" . join(', ', @{$rows{$k}}) . "], $l, $ar, [$ids]).\n"; } }
{ my %rows;
  for my $k (sort keys %mode) { my ($n, $sub, $a, $m) = split /\t/, $k; for my $w (where($mode{$k}, 1)) { push @{$rows{"$n\t$sub\t$m\t$w->[0]\t$w->[1]"}}, ($a =~ /^\d$/ ? "n($a)" : $a); } }
  for my $k (sort keys %rows) { my ($n, $sub, $m, $l, $ar) = split /\t/, $k; print "ccl_attr_mode(" . atom($n) . ", $sub, [" . join(', ', @{$rows{$k}}) . "], $l, $ar, $m).\n"; } }
for my $k (sort keys %pairs) { my ($a, $b, $sub, $items) = split /\t/, $k; for my $w (where($pairs{$k}, 1)) { print "ccl_attr_pair(" . atom($a) . ", " . atom($b) . ", $sub, $w->[0], $w->[1], [$items]).\n"; } }
