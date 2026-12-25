extern "C" int printf(const char *, ...); extern "C" void *malloc(unsigned long); extern "C" void free(void *);
struct N { N *next, *prev; int v; N(N *a, N *b, int k) : v(k + (a == b)) {} ~N() { v = 0; } };
struct L { L *a; int k; }; struct R { int x, y; }; int f(const R &r) { return sizeof(r); } int o(int) { return 1; } int o(unsigned long) { return 2; } template <class T> T *pt(T &t) { return &t; }
struct W { int w; W(int k) : w(k) {} int go(int z) { W q = W(sizeof(q) + z); auto l = [=] { int w = o(w ? 1 : 1); return w; }; return q.w + l(); } };
namespace n { int v = 3; int u(int k) { int v = o(sizeof(v)) + n::v + k; return v; } }
int main() { N n(&n, &n, 5); L l = {&l, 3}; L l2{&l2, (int)sizeof(l2)}; int k = o(sizeof(k)); int x = 1; { int x = o((int)sizeof(x)) + x * 0 + 3; printf("%d ", x); } R r = {f(r), (int)sizeof r}; N &rn = n; N m(&m, &rn, 2); L *lp = &l; L lq = {&lq, 9};
 int *q = (int *)malloc(sizeof *q); *q = 4; int arr[] = {1, 2, 3}; unsigned long cnt = sizeof(cnt); W w(1); printf("%d %d %d %d %d %d %d %d %d %d %d %d %d\n", n.v, l.a == &l, l2.a == &l2, l2.k, k, r.x, r.y, m.v, lp->k, lq.a == &lq, *q, w.go(1), n::u(1)); free(q); return cnt - 8; }
