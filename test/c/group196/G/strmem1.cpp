#include <cstdio>
struct M { int a; M(int k = 0) : a(k) {} M(const M &o) : a(o.a) {} };
struct U { int i; M m; char s[6]; }; struct V { M m; const char *p; char t[2][4]; wchar_t w[3]; };
int main() { U u = { 5, M(2), "hello" }; V v = { M(3), "abc", { "ab", "cd" }, L"xy" }; U a[2] = { { 1, 2, "ab" }, { 3, 4, { "cd" } } }; std::printf("%s %s %s %d %s %s\n", u.s, v.p, v.t[1], (int)v.w[1], a[0].s, a[1].s); return 0; }
