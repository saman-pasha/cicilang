// an unnamed namespace's functions, objects, classes and tables, each unit's own by clang++'s Itanium symbols
extern "C" int printf(const char *, ...);
#define U __attribute__((used))
namespace { U int f(int a) { return a + 1; } U int o = 3;
  struct S { int k; explicit S(int a); U int s() { static int n = 100; return n++; } virtual int m(); virtual ~S() {} static int c; };
  U S::S(int a) : k(a) {} U int S::m() { return k; } U int S::c = 5;
  U int operator-(S &a, int b) { return a.k - b; }
  template <class T> T t(T a) { return a + 1; }
  inline namespace v1 { U int g(int a) { return a + 40; } U int p = 41; struct W { int w; U int h() { return w; } }; }
  namespace q { U int r(int a) { return a + 60; } } }
namespace pub { namespace { U int f(int a) { return a + 2; } } inline namespace v2 { namespace { struct X { int x; U int i() { return x; } }; } } int use() { X y{70}; return f(1) + y.i(); } }
extern "C" { int a1(int) __attribute__((alias("_ZN12_GLOBAL__N_11fEi"))); extern int a2 __attribute__((alias("_ZN12_GLOBAL__N_11oE")));
  int a3(void *) __attribute__((alias("_ZN12_GLOBAL__N_11S1mEv"))); int a4(void *, int) __attribute__((alias("_ZN12_GLOBAL__N_1miERNS_1SEi")));
  int a5(int) __attribute__((alias("_ZN12_GLOBAL__N_12v11gEi"))); extern int a6 __attribute__((alias("_ZN12_GLOBAL__N_12v11pE")));
  int a7(void *) __attribute__((alias("_ZN12_GLOBAL__N_12v11W1hEv"))); int a8(int) __attribute__((alias("_ZN12_GLOBAL__N_11q1rEi")));
  int a9(int) __attribute__((alias("_ZN3pub12_GLOBAL__N_11fEi"))); extern int a10 __attribute__((alias("_ZN12_GLOBAL__N_11S1cE")));
  int a11(void *) __attribute__((alias("_ZN3pub2v212_GLOBAL__N_11X1iEv"))); }
int two();
int through(S &s) { return s.m() + S::c; }
#ifdef __x86_64__
int *object() { long p; asm("leaq _ZN12_GLOBAL__N_11oE(%%rip), %0" : "=r"(p)); return (int *)p; }
int (*method())(void *) { long p; asm("leaq _ZN12_GLOBAL__N_11S1mEv(%%rip), %0" : "=r"(p)); return (int (*)(void *))p; }
void **table() { long p; asm("leaq _ZTVN12_GLOBAL__N_11SE(%%rip), %0" : "=r"(p)); return (void **)p; }
#else
int *object() { return &o; }
int (*method())(void *) { return a3; }
void **table() { static void *t[1]; return t; }
#endif
int main() {
  S s(4); W w{44}; pub::X x{45};
  printf("%d %d %d %d %d %d\n", f(o), s.m(), through(s), t(2), s.s() + s.s(), s - 1);
  printf("%d %d %d %d %d %d %d %d %d %d %d\n", a1(1), a2, a3(&s), a4(&s, 2), a5(1), a6, a7(&w), a8(1), a9(1), a10, a11(&x));
  printf("%d %d %d %d %d\n", pub::use(), two(), table()[0] == nullptr, *object(), method()(&s));
}
