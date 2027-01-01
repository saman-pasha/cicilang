int f(void) __attribute__((deprecated));
int v __attribute__((deprecated));
typedef int T __attribute__((deprecated));
struct S { int m __attribute__((deprecated)); int n; };
int f(void) { return 1; }
#define CALL f()
#define BAD(x) (x + f())
#define ID(x) x
#define ID2(x) ID(x)
#define V v
#define DECL(n) T n
#define MM(p) (p)->m
int g(struct S *p, T a) {
  int r = CALL + f();
  r = f() + CALL;
  r += BAD(f());
  r += ID(v) + v + V + ID2(v) + ID(V);
  DECL(k) = 1; T k2 = 2;
  k = (T)1 + ID((T)2);
  r += MM(p) + p->m +
     MM(p);
  struct S s = { ID(1), 2 };
  s.m = 3;
  return r + k + k2;
}
