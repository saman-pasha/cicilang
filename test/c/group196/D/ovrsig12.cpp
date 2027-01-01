// a function with an ellipsis is no overrider of one without, and each slot has the method of its own parameters, in any order
extern "C" int printf(const char *, ...);
struct E0 { virtual int e(int, ...) { return 1; } virtual int g(int) { return 3; } virtual ~E0() {} };
struct E1 : E0 { int e(int) { return 2; } int g(int, ...) { return 4; } };
struct A { virtual int f(int) { return 1; } virtual int f(long) { return 2; } virtual int f(const char *) { return 3; } virtual ~A() {} };
struct B : A { int f(const char *) { return 13; } int f(long) { return 12; } int f(int) { return 11; } };
struct C : A { int f(long) { return 22; } };
int main() { E1 x; E0 &r = x; B b; C c; A &rb = b, &rc = c;
  printf("%d %d %d\n", r.e(1), x.e(1), r.g(1)); printf("%d %d %d\n", rb.f(1), rb.f(1L), rb.f("a"));
  printf("%d %d %d\n", rc.f(1), rc.f(1L), rc.f("a")); return 0; }
