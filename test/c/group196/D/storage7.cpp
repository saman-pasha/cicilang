// ... C++'s (1.6.196)
#include <stdio.h>
#include <string>
static inline int a(int n) { return n + 1; }
inline static int b(int n) { return n + 2; }
inline int c(int n) { return n + 3; }
static _Thread_local int t = 4;
thread_local static int t2 = 5;
extern int e, *ep, ef(int n), (*efp)(int);
int e = 6, *ep = &e;
int ef(const int n) { return n + 7; }
int (*efp)(int) = ef;
int static odd = 8;
static _Noreturn void die(void) { for (;;) ; }
struct S { int a; } static st = { 9 };
typedef struct S const cs;
#include <string>
class C { static inline int n = 1; mutable int m = 2; public: static int get() { return n; } int set() const { return ++m; } friend int fr(C &c) { return c.m; } inline static constexpr int k = 5; typedef int T; explicit C(int) {} virtual ~C() {} };
inline int iv = 20; inline static int isv = 21; static constexpr int sc = 22;
int main(int argc, char **argv) {
  int i; int j = 10; extern int e; extern int ef(int); int plain(int); static int s = 11; static _Thread_local int k = 12;
  const int *rp = &j; static struct S ls = { 13 }, *lp = &ls;
  for (int q = 0; q < 1; q++) for (int w = 0; w < 1; w++) i = q + w;
  cs x = { 14 }; if (argc > 100) die();
  printf("%d %d %d %d %d %d %d %d\n", a(1), b(1), c(1), t, t2, e, *ep, efp(1));
  printf("%d %d %d %d %d %d %d %d %d\n", odd, st.a, i, *rp, plain(1), s, k, lp->a, x.a);
  static std::string str("abc"); static std::string st2(std::string("d")); static C cc(1); thread_local int tl = 23; extern int e;
  printf("%s %s %d %d %d %d %d %d\n", str.c_str(), st2.c_str(), cc.set(), C::get(), iv, isv, sc + C::k, tl);
  return 0;
}
int plain(int n) { return n; }
