extern "C" int printf(const char *, ...);
int g(const char *s) { return 1; }
int g(char *s) { return 2; }
int h(const void *) { return 1; } int h(const char *) { return 2; }
int i(void *) { return 1; } int i(int *) { return 2; } int i(const int *) { return 3; }
int j(const char *, int) { return 1; } int j(char *, long) { return 2; }
int k(char (&)[4]) { return 1; } int k(const char *, int = 0) { return 2; }
struct B { }; struct D : B { }; int l(const B *) { return 1; } int l(const void *) { return 2; } int l(const D *) { return 3; }
int m(bool) { return 1; } int m(const void *) { return 2; }
int o(int *p) { return 1; } int o(long) { return 2; }
struct S { int f(const char *) const { return 1; } int f(char *) const { return 2; } S(const char *) : v(1) { } S(char *) : v(2) { } int v; };
int main() { char mm[4] = "abc"; const char cm[] = "ab"; char *p = mm; int ia[3] = {}; const int ci[2] = {}; D d[2]; const D cd[1] = {};
  printf("%d %d %d %d %d\n", g(mm), g(p), g("a"), g(&mm[0]), g(cm)); printf("%d %d %d\n", h(mm), h(p), h(ia)); printf("%d %d %d\n", i(ia), i(ci), i(d));
  printf("%d %d\n", j(mm, 1L), j("a", 1)); printf("%d %d\n", k(mm), k("ab")); printf("%d %d %d\n", l(d), l(cd), l(ia)); printf("%d %d\n", m(mm), m(ia)); printf("%d\n", o(ia));
  S s(mm), t("x"); printf("%d %d %d %d\n", s.v, t.v, s.f(mm), s.f(cm)); }
