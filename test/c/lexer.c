/* the lexer's corners, for the native lexer against the DCG (k84, test/c/lexer.c): every
   token kind, every number shape, every escape, the punctuators, the # lines */
#include <stdio.h>
#define WIDE(a, b) ((a) \
                    + (b))
# define SPACED 1
int hex = 0x1F + 0XfF + 0x0u + 0xABCDEFul;
int oct = 017 + 0 + 00 + 0777L;
int dec = 42 + 9u + 9U + 9l + 9L + 9ul + 9ULL + 09;
int bin = 0b1011 + 0B1 + 0b1010u + 0b11'11 + 1'000'000 + 0xFF'FF + 0'17;   /* C23 and C++14: the binary literal and the digit separator */
double fl = 1.5 + 1. + .5 + 1e5 + 1E-3 + 2.5e+2 + 1.5f + 1.F + 3.0L + 1e5f + 0. + 1'5.2'5 + 1'0e1'0 + 0x1.8p1 + 0x.8p-2 + 0X1P3 + 0x1p+2f + 0x1.fffffffffffffp1023 + 0xA.Bp-1L + .25e1f + .5L; /* hex floats, a leading dot, and the f and L kinds (0.108) */
long double ld = 0.1L + 1e999L + 1.18973149535723176502e+4932L + 3.6451995318824746025e-4951L + 5.L + .25e-3L + 1e5L + 1'0.2'5L + 0x1.8p1L + 0x.8p-2L + 0x1.p3L + 0XAbCp-3L + 0xA'Bp+1L + 1.5l + 2.5Li + 2.5iL + 1.0li + 1.0il; /* a long double literal's text, and GNU's imaginary one, in both lexers (0.154) */
__float128 fq = 1.5Q + .5q + 1e3Q + 0x1.8p1Q + 1.5L + 2.0;   /* GNU's quad literal, its text kept as a long double's (1.6.96) */
unsigned long long big = 18446744073709551615ULL + 9223372036854775807 + 1152921504606846975 + 0xFFFFFFFFFFFFFFFF + 0x1000000000000000ul + 0x0FFFFFFFFFFFFFFF + 0b1000000000000000000000000000000000000000000000000000000000000 + 0100000000000000000000 + 1'152'921'504'606'846'976; /* past 2^60: big(Atom) in both lexers, decimal or 0x */
char cs[] = "plain" "with \"quotes\" and \\ back" "\n\t\r\0\a\b\f\v\e\x41\x4a\x7Fz" "\q\'\"";
char ch = 'a' + '\n' + '\'' + '\\' + '\x41' + '"';
int ops = a ... b >>= c <<= d := e tie f -> g ++ h -- i << j >> k <= l >= m == n != o && p || q *= r /= s %= t += u -= v &= w ^= x |= y;
int one = a[b](c){d}.e&f*g+h-i~j!k/l%m<n>o^p|q?r:s;t=u,v;
int words = auto_ + _Bool + _Float16 + bool + class + new + delete + true + nullptr + int_ + inline;
/* a block
   comment */ int after; // a line comment
int x = y /* inline */ + z;
#cocolog
  double(X, Y) :- Y is X * 2.
  greet(N, R) :- R = puts("hi").
#end
int cxx20 = a <=> b; /* C++20's three-way comparison, and its words: in C plain names, in C++ keywords in both lexers */
int words = concept + requires + co_await + co_yield + co_return + consteval + constinit + char8_t;
unsigned long z = 4uz + 5z + 6ZU; /* C++23: the size_t suffix, a long under LP64 */
const char *esc = "\x{41}\o{102}\u{43}\104\u00e9\U0001F600\0\7x"; /* C++23: delimited escapes; universal character names as UTF-8; octal */
char oct = '\101'; char ucn = '\u{7a}';
int wbs = 1wb + 2uwb + 3WB + 4UWB + 5uWB + 0x1Fwb + 0b11uwb; /* C23: the _BitInt literal suffix, in both lexers */
double _Complex imag = 1.0i + 2.5if + 3i + 4.0I + 5.0J + 6e2i + 7.0fi + 0x10i + 1.0li + 2.0il + 2ui + 0b11i + 017i + 1e2fi; /* the imaginary literal (0.101), in both lexers */
unsigned _Complex cu = 2ui + 3ULi + 4uwbi; long _Complex cl = 4li + 5LLi + 0x7Fuli + 9000000000000000000i; /* the suffix kinds (0.104) */
char *uname = "\N{LATIN SMALL LETTER A}\N{SNOWMAN}\N{CJK UNIFIED IDEOGRAPH-4E00}\N{HANGUL SYLLABLE GA}"; int unc = '\N{DIGIT ONE}'; /* \N{NAME} (0.103), both lexers over one table */
double efl = 1.5f16 + 2.5F32 + 3.0f64 + 4.0f128 + 0.5bf16 + 0.25BF16 + 1e2f32; /* C++23: the extended floating-point suffixes, dropped as f is */
_Decimal64 dec = 0.1dd + .5DD + 1e3df + 2.5E-3DL + 1'000.25dd + 7.dd + 3e+2DF; /* C23's decimal floating literals (0.129): the text kept, in both lexers */
long double udl = 1.5_km + 2e3_x + .5_y + 0x1p3_z + 3._w + 1'000.5_s + 7e-2Lx + 4.25if; /* C++11's user-defined floating literals (0.160): one token, its text and its suffix, in C++; a float and a name in C; in both lexers */
long udli = 3us + 0x10us + 0b11us + 017us + 3il + 3if + 5ul_x + 7_uz + 3i + 2.0i + 1.5if + 1.0il + 2.0fi + 3li + 3ui + 3I + 2.0j + 1us2 + 9uz + 2.5iL; /* C++14: an integer's tail that is no integer suffix, and a number's exact i, if, il, are its ud-suffix (0.179): a number and a name in C++; GNU's suffix and a name in C; in both lexers */
long long lls = 3ll + 4LL + 5ull + 6ULL + 7uLL + 8llu + 9LLU + 0x10ll + 017ULL + 0b11ull + 3lli + 4ulli + 9223372036854775807LL + 18446744073709551615ULL; /* ll a long long, ull an unsigned long long: kinds of their own (0.179) */
long based = 0x80000000 + 0XFFFFFFFF + 037777777777 + 020000000000 + 0b10000000000000000000000000000000 + 0x7FFFFFFF + 0x100000000 + 2147483648 + 4294967295 + 4294967296u + 0x80000000i + 0x80000000u + 0x80000000l + 0x80000000_x + 0xFFFFFFFFFFFFFFFFll + 0x8'0000'0000; /* a hex, octal or binary literal past INT_MAX that an unsigned int holds is one, a decimal one an int token (0.201), in both lexers */
const char *raw = R"(a\b"c)" R"xy(1)2)x")xy" LR"(w)" u8R"(u)" uR"(16)" UR"(32)"; /* C++11's raw strings (0.115): in C++ the body as it stands; in C an R and a plain string, in both lexers */
const char *rawnl = R"(line one
line two)"; int after_raw = 2;
const char *u8s = u8"ü" "x" u8R"(rü)"; int u8c = u8'a' + L'é' + u'€' + U'😀' + U'\u00e9' + L'\N{SNOWMAN}'; /* u8 literals of their own, a prefixed literal's one character (0.196) */
int mc = 'ab' + 'abcd' + 'é' + '\x41\x42' + '\u00e9a' + 'abcde' + '\u00e9' + '\xE9'; /* multi-character constants, ints (0.196) */
int café = 3, caf\u00e9x = 4, \u00e9t\u00e9 = 5, πΔ字 = 6, x\U0001F600 = 7; /* identifiers past ASCII and universal character names in them (0.196) */
%:define DG(x) %:x %:%: x
int dg<:2:> = <%1, 2%>, lt = A<::B> + C<:::D + E<::>F + G<::H; /* the digraphs (C 6.4.6/3, [lex.digraph]; 0.201): `<:' `:>' `<%' `%>' `%:' `%:%:', and C++'s `<::' before no `:' or `>', `<' then `::', in both lexers */
int alt = a and b or not c bitand d bitor compl e xor f, alt2 = (x and_eq 1, x or_eq 2, x xor_eq 3, x not_eq 4); /* C++'s alternative tokens: punctuators in C++, names in C (0.201), in both lexers */
int last = 1, dollar$ = 2, $lead = 3; /* `$' a letter in a name (0.210), as clang and gcc have it */
const int *wesc = L"\x1234\777\x7fffffff" U"\x10ffff\xffffffff" L"a\x80z"; /* escapes past 127 in wide strings, their values' UTF-8 in both lexers (1.6.182) */
#if 0
this is not C but the lexers read it: @ and ` stop the reader mode, and in the preprocessor mode they are tokens of their own (0.210)
#endif
const char *pfx = u8"utf8" "plain"; const int *w = L"wide" u"u16" U"u32"; int wc = L'w' + u'x' + U'y' + u8'z'; /* C11's prefixed literals, in both lexers */
