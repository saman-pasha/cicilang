#include <stdio.h>
#include <stdlib.h>
#include <wchar.h>
#include <uchar.h>
#include <string.pl>
#include <string_view.pl>
#include <map.pl>
#include <functional.pl>
#define ALL(F, C, P) static void F(const C *src) { \
    basic_string<C> s = src, e; printf("%zu %zu %d %zu\n", len(s), sizeof s[0], empty(e), capacity(e)); s += P##"def"; s += P##'!'; push(s, P##'?'); append(s, s); insert(s, 1, P##"<>"); erase(s, 3, 2); \
    printf("%zu %zu %zu %zu %zu\n", len(s), find(s, P##"def"), rfind(s, P##"def"), find(s, P##'?'), find_first_of(s, P##"?!")); replace(s, 0, 2, P##"a longer text than sixteen characters"); \
    basic_string<C> t = substr(s, 2, 6), w = P##"<" + t, x = w + P##">", y = x + t; printf("%zu %zu %d %d %d\n", len(t), len(y), t == P##"longer", P##"longer" == t, t < P##"m"); \
    printf("%d %d %d %d\n", compare(t, P##"longer"), starts_with(s, P##"a l"), ends_with(s, P##"?"), contains(s, P##"than")); \
    for (size_t i = 0; i < len(x); i++) printf("%d ", (int)x[i]); printf("%d\n", (int)c_str(x)[len(x)]); \
    basic_string_view<C> v = src, u = s; printf("%zu %zu %zu %d %d\n", len(v), len(u), find(u, P##"text"), v == P##"abc", u == s); v = substr(u, 2, 6); basic_string<C> z = v; printf("%d %zu %d\n", z == t, find_last_of(v, P##"gn"), (int)v[0]); \
    printf("%d %d\n", hash(z) == hash(v), (int)pop(t)); shrink_to_fit(t); resize(t, 3); printf("%zu %d %d %d\n", len(t), t == P##"lon", t == P##"lox", t < P##"lox"); swap(s, t); printf("%zu %zu %d\n", len(s), len(t), s == t); clear(s); printf("%zu %d\n", len(s), empty(s)); basic_string<C> n = clone(t); printf("%d\n", n == t); }
ALL(wide, wchar_t, L)
ALL(u16, char16_t, u)
ALL(u32, char32_t, U)
ALL(narrow, char, )
int main(void) {
    wide(L"abc"); u16(u"abc"); u32(U"abc"); narrow("abc"); map<basic_string<wchar_t>, int> m; m[L"one"] = 1; m[L"two"] = 2; m[L"\x20AC"] = 3; printf("%zu %d %d %d\n", len(m), m[L"two"], m[L"\x20AC"], contains(m, L"three"));
    typedef basic_string<wchar_t> wstring; wstring w = L"\x20AC uro"; printf("%x %zu %ls\n", (unsigned)w[0], len(w), c_str(substr(w, 1))); return 0; }
