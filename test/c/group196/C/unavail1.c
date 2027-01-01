int f(void) __attribute__((unavailable));
int g(void) __attribute__((unavailable("no g")));
extern int v __attribute__((unavailable));
typedef int T __attribute__((unavailable("no T")));
struct S { int m __attribute__((unavailable)); int k; };
enum E { A __attribute__((unavailable)), B };
struct __attribute__((unavailable("nos"))) U { int a; };
[[clang::unavailable("br")]] int h(void); extern int d __attribute__((deprecated));
int k(void) { struct S s = {1, 2};
  T t; int r = f() + g() + v; 
  return s.m + A + h(); }
int p1(int p __attribute__((deprecated("pp"))), int q) { return p + q; }
int p2(int p __attribute__((deprecated)), int q) { p = 1; return sizeof p; }
int p3(int *p __attribute__((unavailable))) { return *p; }
int u1(void) __attribute__((unavailable)); int u1(void) { return f() + v + d; }
int u2(void) __attribute__((deprecated)); int u2(void) { return d + v; }
struct U gu; int (*fp)(void) = f; int sz = sizeof(T);
int main(void) { int l __attribute__((deprecated("ll"))) = 1; return l + u2(); }
