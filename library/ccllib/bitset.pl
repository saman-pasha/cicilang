%% ccllib's <bitset.pl> (0.286; CCLLIB.md's phase 1a): std::bitset for cicilang's C, and for cicilang++ beside libc++'s.
%%
%%   #include <bitset.pl>
%%   bitset<12> a;                  no bit is set: an instance's object is born zero (0.285)
%%   bitset<12> b = 0x0f0;          of a number, cut to its 12 bits; bitset<12> c = "1010"; of a text of 0 and 1
%%   set(a, 3);  a[5] = 1;  if (a[3] && test(a, 5)) flip(a, 3);  n = count(a);
%%   d := a & ~b | c << 2;  a ^= b;  a >>= 1;  if (a == d) reset(a);
%%
%% type_bitset/3 gives the instance's type, `bitset_12', a struct of words of 64 bits: a value with no heap and no drop,
%% so `b := a' and `f(a)' copy, as std::bitset's do. fn_bitset/3 gives ONE function of the instance at its first use,
%% a call's or an operator's. The names are std::bitset's. What differs from C++:
%%   test(b, i), b[i], b[i] = x, set(b, i), reset(b, i) and flip(b, i) stop the program (abort) at a place past the
%%     last bit, where C++'s test, set, reset and flip throw and its [] is undefined;
%%   b[i] is a bit's VALUE, the int 0 or 1, and b[i] = x writes the bit (0.284); a bit has no place of its own, where
%%     C++'s b[i] is a reference to it: `b[i] |= x' and `&b[i]' are refused by name -- flip(b, i) and set(b, i, x) are
%%     the calls --, and `~b[i]' is the other bit, as C++'s is (1.6.214);
%%   set, reset and flip give the set of bits, so that calls chain, as C++'s do (1.6.214);
%%   set_text(b, s, pos, n, zero, one) makes b of a part of a text and of two characters, in its five counts, and in C++ `bitset<8>(s, 2)'
%%     too, where C++ has constructors (1.6.214);
%%   bitset<12> c = "1010" reads its text as C++'s constructor does -- the LAST character is the bit 0, the first 12
%%     characters are taken -- and stops the program at a character that is no 0 and no 1, where C++ throws;
%%   to_ulong(b) and to_ullong(b) stop the program where a bit past the result's width is set, where C++'s throw;
%%   to_string(b), hash(b) and `out << b' are there since 1.6.130, `in >> b' since 1.6.132; a list literal makes no bitset;
%%   the operators take their operands by value: `a & b | c' chains, and an operand of 1000 bits is 125 bytes copied.
%%     `a &= b' changes a in its place. Both operands are sets of one count; a number is the right operand of `==',
%%     `!=', `&=', `|=' and `^=' since 1.6.132, the set that it makes, as C++'s member operators take it through the
%%     constructor -- `b & 5', `b | 5' and `b ^ 5', which C++ refuses too, are refused by name (`no conversion from
%%     'int' to 'bitset_12''), and so is a set of another count; `bitset<12> five = 5;' makes the set first.
:- ensure_loaded(library(ccllib/ccllib)).
%% A BIT HAS NO PLACE (1.6.135): the fact below names b[i] a bit's value, so the reader refuses `b[i] |= x' by name where a
%% type macro's compound assignment of an element is the call of its _set_item (1.6.132, ccl_item_bit/1)
item_bit_bitset.
type_bitset([int(K)], base([], [typedef(N)]), Items) :- integer(K), !,
    ( K >= 1 -> true ; ccl_macro_error('a bitset has one bit at least') ),
    ccllib_bitset_holes(K, N, Hs), ccl_c_items("typedef struct @N { unsigned long long w[@w]; } @N;", Hs, Items).
type_bitset(_, _, _) :- ccl_macro_error('a bitset takes the count of its bits, a number').
%% to_string(b) (1.6.130): the bits as a string of ccllib's, the bit 0 its last character, as C++'s; its text names the
%% string's instance, which <string.pl> makes, so a unit with none is told so by name
fn_bitset(to_string, [int(K)], Items) :- integer(K), !,
    (   ccllib_instance(basic_string_char, basic_string, _) -> true
    ;   ccl_macro_error('a bitset''s to_string gives a string: include <string.pl> before the call') ),
    ccllib_bitset_holes(K, _, Hs),
    ccl_c_items("basic_string_char @{N}_to_string(const @N *v) {
    basic_string_char r = {0};
    for (size_t i = @k; i > 0; i--) basic_string_char_push(&r, (v->w[(i - 1) / 64] >> ((i - 1) % 64) & 1) ? '1' : '0');
    return r;
}", Hs, Items).
%% A NUMBER AS THE RIGHT OPERAND OF `==', `!=', `&=', `|=' AND `^=' (1.6.132): the set that the number makes, as C++'s member
%% operators take it through the constructor that is not explicit; the function is named with the number's type's word, `b == 5'
%% asks `_eq_int'. `b & 5', whose operator is no member in C++, stays refused, as C++ refuses it
fn_bitset(Name, [int(K)], Items) :- integer(K), ccllib_bitset_num_fn(Name, Text), !, ccllib_bitset_holes(K, _, Hs), ccl_c_items(Text, Hs, Items).
%% ... AND A SET OF A STRING (1.6.214): of its characters whole, `bitset<8> b = s;', where C++ writes `b(s)'
fn_bitset(Name, [int(K)], Items) :- integer(K), ccllib_bitset_string_fn(Name, Text), ccllib_instance(basic_string_char, basic_string, _), !, ccllib_bitset_holes(K, _, Hs), ccl_c_items(Text, Hs, Items).
fn_bitset(Name, [int(K)], Items) :-
    integer(K), ccllib_bitset_fn(Name, Text), ccllib_bitset_holes(K, _, Hs), ccl_c_items(Text, Hs, Items).
ccllib_bitset_num_fn(Name, Text) :- atom(Name), member(Op-Form, [eq-rel, and_assign-asg, or_assign-asg, xor_assign-asg]),
    atom_concat(Op, '_', P), atom_concat(P, W, Name), ccllib_bitset_num_word(W, CT), !,
    (   Form == rel -> atomic_list_concat(['int @{N}_', Name, '(@N a, ', CT, ' x) { return @{N}_eq(a, @{N}_of((unsigned long long)x)); }'], Text)
    ;   atomic_list_concat(['void @{N}_', Name, '(@N *a, ', CT, ' x) { @{N}_', Op, '(a, @{N}_of((unsigned long long)x)); }'], Text) ).
ccllib_bitset_num_word(int, int).              ccllib_bitset_num_word(uint, unsigned).            ccllib_bitset_num_word(long, long).
ccllib_bitset_num_word(ulong, 'unsigned long').  ccllib_bitset_num_word(llong, 'long long').      ccllib_bitset_num_word(ullong, 'unsigned long long').
ccllib_bitset_num_word(short, short).          ccllib_bitset_num_word(ushort, 'unsigned short').  ccllib_bitset_num_word(char, char).
ccllib_bitset_num_word(schar, 'signed char').  ccllib_bitset_num_word(uchar, 'unsigned char').    ccllib_bitset_num_word(bool, '_Bool').
ccllib_bitset_string_fn(of_basic_string_char, "@N @{N}_of_basic_string_char(const basic_string_char *s) { return @{N}__part(basic_string_char_c_str(s), s->len, '0', '1'); }").
ccllib_bitset_string_fn(of2_basic_string_char, "@N @{N}_of2_basic_string_char(const basic_string_char *s, size_t pos) { return @{N}_of5_basic_string_char(s, pos, (size_t)-1, '0', '1'); }").
ccllib_bitset_string_fn(of3_basic_string_char, "@N @{N}_of3_basic_string_char(const basic_string_char *s, size_t pos, size_t n) { return @{N}_of5_basic_string_char(s, pos, n, '0', '1'); }").
ccllib_bitset_string_fn(of5_basic_string_char, "@N @{N}_of5_basic_string_char(const basic_string_char *s, size_t pos, size_t n, char zero, char one) {
    if (pos > s->len) abort();
    size_t m = s->len - pos;
    return @{N}__part(basic_string_char_c_str(s) + pos, n < m ? n : m, zero, one);
}").
ccllib_bitset_string_fn(set_text2_basic_string_char, "@N *@{N}_set_text2_basic_string_char(@N *v, const basic_string_char *s) tie v { *v = @{N}_of_basic_string_char(s); return v; }").
ccllib_bitset_string_fn(set_text3_basic_string_char, "@N *@{N}_set_text3_basic_string_char(@N *v, const basic_string_char *s, size_t pos) tie v { *v = @{N}_of2_basic_string_char(s, pos); return v; }").
ccllib_bitset_string_fn(set_text4_basic_string_char, "@N *@{N}_set_text4_basic_string_char(@N *v, const basic_string_char *s, size_t pos, size_t n) tie v { *v = @{N}_of3_basic_string_char(s, pos, n); return v; }").
ccllib_bitset_string_fn(set_text6_basic_string_char, "@N *@{N}_set_text6_basic_string_char(@N *v, const basic_string_char *s, size_t pos, size_t n, char zero, char one) tie v { *v = @{N}_of5_basic_string_char(s, pos, n, zero, one); return v; }").
%% the holes of a text: @N the instance's name, @k the count of its bits, @w the count of its words
ccllib_bitset_holes(K, N, ['N' = name(N), k = name(KA), w = name(WA)]) :-
    ccl_instance_name(bitset, [K], N), W is (K + 63) // 64, atom_number(KA, K), atom_number(WA, W).
%% a function's C text by its name. `_trim' is an inner helper: the bits of the last word past the count are ZERO after
%% every function, which count, any, all and `==' stand on
ccllib_bitset_fn('_trim', "static void @{N}__trim(@N *v) {
    v->w[@w - 1] &= @k % 64 ? (1ULL << (@k % 64)) - 1 : ~0ULL;
}").
ccllib_bitset_fn(len, "size_t @{N}_len(const @N *v) { return @k; }").
%% the hash (1.6.130): FNV-1a over the words, whose bits past the count are zero
ccllib_bitset_fn(hash, "unsigned long long @{N}_hash(const @N *v) {
    unsigned long long h = 14695981039346656037ULL;
    for (size_t i = 0; i < @w; i++) { h ^= v->w[i]; h *= 1099511628211ULL; }
    return h;
}").
ccllib_bitset_fn(count, "size_t @{N}_count(const @N *v) {
    size_t n = 0;
    for (size_t i = 0; i < @w; i++) n += (size_t)__builtin_popcountll(v->w[i]);
    return n;
}").
ccllib_bitset_fn(any, "int @{N}_any(const @N *v) {
    for (size_t i = 0; i < @w; i++) if (v->w[i]) return 1;
    return 0;
}").
ccllib_bitset_fn(none, "int @{N}_none(const @N *v) { return !@{N}_any(v); }").
ccllib_bitset_fn(all, "int @{N}_all(const @N *v) { return @{N}_count(v) == @k; }").
ccllib_bitset_fn(test, "int @{N}_test(const @N *v, size_t i) {
    if (i >= @k) abort();
    return (int)(v->w[i / 64] >> (i % 64) & 1);
}").
%% b[i] and b[i] = x: a bit's value, and its write (the operators' part 2, 0.284)
ccllib_bitset_fn(item, "int @{N}_item(const @N *v, size_t i) {
    if (i >= @k) abort();
    return (int)(v->w[i / 64] >> (i % 64) & 1);
}").
ccllib_bitset_fn(set_item, "void @{N}_set_item(@N *v, size_t i, int x) {
    if (i >= @k) abort();
    if (x) v->w[i / 64] |= 1ULL << (i % 64); else v->w[i / 64] &= ~(1ULL << (i % 64));
}").
%% set(b), set(b, i) and set(b, i, x); reset(b) and reset(b, i); flip(b) and flip(b, i): told by the count of their
%% arguments
%% -- EACH GIVES THE SET (1.6.214), its address, as C++'s give a reference: `set(set(b, 1), 2)' and `count(flip(b))'
ccllib_bitset_fn(set, "@N *@{N}_set(@N *v) tie v {
    for (size_t i = 0; i < @w; i++) v->w[i] = ~0ULL;
    @{N}__trim(v);
    return v;
}").
ccllib_bitset_fn(set2, "@N *@{N}_set2(@N *v, size_t i) tie v { @{N}_set_item(v, i, 1); return v; }").
ccllib_bitset_fn(set3, "@N *@{N}_set3(@N *v, size_t i, int x) tie v { @{N}_set_item(v, i, x); return v; }").
ccllib_bitset_fn(reset, "@N *@{N}_reset(@N *v) tie v { for (size_t i = 0; i < @w; i++) v->w[i] = 0; return v; }").
ccllib_bitset_fn(reset2, "@N *@{N}_reset2(@N *v, size_t i) tie v { @{N}_set_item(v, i, 0); return v; }").
ccllib_bitset_fn(flip, "@N *@{N}_flip(@N *v) tie v {
    for (size_t i = 0; i < @w; i++) v->w[i] = ~v->w[i];
    @{N}__trim(v);
    return v;
}").
ccllib_bitset_fn(flip2, "@N *@{N}_flip2(@N *v, size_t i) tie v {
    if (i >= @k) abort();
    v->w[i / 64] ^= 1ULL << (i % 64);
    return v;
}").
%% A SET OF A PART OF A TEXT, AND OF OTHER CHARACTERS THAN 0 AND 1 (1.6.214; [bitset.cons]/3 to /9): `set_text(b, s, n)' of a C
%% text's first n characters, `set_text(b, s, n, 'a', 'b')'; of a string from its place pos, at most n of it, `set_text(b, s,
%% pos)', `set_text(b, s, pos, n)' and `set_text(b, s, pos, n, 'a', 'b')'. In C++ `bitset<8> b(s, 2)' asks the counted `_of'
%% (ccl_ctor_value/4 in library(ccl_syntax)). Each character is one of the two, and a place is no further than the text's
%% end, or the program stops, where C++ throws
ccllib_bitset_fn('_part', "static @N @{N}__part(const char *s, size_t len, char zero, char one) {
    @N r = {0};
    size_t m = len < @k ? len : @k;
    for (size_t j = 0; j < len; j++) if (s[j] != zero && s[j] != one) abort();
    for (size_t j = 0; j < m; j++) if (s[m - 1 - j] == one) r.w[j / 64] |= 1ULL << (j % 64);
    return r;
}").
ccllib_bitset_fn('_count', "static size_t @{N}__count(const char *s, size_t n) { size_t k = 0; while (k < n && s[k]) k++; return k; }").
ccllib_bitset_fn(of2_ptr_const_char, "@N @{N}_of2_ptr_const_char(const char *s, size_t n) { return @{N}__part(s, @{N}__count(s, n), '0', '1'); }").
ccllib_bitset_fn(of4_ptr_const_char, "@N @{N}_of4_ptr_const_char(const char *s, size_t n, char zero, char one) { return @{N}__part(s, @{N}__count(s, n), zero, one); }").
ccllib_bitset_fn(set_text, "@N *@{N}_set_text(@N *v, const char *s) tie v { *v = @{N}__text(s); return v; }").
ccllib_bitset_fn(set_text3, "@N *@{N}_set_text3(@N *v, const char *s, size_t n) tie v { *v = @{N}_of2_ptr_const_char(s, n); return v; }").
ccllib_bitset_fn(set_text5, "@N *@{N}_set_text5(@N *v, const char *s, size_t n, char zero, char one) tie v { *v = @{N}_of4_ptr_const_char(s, n, zero, one); return v; }").
%% the numbers of a set: the program stops where a bit past the result's width is set
ccllib_bitset_fn(to_ullong, "unsigned long long @{N}_to_ullong(const @N *v) {
    for (size_t i = 1; i < @w; i++) if (v->w[i]) abort();
    return v->w[0];
}").
ccllib_bitset_fn(to_ulong, "unsigned long @{N}_to_ulong(const @N *v) {
    unsigned long long x = @{N}_to_ullong(v);
    if ((unsigned long long)(unsigned long)x != x) abort();
    return (unsigned long)x;
}").
%% a set made of a value of another type (0.285): of a number, cut to the count of the bits; of a text of 0 and 1, whose
%% LAST character is the bit 0 -- C's literal and C++'s
ccllib_bitset_fn(of, "@N @{N}_of(unsigned long long x) {
    @N r = {0};
    r.w[0] = x;
    @{N}__trim(&r);
    return r;
}").
ccllib_bitset_fn('_text', "static @N @{N}__text(const char *s) {
    @N r = {0};
    size_t n = strlen(s), m = n < @k ? n : @k;
    for (size_t j = 0; j < n; j++) if (s[j] != '0' && s[j] != '1') abort();
    for (size_t j = 0; j < m; j++) if (s[m - 1 - j] == '1') r.w[j / 64] |= 1ULL << (j % 64);
    return r;
}").
ccllib_bitset_fn(of_ptr_char, "@N @{N}_of_ptr_char(char *s) { return @{N}__text(s); }").
ccllib_bitset_fn(of_ptr_const_char, "@N @{N}_of_ptr_const_char(const char *s) { return @{N}__text(s); }").
%% the operators (0.284): by value, so that they chain; the assignments change their object in its place
ccllib_bitset_fn(and, "@N @{N}_and(@N a, @N b) { for (size_t i = 0; i < @w; i++) a.w[i] &= b.w[i]; return a; }").
ccllib_bitset_fn(or, "@N @{N}_or(@N a, @N b) { for (size_t i = 0; i < @w; i++) a.w[i] |= b.w[i]; return a; }").
ccllib_bitset_fn(xor, "@N @{N}_xor(@N a, @N b) { for (size_t i = 0; i < @w; i++) a.w[i] ^= b.w[i]; return a; }").
ccllib_bitset_fn(compl, "@N @{N}_compl(@N a) {
    for (size_t i = 0; i < @w; i++) a.w[i] = ~a.w[i];
    @{N}__trim(&a);
    return a;
}").
ccllib_bitset_fn(shl, "@N @{N}_shl(@N a, size_t n) { @{N}_shl_assign(&a, n); return a; }").
ccllib_bitset_fn(shr, "@N @{N}_shr(@N a, size_t n) { @{N}_shr_assign(&a, n); return a; }").
ccllib_bitset_fn(eq, "int @{N}_eq(@N a, @N b) {
    for (size_t i = 0; i < @w; i++) if (a.w[i] != b.w[i]) return 0;
    return 1;
}").
ccllib_bitset_fn(and_assign, "void @{N}_and_assign(@N *a, @N b) {
    for (size_t i = 0; i < @w; i++) a->w[i] &= b.w[i];
}").
ccllib_bitset_fn(or_assign, "void @{N}_or_assign(@N *a, @N b) {
    for (size_t i = 0; i < @w; i++) a->w[i] |= b.w[i];
}").
ccllib_bitset_fn(xor_assign, "void @{N}_xor_assign(@N *a, @N b) {
    for (size_t i = 0; i < @w; i++) a->w[i] ^= b.w[i];
}").
%% a shift by n places: whole words by n / 64, then the bits of each word and of its neighbour by n % 64 -- a shift of
%% a word by 64 is no shift of C's, so the neighbour is taken only where n % 64 is not 0. A shift by the count of the
%% bits or more leaves none
ccllib_bitset_fn(shl_assign, "void @{N}_shl_assign(@N *a, size_t n) {
    size_t q = n / 64, r = n % 64;
    if (n >= @k) { for (size_t i = 0; i < @w; i++) a->w[i] = 0; return; }
    for (size_t i = @w; i-- > 0; ) {
        unsigned long long x = i >= q ? a->w[i - q] << r : 0;
        if (r && i > q) x |= a->w[i - q - 1] >> (64 - r);
        a->w[i] = x;
    }
    @{N}__trim(a);
}").
ccllib_bitset_fn(shr_assign, "void @{N}_shr_assign(@N *a, size_t n) {
    size_t q = n / 64, r = n % 64;
    if (n >= @k) { for (size_t i = 0; i < @w; i++) a->w[i] = 0; return; }
    for (size_t i = 0; i < @w; i++) {
        unsigned long long x = i + q < @w ? a->w[i + q] >> r : 0;
        if (r && i + q + 1 < @w) x |= a->w[i + q + 1] << (64 - r);
        a->w[i] = x;
    }
}").
%% a braced list over an instance makes the object of its values (1.6.214; library(ccl_syntax)'s ccl_braced/3): the fields are
%% the macro's own
made_bitset.
