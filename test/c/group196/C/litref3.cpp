#include <string>
#include <cstdio>
template <int N> int len(const char (&)[N]) { return N; }
void b(const char (&s)[3]) { puts(s); } int w(const wchar_t (&)[2]) { return 7; } void cc(const char *const &s) { puts(s); } void c2(const char (&)[]);
struct S { S(const char *p) : p(p) {} const char *p; }; void i(const S &s) { puts(s.p); } void st(const std::string &s) { puts(s.c_str()); }
struct M { void m(const char (&s)[2]) { puts(s); } int k(const char (&)[2]) { return 1; } int k(const char (&)[3]) { return 3; } };
int main() { b("xy"); printf("%d %d\n", len("abc"), w(L"x")); cc("q"); i("s"); st("t"); M m; m.m("z"); printf("%d %d\n", m.k("a"), m.k("ab")); }
