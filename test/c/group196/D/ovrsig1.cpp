extern "C" int printf(const char *, ...);
struct A { virtual int c(int) const { return 1; } virtual int d(int) { return 2; } virtual int g(int) { return 4; } virtual int h(const char *) { return 5; } virtual ~A() {} };
struct B : A { int c(int) { return 11; } int d(int) const { return 12; } int g(const char *) { return 14; } int h(int) { return 15; } };
struct C : A { int g(const char *) { return 24; } int g(int) override { return 25; } int h(int) { return 26; } int h(const char *) override { return 27; } int c(int) { return 28; } int c(int) const override { return 29; } };
int main() { B b; C c; A &r = b, &s = c; const A &q = b, &t = c; printf("%d %d %d %d\n", r.c(1), r.d(1), r.g(1), r.h("x")); printf("%d %d %d %d\n", q.c(1), b.c(1), b.d(1), b.g("s")); printf("%d %d %d %d %d\n", s.g(1), s.h("x"), s.c(1), t.c(1), c.c(1)); return 0; }
