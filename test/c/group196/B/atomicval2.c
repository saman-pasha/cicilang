#include <stdatomic.h>
#include <stddef.h>
#define ADD(o, v) __c11_atomic_fetch_add(o, v, 5)
#define OR(o, v) __c11_atomic_fetch_or(o, v, 5)
#define LOAD(o) __c11_atomic_load(o, 5)
#define CAS(o, e, d) __c11_atomic_compare_exchange_strong(o, e, d, 5, 5)
struct S { int a, b, c; }; static atomic_int cnt; static _Atomic(int) c2; static int plain; static _Atomic(char *) ap, *pp, av[3]; static _Atomic(struct S) as; static const atomic_int ro;
void a(char *s, struct S st, int *ip) { int v, k;
  ADD(cnt, 1);
  ADD(&plain, 1);
  v = LOAD(c2);
  LOAD(3);
  atomic_store(&as, 3);
  atomic_exchange(&cnt, st);
  CAS(&cnt, v, 3);
  CAS(&cnt, &s, 3);
  CAS(&cnt, &v, "x");
  CAS(&cnt, &v, 3);
  ADD(&ap, 1);
  OR(&ap, 1);
  ADD(&as, 1);
  ADD(&cnt, "x");
  ADD(&ap, s);
  ap = 3; pp = ip; ip = &ap; ip = av; k = ap; k = pp; ip = ap;
  cnt = ip; ip = cnt;
}
