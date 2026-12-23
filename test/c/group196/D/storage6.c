/* the storage words that stand where C takes them (1.6.196) */
#include <stdio.h>
static inline int a(int n) { return n + 1; }
inline static int b(register int n) { return n + 2; }
extern inline int c(int n) { return n + 3; }
static _Thread_local int t = 4;
_Thread_local static int t2 = 5;
extern int e, *ep, ef(int n), (*efp)(int);
int e = 6, *ep = &e;
int ef(const register int n) { return n + 7; }
int (*efp)(int) = ef;
int static odd = 8;
static _Noreturn void die(void) { for (;;) ; }
struct S { int a; } static st = { 9 };
typedef struct S const cs;
int main(int argc, char **argv) {
  register int i; auto int j = 10; extern int e; extern int ef(int); int plain(int); static int s = 11; static _Thread_local int k = 12;
  register const int *rp = &j; static struct S ls = { 13 }, *lp = &ls;
  for (register int q = 0; q < 1; q++) for (auto int w = 0; w < 1; w++) i = q + w;
  cs x = { 14 }; if (argc > 100) die();
  printf("%d %d %d %d %d %d %d %d\n", a(1), b(1), c(1), t, t2, e, *ep, efp(1));
  printf("%d %d %d %d %d %d %d %d %d\n", odd, st.a, i, *rp, plain(1), s, k, lp->a, x.a);
  return 0;
}
int plain(int n) { return n; }
